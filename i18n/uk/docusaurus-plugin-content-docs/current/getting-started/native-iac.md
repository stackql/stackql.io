---
title: Нативна IaC (попередня версія)
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - інфраструктура як код
  - iac
  - бажаний стан
  - приведення у відповідність
  - попередня версія
description: "Приведення у відповідність, попередній перегляд, застосування, знищення й відновлення хмарних розгортань за специфікацією ресурсів бажаного стану інструкціями SQL для відношень stackql_preview.iac; можливість StackQL у попередній версії."
image: "/img/stackql-featured-image.png"
---

Див. також:  
[[ Транзакції ]](/language-spec/transactions) [[ Сеанси провайдерів і секрети ]](/getting-started/provider-sessions) [[` mcp `]](/command-line-usage/mcp) [[ Глобальні прапорці ]](/command-line-usage/global-flags)

StackQL надає рушій бажаного стану як відношення SQL у `stackql_preview.iac`.  Іменовану колекцію ресурсів, оголошену в специфікації ресурсів у форматі JSON або сформовану з вбудованої типової конфігурації, приводять у відповідність за допомогою `INSERT`, попередньо переглядають за допомогою `SELECT`, знищують за допомогою `DELETE` і відновлюють за допомогою `UPDATE`.  StackQL записує, якими ресурсами він керує, разом з їхніми ідентичностями й залежностями, у локальну книгу обліку, і подальші запуски для тієї самої колекції використовують цю книгу обліку, щоб оновити або видалити ті самі ресурси.  Книга обліку зберігає відомості про належність і хід виконання, а не копію атрибутів ресурсів: під час кожного запуску бажаний стан порівнюється з фактичним станом у провайдера.

:::caution[Попередня версія]

Нативна IaC - це можливість у попередній версії: поведінка, синтаксис і вивід можуть змінюватися між випусками без попередження, тому не покладайтеся на неї в робочому середовищі.  Описані тут дієслова SQL доступні в StackQL `v1.1.975` і новіших версіях.  Випуски від `v1.0` до `v1.1.959` натомість використовували `SELECT` для `stackql_preview.iac.run` і `stackql_preview.iac.destroy`; жодна з цих форм більше не приймається.

:::

