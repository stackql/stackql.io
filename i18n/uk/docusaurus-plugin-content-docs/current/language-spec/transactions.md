---
title: Транзакції
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - транзакції
  - begin
  - commit
  - rollback
  - компенсація
description: "BEGIN, COMMIT і ROLLBACK у StackQL: групування інструкцій INSERT провайдерів, щоб відкат відкидав або видаляв ресурси, які вони створили б, з довговічними журналами, відновленням і конфігурацією для кожного сеансу."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

Групує інструкції провайдерів так, щоб їх було зафіксовано разом або відкочено шляхом видалення створених ними ресурсів.  Доступно в StackQL `v1.1.959` і новіших версіях.

Див. також:  
[[` INSERT `]](/language-spec/insert) [[` SET `]](/language-spec/set) [[ Нативна IaC (попередня версія) ]](/getting-started/native-iac) [[ Глобальні прапорці ]](/command-line-usage/global-flags)

* * *

## Синтаксис {#syntax}

*beginStatement::=*

<RailroadDiagram
type="begin"
/>

*commitStatement::=*

<RailroadDiagram
type="commit"
/>

*rollbackStatement::=*

<RailroadDiagram
type="rollback"
/>

&nbsp;  
&nbsp;  

```sql
{ BEGIN | START TRANSACTION };
COMMIT;
ROLLBACK;
```

Хмарні API не мають власних транзакцій, тому StackQL реалізує транзакцію як компенсацію: кожне змінення даних провайдера в транзакції записується в довговічний журнал, а `ROLLBACK` скасовує виконані змінення даних, викликаючи обернену операцію, яку оголошує провайдер (для створення - видалення).  Це не ізоляція бази даних: інші клієнти бачать кожну зміну, щойно провайдер її застосує, а для бекенду SQL ізоляція не емулюється.

Починаючи з `v1.1.959`, кожну транзакцію виконує підтримка транзакцій `omnisdk` у рушії, без жодної конфігурації.  Попередні координатори транзакцій і прапорець `--acid` у цьому випуску вилучено.

## Поведінка {#behaviour}

У відкладеному режимі `lazy`, який діє за замовчуванням, змінення даних усередині транзакції ставиться в чергу, а не надсилається, і `ROLLBACK` відкидає чергу, тому наведені нижче інструкції нічого не надсилають провайдерові:

```sql
BEGIN;
INSERT INTO google.compute.networks (project, data__name, data__autoCreateSubnetworks)
SELECT 'my-project', 'txn-network-01', false;
ROLLBACK;
```

```
transaction begun: Y2JI4I55B3LQLDIFFS2VUCYNT5
mutating statement queued
Rollback OK
```