Нативна IaC відокремлена від [stackql-deploy](https://stackql-deploy.io/), фреймворку розгортання StackQL, який виконує звичайні запити StackQL з маніфесту й не зберігає власного стану.

## Увімкнення нативної IaC {#enabling-native-iac}

Відношення існують лише тоді, коли StackQL запущено з явним увімкненням можливостей попередньої версії.  Без нього інструкція завершується помилкою `could not locate table`:

```bash
stackql shell --preview '{"unstable":true}'
```

Той самий прапорець працює з `exec`, `srv` і `mcp`.  Ключ `iacStateRoot` прапорця `--preview` переносить книгу обліку з її розташування за замовчуванням у кореневому каталозі застосунку (див. [Розташування книги обліку й стану](#ledger-and-state-location)):

```bash
stackql shell --preview '{"unstable":true,"iacStateRoot":"/srv/stackql/iac"}'
```

Для приведення у відповідність, попереднього перегляду й знищення також потрібні облікові дані для провайдерів зі специфікації, які визначаються так само, як для будь-якого іншого запиту.

## Відношення й дієслова {#relations-and-verbs}

<div className="table-stack-mobile">

| Інструкція | Ефект |
|--|--|
| `INSERT INTO stackql_preview.iac.run` | Приводить колекцію у відповідність із бажаним станом: створює, оновлює або залишає без змін кожен ресурс. |
| `DELETE FROM stackql_preview.iac.run` | Знищує ресурси колекції, використовуючи ідентичності й залежності з книги обліку.  Залежні ресурси видаляються першими. |
| `SELECT ... FROM stackql_preview.iac.plan` | Попередньо показує приведення у відповідність: один рядок на кожен ресурс із запланованою дією та набором змін.  Читає книгу обліку й стан провайдера; не надсилає змінень даних і нічого не записує. |
| `INSERT INTO stackql_preview.iac.plan` | Застосовує набір змін, повернутий попереднім переглядом. |
| `UPDATE stackql_preview.iac.recover` | Записує перевірений оператором результат для незавершеного запису книги обліку.  Лише локальна книга обліку; без викликів провайдера. |
| `SELECT ... FROM stackql_preview.iac.ledger` | Читає ідентичності й фази ресурсів.  Без блокувань, журналів і викликів провайдера. |
| `INSERT INTO stackql_preview.iac.run (blueprint, ...)` | Приводить у відповідність вбудовану типову конфігурацію, наприклад `aws_vpc_subnet`. |

</div>

<br/>

Будь-яке інше дієслово відхиляється з повідомленням, яке називає потрібну інструкцію, наприклад `SELECT` з `run`:

```sql
/*
SELECT * FROM stackql_preview.iac.run WHERE collection = 'demo';
-- FAILS with use INSERT INTO stackql_preview.iac.run to converge or DELETE FROM stackql_preview.iac.run to destroy
*/
```

### Виявлення {#discovery}

`SHOW` і `DESCRIBE` перелічують відношення й те, що вони приймають, не потребують колекції й не виконують викликів провайдера:

```sql
SHOW RESOURCES IN stackql_preview.iac;
```

```
|----------------|------------------------------------|
|      name      |                 id                 |
|----------------|------------------------------------|
| run            | stackql_preview.iac.run            |
|----------------|------------------------------------|
| recover        | stackql_preview.iac.recover        |
|----------------|------------------------------------|
| ledger         | stackql_preview.iac.ledger         |
|----------------|------------------------------------|
| plan           | stackql_preview.iac.plan           |
|----------------|------------------------------------|
| aws_vpc_subnet | stackql_preview.iac.aws_vpc_subnet |
|----------------|------------------------------------|
```

`SHOW METHODS` показує дієслова й обов'язкові вхідні дані відношення:

```sql
SHOW METHODS IN stackql_preview.iac.run;
```

```
|------------|------------------------------------|---------|
| MethodName |           RequiredParams           | SQLVerb |
|------------|------------------------------------|---------|
| run        | collection, one of                 | INSERT  |
|            | blueprint/resources/resources_file |         |
|------------|------------------------------------|---------|
| destroy    | collection                         | DELETE  |
|------------|------------------------------------|---------|
```

`SHOW METHODS IN stackql_preview.iac.plan` перелічує `preview` (`SELECT`, потребує `collection` і `resources`) та `apply` (`INSERT`, потребує `collection` і `change_set`).  `DESCRIBE stackql_preview.iac.plan` перелічує п'ять стовпців попереднього перегляду, а `DESCRIBE EXTENDED stackql_preview.iac.aws_vpc_subnet` - вхідні дані типової конфігурації.  `DESCRIBE` для `run`, `ledger` або `recover` відповідає, що відношення приймає специфікацію, а не стовпці.

## Правила для інструкцій {#statement-rules}

- Завжди використовуйте повне ім'я `stackql_preview.iac.<relation>`.
- Інструкція `INSERT` потребує списку стовпців і рівно одного рядка `VALUES`.
- Кожне значення - це рядковий або числовий літерал; вирази на кшталт `concat(...)` відхиляються.  JSON передається в рядковому літералі SQL.  [Змінні сеансу](/getting-started/session-variables) (`$name`) спочатку перетворюються на літерали й приймаються.
- `WHERE` приймає лише предикати `column = literal`, об'єднані через `AND`; `LIKE`, `>`, `OR` і `ORDER BY` відхиляються.
- З `RETURNING *` інструкція повертає рядки результату.  Без нього приведення у відповідність або знищення все одно виконується до кінця, не повертає рядків і завершується помилкою, якщо будь-який ресурс має збій або залишився необробленим.
- Якщо ресурс має збій, помилку або залишився необробленим, інструкція завершується помилкою, і `stackql exec` завершує роботу з кодом `1`; з `RETURNING *` діагностичні рядки все одно повертаються.

## Параметри {#parameters}

| Параметр | Використовують | Правило |
|--|--|--|
| `collection` | усі інструкції | Обов'язковий.  Префікс ключів книги обліку, область оренди й спосіб, у який подальші запуски звертаються до тих самих ресурсів. |
| `resources` | `run` `INSERT`, `plan` `SELECT` | [Специфікація ресурсів](#resource-specification) JSON безпосередньо в інструкції.  Єдине джерело, яке приймає попередній перегляд. |
| `resources_file` | `run` `INSERT` | Шлях до файлу специфікації JSON, який читає процес StackQL. |
| `blueprint` | `run` `INSERT` | Ідентифікатор [типової конфігурації](#blueprints), наприклад `aws_vpc_subnet`; її вхідні дані - додаткові стовпці. |
| `inputs` | `run` `INSERT`, `plan` | Один об'єкт JSON із вхідними даними для прив'язок.  Числа JSON зберігають свою точність; рядки - це літеральні значення, а не SQL чи шаблони. |
| `inputs_file` | `run` `INSERT`, `plan` | Шлях до файлу з тим самим об'єктом.  Передайте `inputs` або `inputs_file`, але не обидва. |
| `state` | усі інструкції | Необов'язкове ім'я каталогу відносно кореневого каталогу стану IaC і всередині нього.  За замовчуванням: сам кореневий каталог. |
| `region` та будь-який інший стовпець | `run`, `plan` | Не використовуються StackQL: передаються як область виконання запуску (параметри провайдера).  Відхиляються `ledger` і `recover`. |
| `run_id` | `run` | Необов'язковий.  Якщо його не вказано, StackQL позначає кожне виконання унікальним ідентифікатором `<UTC timestamp>-<random>`; явний ідентифікатор має бути унікальним у межах каталогу стану. |
| `prune` | `run` `INSERT`, `plan` `SELECT` | Необов'язковий, `0` (за замовчуванням) або `1`.  Зі значенням `1` ресурси, записані в книзі обліку колекції, але відсутні в специфікації, видаляються.  Див. [Очищення пропущених ресурсів](#pruning-omitted-resources).  Починаючи з `v1.2.1028`. |
| `change_set` | `plan` `INSERT` | Обов'язковий.  Значення `change_set` з рядка результату попереднього перегляду. |
| `keys` | `run` `DELETE` | Необов'язковий.  Непорожній масив JSON ключів ресурсів для часткового знищення, наприклад `'["aws/ec2/subnet"]'`. |
| `resource_key` | `ledger`, `recover` | Необов'язковий фільтр для `ledger`; обов'язковий для `recover`. |
| `version`, `outcome`, `identity` | `recover` | Див. [Відновлення](#recovery). |

<br/>

`INSERT INTO stackql_preview.iac.run` потребує рівно одного з `blueprint`, `resources` або `resources_file`.  `SELECT FROM stackql_preview.iac.plan` потребує `collection` і `resources`.  `ledger` приймає лише `collection`, `state` і `resource_key`.  `recover` приймає `collection`, `state`, `resource_key` і `version` у `WHERE` та лише `outcome` і `identity` у `SET`.

## Специфікація ресурсів {#resource-specification}

Специфікація - це список ресурсів JSON або об'єкт, член `resources` якого містить цей список.  Ключі ресурсів мають бути унікальними.  Кожен ресурс вказує свій провайдер, адресу `service.resource`, через яку його створюють, поле відповіді, що містить його ідентичність, і параметр запиту, який адресує ресурс за цією ідентичністю, а також бажані властивості та залежності від інших ресурсів.  Наведена нижче специфікація з [прикладів omnisdk](https://github.com/stackql-labs/omnisdk/tree/main/cicd/examples/aws-vpc-subnet) оголошує VPC AWS і підмережу, що залежить від неї:

```json
{
  "resources": [
    {
      "key": "aws/ec2/vpc",
      "provider": "aws",
      "address": "ec2.vpcs",
      "identity": "line_items.VpcId",
      "addressed_by": "VpcId",
      "write_once": {
        "TagSpecification.1.ResourceType": "vpc",
        "TagSpecification.1.Tag.1.Key": "resource-key"
      },
      "desired": {
        "CidrBlock": "10.42.0.0/16",
        "TagSpecification.1.Tag.1.Value": {"from": "self", "attribute": "key"}
      }
    },
    {
      "key": "aws/ec2/subnet",
      "provider": "aws",
      "address": "ec2.subnets",
      "identity": "line_items.SubnetId",
      "addressed_by": "SubnetId",
      "write_once": {
        "TagSpecification.1.ResourceType": "subnet",
        "TagSpecification.1.Tag.1.Key": "resource-key",
        "TagSpecification.1.Tag.1.Value": {"from": "self", "attribute": "key"}
      },
      "desired": {"CidrBlock": "10.42.1.0/24"},
      "inbound": [{"from": "aws/ec2/vpc", "as": "VpcId"}]
    }
  ]
}
```

| Поле | Значення |
|--|--|
| `key` | Унікальний ключ ресурсу в межах колекції. |
| `provider`, `address` | Провайдер і `service.resource`, через які створюється ресурс. |
| `identity` | Поле відповіді, що містить ідентифікатор ресурсу. |
| `addressed_by` | Параметр запиту, який приймає цей ідентифікатор для операцій читання, оновлення й видалення. |
| `write_once` | Вхідні дані запиту, які надсилаються лише під час створення ресурсу. |
| `desired` | Властивості, що підтримуються під час кожного приведення у відповідність.  Значенням може бути типізована прив'язка, наприклад `{"from": "self", "attribute": "key"}`, вхідне значення, значення із середовища або атрибут іншого ресурсу. |
| `inbound` | Залежності: `[{"from": "<key>", "as": "<parameter>"}]` передає ідентичність ресурсу `<key>` як `<parameter>` і впорядковує ресурси для створення й знищення. |

<br/>

Вилучені поля `params` і `correlationParam` відхиляються.  Повний формат визначає [omnisdk](https://github.com/stackql-labs/omnisdk).

## Приведення у відповідність {#converge}

Інструкція `INSERT` у `stackql_preview.iac.run` з файлом специфікації, іменем колекції та областю виконання приводить колекцію у відповідність:

```sql
INSERT INTO stackql_preview.iac.run (resources_file, collection, state, region)
VALUES ('/path/to/resources.json', 'my-collection', 'demo', 'ap-southeast-2')
RETURNING *;
```

Рядки результату містять `key` (`<collection>/<resource_key>`), `status` і `identity`.  Повторне виконання тієї самої інструкції перевіряє ідемпотентність: ідентичності не повинні змінитися, і нічого не дублюється.  `status = 'applied'` повідомляється й для ресурсу, який не потребував змін.  Надалі приводьте у відповідність за найновішим документом бажаного стану: повторне застосування старішого документа є зміною і може запитати видалення полів, яких старіший документ не оголошує.

### Типові конфігурації {#blueprints}

Типова конфігурація формує специфікацію з кількох вхідних значень.  `aws_vpc_subnet` - це VPC і підмережа в ній; `region`, `vpc_cidr` і `subnet_cidr` обов'язкові, а `vpc_tags` і `subnet_tags` - об'єкти JSON.  Її блоки CIDR незмінні, тому зміна в них відхиляється замість заміни ресурсів, а теги застосовуються під час створення й не приводяться у відповідність:

```sql
INSERT INTO stackql_preview.iac.run (blueprint, collection, region, vpc_cidr, subnet_cidr)
VALUES ('aws_vpc_subnet', 'my-vpc', 'ap-southeast-2', '10.42.0.0/16', '10.42.1.0/24')
RETURNING *;
```

Відсутнє вхідне значення спричиняє помилку ще до надсилання будь-чого, наприклад `omnisdk: vpc_cidr is required`.

## Попередній перегляд і застосування {#preview-and-apply}

Інструкція `SELECT` для `stackql_preview.iac.plan` зі специфікацією безпосередньо в інструкції попередньо показує приведення у відповідність, нічого не змінюючи:

```sql
SELECT resource_key, action, reason, depends_on, change_set
FROM stackql_preview.iac.plan
WHERE collection = 'my-collection' AND resources = '<inline JSON specification>';
```

`action` має значення `create`, `update`, `replace`, `no-op` або `unknown` (повідомляється, наприклад, для ресурсу, що залежить від ще не створеного ресурсу).  `depends_on` - масив JSON.  Кожен рядок містить той самий `change_set`, який застосовує інструкція `INSERT` у те саме відношення:

```sql
INSERT INTO stackql_preview.iac.plan (collection, change_set)
VALUES ('my-collection', '<change_set>')
RETURNING status;
```

- Використовуйте ті самі `collection`, `state`, стовпці області й вхідні дані, що й для попереднього перегляду.
- Застосування повторно перевіряє план, утримуючи оренду колекції, і відхиляється як неактуальне, якщо стан змінився після попереднього перегляду; у такому разі виконайте попередній перегляд знову.
- Набір змін - це JSON усередині рядкового літерала SQL, тому кожен `'` і кожен `\` у ньому потрібно подвоїти.

## Знищення {#destroy}

Інструкція `DELETE` з `stackql_preview.iac.run` з тими самими колекцією, станом і областю, що й під час приведення у відповідність, знищує колекцію, починаючи із залежних ресурсів:

```sql
DELETE FROM stackql_preview.iac.run
WHERE collection = 'my-collection' AND state = 'demo' AND region = 'ap-southeast-2'
RETURNING *;
```

Рядки результату містять `key`, `status` і, якщо ресурс не було знищено, `reason`.  Рядок зі `status = 'outstanding'` означає, що ресурс залишився, і інструкція завершується помилкою `IaC operation did not complete successfully for key <key> (status outstanding); inspect the journal`.

Якщо додати `keys`, знищуються лише вказані ресурси.  Порожній вибір є помилкою, а ресурс, від якого залежать ресурси, що залишаються, не видаляється:

```sql
DELETE FROM stackql_preview.iac.run
WHERE collection = 'my-collection' AND state = 'demo' AND region = 'ap-southeast-2'
  AND keys = '["aws/ec2/subnet"]'
RETURNING *;
```

Після часткового знищення вилучіть видалені оголошення зі специфікації, перш ніж знову приводити її у відповідність: без [очищення](#pruning-omitted-resources) пропущення ресурсу не видаляє його, а повторне застосування його оголошення створює його знову.

## Очищення пропущених ресурсів {#pruning-omitted-resources}

Починаючи з `v1.2.1028`, приведення у відповідність може також видаляти те, чого специфікація більше не оголошує.  Передайте повний бажаний стан із `prune = 1`.  Книга обліку надає ідентичність кожного пропущеного ресурсу; StackQL спочатку приводить у відповідність ресурси, що залишаються, а потім видаляє пропущені, починаючи із залежних:

```sql
INSERT INTO stackql_preview.iac.run (resources_file, collection, state, region, prune)
VALUES ('/path/to/smaller-collection.json', 'my-collection', 'demo', 'ap-southeast-2', 1)
RETURNING *;
```

Щоб спочатку переглянути видалення, додайте `prune = 1` до попереднього перегляду.  Кожен пропущений ресурс повертається з `action = 'delete'` і `reason = 'Omitted from desired state'`, а повернутий набір змін містить очищення, тому його застосування за допомогою `INSERT INTO stackql_preview.iac.plan` видаляє саме те, що показав попередній перегляд:

```sql
SELECT resource_key, action, reason, change_set
FROM stackql_preview.iac.plan
WHERE collection = 'my-collection' AND resources = '<inline JSON specification>' AND prune = 1;
```

Очищення відхиляється ще до будь-яких змін у таких випадках:

- Специфікація порожня: `omnisdk: pruning requires a nonempty desired state; use Destroy to remove the whole collection`.  Щоб видалити всю колекцію, використовуйте [`DELETE FROM stackql_preview.iac.run`](#destroy).
- Пропущений ресурс не має підтвердженої ідентичності в книзі обліку, наприклад після перерваного запуску: `omnisdk: cannot prune <key> without a confirmed identity`.  Спочатку усуньте цю проблему за допомогою [відновлення](#recovery).
- Ресурс, що залишається, залежить від пропущеного: `omnisdk: cannot prune <key>: retained resource <key> depends on it`.

`prune` приймає лише `0` або `1`; будь-яке інше значення спричиняє помилку `IaC prune must be 0 or 1`.  Не вказуйте `prune`, щоб зберегти ресурси, відсутні в специфікації.

## Розташування книги обліку й стану {#ledger-and-state-location}

Кореневий каталог стану - `<approot>/iac`, де кореневий каталог застосунку за замовчуванням - `.stackql` у робочому каталозі процесу StackQL (або значення [`--approot`](/command-line-usage/global-flags)); `iacStateRoot` у `--preview` перевизначає його.  Книга обліку зберігається в `<root>/ledger/<collection>/`, а журнали запусків - у `<root>/journal/`; зі `state = 'demo'` вони переміщуються в `<root>/demo/ledger/<collection>/` і `<root>/demo/journal/`.  Значення `state` має бути відносним іменем усередині кореневого каталогу.  Якщо ввімкнено [керування доступом](/command-line-usage/access-management), кореневий каталог додатково розділяється за атрибутом `tenant` сторони, що викликає, або за ідентифікатором principal.  Шляхи до файлів (`resources_file`, `inputs_file`, накладання `@file`) стосуються файлової системи процесу StackQL, якою для сервера MCP або сервера мережевого протоколу PostgreSQL є машина, на якій працює сервер.

Наведений нижче запит читає ідентичність і фазу кожного ресурсу в колекції:

```sql
SELECT resource_key, identity, phase, version
FROM stackql_preview.iac.ledger
WHERE collection = 'my-collection' AND state = 'demo';
```

Стовпці книги обліку: `address`, `addressed_by`, `collection`, `depends_on`, `identity`, `key`, `phase` (`live` або `pending`), `provider`, `resource_key` і `version`.  `identity` рядка `pending` - це попередня зафіксована ідентичність, а не доказ того, що незавершена операція відбулася.

Залишайте `collection`, `state`, стовпці області, кореневий каталог стану й будь-яке [накладання документів](#provider-overlays) однаковими для кожного запуску розгортання: інше розташування книги обліку може створити дублікати ресурсів.  Ніколи не видаляйте, не переміщуйте й не редагуйте книгу обліку чи журнали, щоб обійти помилку, і ніколи не переходьте на нове ім'я колекції, щоб її оминути; спочатку перегляньте повернуті рядки й журнал.

## Відновлення {#recovery}

Перервана або невдала операція може залишити запис книги обліку в стані `pending`, наприклад створення з невідомим результатом або видалення, яке провайдер не завершив.  Поки запис незавершений, знищення завершується помилкою `<key> has unresolved intent; recover its outcome before destroying this collection`, а попередній перегляд, що містить цей ключ, - помилкою `<key> has unresolved intent; recover it before planning`.  Нічого не відтворюється автоматично.

1. Прочитайте запис і запам'ятайте його `version`:

   ```sql
   SELECT resource_key, identity, phase, version
   FROM stackql_preview.iac.ledger
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet';
   ```

2. З'ясуйте фактичний результат у провайдера й переконайтеся, що операція більше не виконується.  Перевірте завершення й готовність, а не лише існування; теги не є доказом.

3. Запишіть результат із версією з кроку 1 (і `state`, якщо розгортання його використовує).  `absent` очищає невирішене перше створення:

   ```sql
   UPDATE stackql_preview.iac.recover SET outcome = 'absent'
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet' AND version = '1'
   RETURNING *;
   ```

   `applied` записує завершену операцію з її перевіреною ідентичністю:

   ```sql
   UPDATE stackql_preview.iac.recover SET outcome = 'applied', identity = 'subnet-0123456789abcdef0'
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet' AND version = '3'
   RETURNING *;
   ```

4. Знову виконайте початкове приведення у відповідність з тими самими колекцією, станом, вхідними даними й специфікацією.

`absent` відхиляється, якщо запис не є першим створенням без попередньої ідентичності й без залежних ресурсів.  `applied` потребує `identity` і не може замінити попередню ідентичність.  Рядки результату містять `key`, `identity` і `status` (`recovered_absent` або `recovered_applied`).  Неактуальна версія відхиляється (`ledger: version conflict: recovery observed 2, current 1`), так само як і запис, що не є незавершеним (`<collection>/<key> is not pending`).  Кожне відновлення записує в журнал довговічне твердження.

## Накладання провайдерів {#provider-overlays}

Розгортання, якому потрібні зміни в документах провайдера, наприклад маршрут оновлення, якого немає в опублікованому провайдері, може перед приведенням у відповідність застосувати накладання до документів провайдера в межах сеансу за допомогою [`SET "$.document_merge"`](/getting-started/provider-sessions#document-merge):

```sql
SET "$.document_merge" = '@/absolute/path/merge.json';

INSERT INTO stackql_preview.iac.run (collection, region, resources_file, inputs_file)
VALUES ('my-collection', 'ap-southeast-2', '/path/to/resources.json', '/path/to/inputs.json')
RETURNING *;

UNSET "$.document_merge";
```

Накладання діє в межах сеансу, тому в повторно відкритій оболонці перед продовженням розгортання потрібно знову виконати `SET`.

## Через сервер MCP {#through-the-mcp-server}

Запустіть [сервер MCP](/command-line-usage/mcp) з явним увімкненням можливостей попередньої версії, наприклад `stackql mcp --mcp.server.type=stdio --preview '{"unstable":true}'`.  [`run_select_query`](/mcp/run_select_query) виконує `SELECT` для `plan` і `ledger`, `SHOW` і `DESCRIBE`; [`run_mutation_query`](/mcp/run_mutation_query) виконує інструкції `INSERT`, `DELETE` і `UPDATE`.  Кожен виклик інструмента - це новий сеанс, тому розміщуйте `SET "$.document_merge" = ...;` та інструкцію, якій він потрібен, в одному пакеті `sql`.  Рішення щодо кожного виклику ухвалює режим сервера:

| Інструкція | Клас | `read_only` | `safe` (за замовчуванням) | `delete_safe` | `full_access` |
|--|--|--|--|--|--|
| `SELECT` для `plan` або `ledger`, `SHOW`, `DESCRIBE` | `select` | дозволено | дозволено | дозволено | дозволено |
| `INSERT INTO` `run` або `plan`, `UPDATE` `recover` | `mutation_create` | відхилено | потрібне схвалення | дозволено | дозволено |
| `DELETE FROM` `run`; `INSERT INTO` `run` зі стовпцем `prune` (починаючи з `v1.2.1028`) | `mutation_delete` | відхилено | потрібне схвалення | потрібне схвалення | дозволено |
| Пакет, що містить `SET` або `UNSET` | `unknown` | відхилено | потрібне схвалення | потрібне схвалення | дозволено |

<br/>

Приведення у відповідність і знищення можуть тривати довше за `request_timeout` сервера.  Якщо [розширення завдань](/command-line-usage/mcp#tasks) ввімкнено на сервері й оголошено клієнтом, одна інструкція `INSERT` або `DELETE` для `stackql_preview.iac.run` чи `INSERT` для `stackql_preview.iac.plan` виконується як завдання з власним тайм-аутом (за замовчуванням 30 хвилин); пакет, що також містить `SET`, виконується синхронно.  Приведення у відповідність або знищення, що перевищило тайм-аут, могло вже змінити ресурси, тому перед повторною спробою прочитайте книгу обліку.  Якщо ввімкнено [розширення навичок](/command-line-usage/mcp#skills), сервер також надає агентові навичку `stackql-iac`, яка описує ці інструкції.

## Дозволи {#permissions}

Якщо ввімкнено [керування доступом](/command-line-usage/access-management), приведення у відповідність потребує дозволу `execute` для `host/sql/insert` і `host/iac/run`, знищення - для `host/sql/delete` і `host/iac/destroy`, а відновлення - для `host/sql/update` і `host/iac/recover`, на додачу до дозволів на операції провайдера й облікові дані, потрібних ресурсам.  Приведення у відповідність із `prune = 1` та `INSERT` у `plan`, що застосовує набір змін з очищенням, також потребують дозволу `execute` для `host/iac/destroy`.

## Усунення несправностей {#troubleshooting}

- `'state' must name a directory inside the iac state root`: використовуйте відносне ім'я без `..`.
- `ledger accepts collection, state and optional resource_key predicates`: вилучіть `region` та інші стовпці області із запитів читання книги обліку.
- Помилки облікових даних під час знищення: конфігурація `--auth` передається лише для провайдера першого ресурсу під час приведення у відповідність або попереднього перегляду.  Знищення, а також провайдери після першого визначають облікові дані з власних налаштувань документа провайдера та змінних середовища.
- Невдалий запуск, який повідомляє, що його ресурси компенсовано і жоден не залишився необробленим, залишає в книзі обліку надгробні записи для цих ключів.  Перш ніж знову приводити у відповідність, переконайтеся, що старих ресурсів у провайдера більше немає.