- `BEGIN` виводить `transaction begun: <id>`, змінення даних, поставлене в чергу, виводить `mutating statement queued`, `COMMIT` виводить `transaction committed`, а `ROLLBACK` - `Rollback OK`.
- Зафіксувати можна лише операції створення: `INSERT` через метод провайдера, оголошення `inverse` якого називає метод видалення й поле відповіді, що ідентифікує створений ресурс.  `UPDATE`, `DELETE`, `REPLACE` та інші змінення даних, а також `INSERT` через метод без оголошеної оберненої операції завершуються помилкою ще до надсилання будь-чого провайдерові: під час `COMMIT` у режимі `lazy` або під час виконання в режимі `eager`.  Оголошення обернених операцій - нова можливість, і більшість опублікованих методів провайдерів їх ще не мають, тому перевірте провайдер, перш ніж покладатися для нього на транзакцію.  Автори провайдерів оголошують їх, як описано на сторінці [Розробка провайдерів StackQL](/developers/developing-stackql-providers#transaction-inverses).
- У режимі `lazy` змінення даних, поставлені в чергу, надсилаються під час `COMMIT`.  Операція читання або інструкція з `RETURNING` спочатку надсилає змінення даних із черги, щоб бачити їхній ефект.  У негайному режимі `eager` кожне змінення даних надсилається під час виконання, а `ROLLBACK` видаляє вже створені ресурси.  Режим встановлює [`$.transaction`](#transaction-configuration) або `rollback_type` у прапорці [`--session`](/command-line-usage/global-flags) (`nop`, значення за замовчуванням, вибирає `lazy`; `eager` вибирає `eager`).
- Усередині транзакції перша інструкція, що завершилася помилкою, завершує пакет.  Синтаксична помилка або локальна інструкція DDL (`CREATE TABLE`, `CREATE VIEW`, `CREATE MATERIALIZED VIEW`) відхиляється й перериває транзакцію; після цього `COMMIT` відхиляється до виконання `ROLLBACK`.  Поза транзакцією локальні інструкції DDL поводяться як раніше.
- `SET`, `UNSET` та інші інструкції, які не є операціями читання або створення провайдера, усередині транзакції відхиляються з помилкою `statement cannot execute inside a provider transaction`.  Налаштуйте сеанс перед `BEGIN`.
- Вкладені транзакції відхиляються, а `COMMIT` або `ROLLBACK` без відкритої транзакції завершується помилкою `no active provider transaction`.
- `stackql exec` завершує роботу з кодом `1`, якщо інструкція в транзакції завершується помилкою.
- Курсори читання потрібно вичерпати до `COMMIT` або `ROLLBACK`.  Клієнтам PostgreSQL, які відкривають транзакції неявно (SQLAlchemy, psycopg), для виконання локальних інструкцій DDL потрібне підключення `AUTOCOMMIT`.

Журнал і записи транзакцій зберігаються разом зі станом [нативної IaC](/getting-started/native-iac#ledger-and-state-location) у `<approot>/iac`: записи транзакцій - у `ledger/<collection>/.transactions/`, а журнали - у `journal/txn-<id>.jsonl`.

## Статус транзакції {#transaction-status}

`stackql_preview.txn.status` повертає для відкритої транзакції `id`, `status`, `version` і змінення даних `pending` (масив JSON) і не приймає предикатів:

```sql
BEGIN;
SELECT * FROM stackql_preview.txn.status;
ROLLBACK;
```

```
transaction begun: SHFQN2KCDNFPWNN6XXWPC22KX4
|----------------------------|--------|---------|---------|
|             id             | status | version | pending |
|----------------------------|--------|---------|---------|
| SHFQN2KCDNFPWNN6XXWPC22KX4 | active |       4 | null    |
|----------------------------|--------|---------|---------|
Rollback OK
```

## Конфігурація транзакції {#transaction-configuration}

За замовчуванням транзакція використовує колекцію `sql` у кореневому каталозі стану IaC.  `SET "$.transaction"` замінює конфігурацію для наступної транзакції сеансу; значення має бути повним об'єктом JSON, містити `collection` і не може змінюватися, поки транзакція відкрита:

```sql
SET "$.transaction" = '{"collection": "demo", "mode": "lazy"}';
BEGIN;
SELECT * FROM stackql_preview.txn.status;
COMMIT;
```

| Ключ | Опис |
|--|--|
| `collection` | Обов'язковий.  Колекція книги обліку, у якій транзакція записує свої ресурси. |
| `state` | Необов'язковий каталог у кореневому каталозі стану IaC, як для нативної IaC. |
| `mode` | `lazy` або `eager`; перевизначає `rollback_type`. |
| `keys`, `targets` | Явна адресація ресурсів.  `targets` зіставляє відношення з його ключем ресурсу, полем ідентичності та параметром адресації, наприклад `{"aws.ec2.vpcs": {"key": "vpc", "identity": "VpcId", "addressed_by": "VpcId"}}`.  Потрібні лише тоді, коли ідентичність створеного ресурсу неможливо вивести з оберненої операції, оголошеної провайдером. |
| `lease_seconds` | Оренда колекції.  За замовчуванням: `300`. |
| `timeout_seconds` | Максимальна тривалість виконання.  За замовчуванням: `900`. |
| `resume_id` | Ідентифікатор попередньої транзакції, яку потрібно продовжити; див. [Відновлення](#recovery). |

<br/>

`UNSET "$.transaction"` відновлює значення за замовчуванням.  Псевдоніми провайдерів (`$.providers`) не можна використовувати всередині транзакції.

## Відновлення {#recovery}

Процес, який завершується з відкритою транзакцією, залишає її в журналі, а її оренда спливає через `lease_seconds`.  Щоб завершити транзакцію, підключіться знову, встановіть ту саму колекцію й стан разом із `resume_id`, а потім виконайте `BEGIN`; насамперед прочитайте статус, а потім виконайте `COMMIT` або `ROLLBACK`:

```sql
SET "$.transaction" = '{"collection": "demo", "resume_id": "SHFQN2KCDNFPWNN6XXWPC22KX4"}';
BEGIN;
SELECT * FROM stackql_preview.txn.status;
ROLLBACK;
```

Спочатку зупиніть або ізолюйте попередній процес: оренда не може заблокувати запити до провайдера, які вже виконуються.  Ідентифікатор закритої транзакції не можна використати для продовження.

Якщо результат змінення даних невідомий, перевірте стан у провайдера, а потім запишіть його за допомогою `stackql_preview.txn.recover`, передавши `version` транзакції зі статусу, масив JSON `resources` з `key`, `outcome` (`applied` або `absent`), спостережуваною `version` ресурсу та, для застосованого створення, перевіреною `identity`, а також `continue`: `'true'` засвідчує, що інструкцію завершено, `'false'` перериває її для подальшого відкату.  Відновлення не надсилає жодного запиту до провайдера:

```sql
SELECT * FROM stackql_preview.txn.recover
WHERE version = '7'
  AND resources = '[{"key": "item", "outcome": "applied", "version": "2", "identity": "id-0123"}]'
  AND continue = 'false';
ROLLBACK;
```

## Дозволи {#permissions}

Якщо ввімкнено [керування доступом](/command-line-usage/access-management), `BEGIN`, `COMMIT` і `ROLLBACK` потребують дозволу `execute` для `host/sql/begin`, `host/sql/commit` і `host/sql/rollback`, а перевірки власності й дозволів застосовуються до кожної операції в транзакції.  Без нього відкрита транзакція прив'язана до свого сеансу, але довговічний ідентифікатор транзакції не засвідчує належності транзакції користувачеві.
