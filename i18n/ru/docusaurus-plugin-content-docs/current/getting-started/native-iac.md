---
title: Нативная IaC (предварительная версия)
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - инфраструктура как код
  - iac
  - желаемое состояние
  - приведение в соответствие
  - предварительная версия
description: "Приведение в соответствие, предварительный просмотр, применение, уничтожение и восстановление облачных развертываний по спецификации желаемого состояния ресурсов с помощью SQL-инструкций к отношениям stackql_preview.iac - предварительная возможность StackQL."
image: "/img/stackql-featured-image.png"
---

См. также:  
[[ Транзакции ]](/language-spec/transactions) [[ Сеансы провайдеров и секреты ]](/getting-started/provider-sessions) [[` mcp `]](/command-line-usage/mcp) [[ Глобальные флаги ]](/command-line-usage/global-flags)

StackQL предоставляет движок желаемого состояния в виде SQL-отношений в `stackql_preview.iac`.  Именованная коллекция ресурсов, объявленная в JSON-спецификации ресурсов или сформированная из встроенной типовой конфигурации, приводится в соответствие с помощью `INSERT`, предварительно просматривается с помощью `SELECT`, уничтожается с помощью `DELETE` и восстанавливается с помощью `UPDATE`.  StackQL записывает в локальную книгу учета, какими ресурсами он управляет, вместе с их идентификаторами и зависимостями, и последующие запуски для той же коллекции используют эту книгу учета, чтобы обновлять или удалять те же ресурсы.  Книга учета хранит сведения о владении и ходе выполнения, а не копию атрибутов ресурсов: желаемое состояние сравнивается с актуальным состоянием провайдера при каждом запуске.

:::caution[Предварительная версия]

Нативная IaC доступна в предварительной версии: поведение, синтаксис и вывод могут меняться между выпусками без уведомления, поэтому не полагайтесь на нее в рабочей среде.  Описанные здесь глаголы SQL доступны в StackQL `v1.1.975` и более поздних версиях.  Выпуски с `v1.0` по `v1.1.959` вместо этого использовали `SELECT` для `stackql_preview.iac.run` и `stackql_preview.iac.destroy`; ни одна из этих форм больше не принимается.

:::

Нативная IaC существует отдельно от [stackql-deploy](https://stackql-deploy.io/), фреймворка развертывания StackQL, который выполняет обычные запросы StackQL из манифеста и не хранит собственного состояния.

## Включение нативной IaC {#enabling-native-iac}

Отношения существуют, только если StackQL запущен с явным включением предварительных возможностей.  Без него инструкция завершается ошибкой `could not locate table`:

```bash
stackql shell --preview '{"unstable":true}'
```

Тот же флаг работает с `exec`, `srv` и `mcp`.  Ключ `iacStateRoot` флага `--preview` переносит книгу учета из расположения по умолчанию в корневом каталоге приложения (см. [Книга учета и расположение состояния](#ledger-and-state-location)):

```bash
stackql shell --preview '{"unstable":true,"iacStateRoot":"/srv/stackql/iac"}'
```

Для приведения в соответствие, предварительного просмотра и уничтожения также нужны учетные данные для провайдеров из спецификации, которые определяются так же, как для любого другого запроса.

## Отношения и глаголы {#relations-and-verbs}

<div className="table-stack-mobile">

| Инструкция | Действие |
|--|--|
| `INSERT INTO stackql_preview.iac.run` | Приводит коллекцию в соответствие с желаемым состоянием: создает, обновляет или оставляет без изменений каждый ресурс. |
| `DELETE FROM stackql_preview.iac.run` | Уничтожает ресурсы коллекции, используя идентификаторы и зависимости из книги учета.  Зависимые ресурсы удаляются первыми. |
| `SELECT ... FROM stackql_preview.iac.plan` | Выполняет предварительный просмотр приведения в соответствие: одна строка на каждый ресурс с запланированным действием и набором изменений.  Читает книгу учета и состояние провайдера; не отправляет изменений данных и ничего не записывает. |
| `INSERT INTO stackql_preview.iac.plan` | Применяет набор изменений, возвращенный предварительным просмотром. |
| `UPDATE stackql_preview.iac.recover` | Записывает проверенный оператором результат для ожидающей записи книги учета.  Только локальная книга учета; без вызовов провайдера. |
| `SELECT ... FROM stackql_preview.iac.ledger` | Читает идентификаторы и фазы ресурсов.  Без блокировок, журналов и вызовов провайдера. |
| `INSERT INTO stackql_preview.iac.run (blueprint, ...)` | Приводит в соответствие встроенную типовую конфигурацию, например `aws_vpc_subnet`. |

</div>

<br/>

Любой другой глагол отклоняется с сообщением, в котором указана инструкция, которую следует использовать, например `SELECT` из `run`:

```sql
/*
SELECT * FROM stackql_preview.iac.run WHERE collection = 'demo';
-- FAILS with use INSERT INTO stackql_preview.iac.run to converge or DELETE FROM stackql_preview.iac.run to destroy
*/
```

### Обнаружение {#discovery}

`SHOW` и `DESCRIBE` выводят список отношений и того, что они принимают, не требуют коллекции и не выполняют вызовов провайдеров:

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

`SHOW METHODS` выводит глаголы и обязательные входные данные отношения:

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

`SHOW METHODS IN stackql_preview.iac.plan` выводит `preview` (`SELECT`, требует `collection` и `resources`) и `apply` (`INSERT`, требует `collection` и `change_set`).  `DESCRIBE stackql_preview.iac.plan` выводит пять столбцов предварительного просмотра, а `DESCRIBE EXTENDED stackql_preview.iac.aws_vpc_subnet` - входные данные типовой конфигурации.  `DESCRIBE` для `run`, `ledger` или `recover` отвечает, что отношение принимает спецификацию, а не столбцы.

## Правила инструкций {#statement-rules}

- Всегда используйте полное имя `stackql_preview.iac.<relation>`.
- Для `INSERT` нужен список столбцов и ровно одна строка `VALUES`.
- Каждое значение - строковый или числовой литерал; выражения, например `concat(...)`, отклоняются.  JSON передается в строковом литерале SQL.  [Переменные сеанса](/getting-started/session-variables) (`$name`) сначала заменяются литералами, поэтому принимаются.
- `WHERE` принимает только предикаты вида `column = literal`, соединенные `AND`; `LIKE`, `>`, `OR` и `ORDER BY` отклоняются.
- С `RETURNING *` инструкция возвращает строки своего результата.  Без него приведение в соответствие или уничтожение тоже выполняется до конца, но не возвращает строк и завершается ошибкой, если какой-либо ресурс завершился сбоем или остался незавершенным.
- Если какой-либо ресурс завершился сбоем, ошибкой или остался незавершенным, инструкция завершается ошибкой, и `stackql exec` завершается с кодом `1`; с `RETURNING *` диагностические строки по-прежнему возвращаются.

## Параметры {#parameters}

| Параметр | Используется в | Правило |
|--|--|--|
| `collection` | все инструкции | Обязательный.  Префикс ключей книги учета, область аренды и способ, которым последующие запуски обращаются к тем же ресурсам. |
| `resources` | `run` `INSERT`, `plan` `SELECT` | [Спецификация ресурсов](#resource-specification) в формате JSON, переданная непосредственно в инструкции.  Единственный источник, который принимает предварительный просмотр. |
| `resources_file` | `run` `INSERT` | Путь к файлу JSON-спецификации, который читает процесс StackQL. |
| `blueprint` | `run` `INSERT` | Дескриптор [типовой конфигурации](#blueprints), например `aws_vpc_subnet`; ее входные данные передаются в дополнительных столбцах. |
| `inputs` | `run` `INSERT`, `plan` | Один JSON-объект входных данных для привязок.  Числа JSON сохраняют точность; строки - это литеральные значения, а не SQL или шаблоны. |
| `inputs_file` | `run` `INSERT`, `plan` | Путь к файлу с таким же объектом.  Укажите `inputs` или `inputs_file`, но не оба. |
| `state` | все инструкции | Необязательный.  Имя каталога относительно корневого каталога состояния IaC и внутри него.  По умолчанию: сам корневой каталог. |
| `region` и любой другой столбец | `run`, `plan` | StackQL их не использует: они передаются как область выполнения запуска (параметры провайдера).  Отклоняются отношениями `ledger` и `recover`. |
| `run_id` | `run` | Необязательный.  Если он не указан, StackQL помечает каждое выполнение уникальным идентификатором вида `<UTC timestamp>-<random>`; явный идентификатор должен быть уникальным в каталоге состояния. |
| `prune` | `run` `INSERT`, `plan` `SELECT` | Необязательный, `0` (по умолчанию) или `1`.  При `1` ресурсы, записанные в книге учета коллекции, но отсутствующие в спецификации, удаляются.  См. [Удаление пропущенных ресурсов](#pruning-omitted-resources).  Начиная с `v1.2.1028`. |
| `change_set` | `plan` `INSERT` | Обязательный.  Строковое значение `change_set` из строки предварительного просмотра. |
| `keys` | `run` `DELETE` | Необязательный.  Непустой JSON-массив ключей ресурсов для частичного уничтожения, например `'["aws/ec2/subnet"]'`. |
| `resource_key` | `ledger`, `recover` | Необязательный фильтр для `ledger`; обязательный для `recover`. |
| `version`, `outcome`, `identity` | `recover` | См. [Восстановление](#recovery). |

<br/>

Для `INSERT INTO stackql_preview.iac.run` нужен ровно один из параметров `blueprint`, `resources` или `resources_file`.  Для `SELECT FROM stackql_preview.iac.plan` обязательны `collection` и `resources`.  `ledger` принимает только `collection`, `state` и `resource_key`.  `recover` принимает `collection`, `state`, `resource_key` и `version` в `WHERE` и только `outcome` и `identity` в `SET`.

## Спецификация ресурсов {#resource-specification}

Спецификация - это JSON-список ресурсов или объект, член `resources` которого является этим списком.  Ключи ресурсов должны быть уникальными.  Каждый ресурс указывает свой провайдер, адрес `service.resource`, через который он создается, поле ответа, содержащее его идентификатор, и параметр запроса, который адресует ресурс по этому идентификатору, а также свои желаемые свойства и зависимости от других ресурсов.  Следующая спецификация из [примеров omnisdk](https://github.com/stackql-labs/omnisdk/tree/main/cicd/examples/aws-vpc-subnet) объявляет VPC в AWS и подсеть, которая зависит от этого VPC:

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

| Поле | Значение |
|--|--|
| `key` | Уникальный ключ ресурса в коллекции. |
| `provider`, `address` | Провайдер и `service.resource`, через который создается ресурс. |
| `identity` | Поле ответа, содержащее идентификатор ресурса. |
| `addressed_by` | Параметр запроса, который принимает этот идентификатор для чтения, обновления и удаления. |
| `write_once` | Входные данные запроса, которые отправляются только при создании ресурса. |
| `desired` | Свойства, которые поддерживаются при каждом приведении в соответствие.  Значением может быть типизированная привязка, например `{"from": "self", "attribute": "key"}`, входное значение, значение из среды или атрибут другого ресурса. |
| `inbound` | Зависимости: `[{"from": "<key>", "as": "<parameter>"}]` передает идентификатор ресурса `<key>` как `<parameter>` и задает порядок ресурсов при создании и уничтожении. |

<br/>

Выведенные из эксплуатации поля `params` и `correlationParam` отклоняются.  Полный формат определяется [omnisdk](https://github.com/stackql-labs/omnisdk).

## Приведение в соответствие {#converge}

Инструкция `INSERT` в `stackql_preview.iac.run` с файлом спецификации, именем коллекции и областью выполнения приводит коллекцию в соответствие:

```sql
INSERT INTO stackql_preview.iac.run (resources_file, collection, state, region)
VALUES ('/path/to/resources.json', 'my-collection', 'demo', 'ap-southeast-2')
RETURNING *;
```

Строки результата содержат `key` (`<collection>/<resource_key>`), `status` и `identity`.  Повторное выполнение той же инструкции проверяет идемпотентность: идентификаторы не должны меняться, и ничего не дублируется.  `status = 'applied'` сообщается и для ресурса, которому не потребовалось изменений.  Продолжайте приведение в соответствие с последним документом желаемого состояния: повторное применение более старого документа - это изменение, и оно может запросить удаление полей, которые более старый документ не объявляет.

### Типовые конфигурации {#blueprints}

Типовая конфигурация формирует спецификацию из нескольких входных значений.  `aws_vpc_subnet` - это VPC и подсеть внутри этого VPC; `region`, `vpc_cidr` и `subnet_cidr` обязательны, а `vpc_tags` и `subnet_tags` - JSON-объекты.  Ее блоки CIDR неизменяемы, поэтому их изменение отклоняется, а не приводит к замене ресурсов, а теги применяются при создании и не приводятся в соответствие:

```sql
INSERT INTO stackql_preview.iac.run (blueprint, collection, region, vpc_cidr, subnet_cidr)
VALUES ('aws_vpc_subnet', 'my-vpc', 'ap-southeast-2', '10.42.0.0/16', '10.42.1.0/24')
RETURNING *;
```

Отсутствие входного значения приводит к ошибке до отправки чего-либо, например `omnisdk: vpc_cidr is required`.

## Предварительный просмотр и применение {#preview-and-apply}

Инструкция `SELECT` для `stackql_preview.iac.plan` со спецификацией, переданной непосредственно в инструкции, выполняет предварительный просмотр приведения в соответствие, ничего не изменяя:

```sql
SELECT resource_key, action, reason, depends_on, change_set
FROM stackql_preview.iac.plan
WHERE collection = 'my-collection' AND resources = '<inline JSON specification>';
```

`action` принимает значения `create`, `update`, `replace`, `no-op` или `unknown` (сообщается, например, для ресурса, который зависит от еще не созданного ресурса).  `depends_on` - JSON-массив.  Каждая строка содержит один и тот же `change_set`, который применяется инструкцией `INSERT` в то же отношение:

```sql
INSERT INTO stackql_preview.iac.plan (collection, change_set)
VALUES ('my-collection', '<change_set>')
RETURNING status;
```

- Используйте те же `collection`, `state`, столбцы области и входные данные, что и при предварительном просмотре.
- При применении план перепроверяется под арендой коллекции и отклоняется как неактуальный, если состояние изменилось после предварительного просмотра; в этом случае выполните предварительный просмотр снова.
- Набор изменений - это JSON внутри строкового литерала SQL, поэтому каждый символ `'` и каждый символ `\` в нем нужно удваивать.

## Уничтожение {#destroy}

Инструкция `DELETE` из `stackql_preview.iac.run` с той же коллекцией, тем же состоянием и той же областью, что и при приведении в соответствие, уничтожает коллекцию, начиная с зависимых ресурсов:

```sql
DELETE FROM stackql_preview.iac.run
WHERE collection = 'my-collection' AND state = 'demo' AND region = 'ap-southeast-2'
RETURNING *;
```

Строки результата содержат `key`, `status` и, если ресурс не был уничтожен, `reason`.  Строка со `status = 'outstanding'` означает, что ресурс остался, и инструкция завершается ошибкой `IaC operation did not complete successfully for key <key> (status outstanding); inspect the journal`.

Если добавить `keys`, уничтожаются только указанные ресурсы.  Пустой выбор - это ошибка, а ресурс, от которого зависят сохраняемые ресурсы, не удаляется:

```sql
DELETE FROM stackql_preview.iac.run
WHERE collection = 'my-collection' AND state = 'demo' AND region = 'ap-southeast-2'
  AND keys = '["aws/ec2/subnet"]'
RETURNING *;
```

После частичного уничтожения удалите объявления удаленных ресурсов из спецификации, прежде чем снова выполнять приведение в соответствие: без [удаления пропущенных ресурсов](#pruning-omitted-resources) пропуск ресурса не удаляет его, а повторное применение его объявления создает его заново.

## Удаление пропущенных ресурсов {#pruning-omitted-resources}

Начиная с `v1.2.1028` приведение в соответствие может также удалять то, что спецификация больше не объявляет.  Передайте полное желаемое состояние с `prune = 1`.  Идентификатор каждого пропущенного ресурса берется из книги учета; StackQL сначала приводит в соответствие сохраняемые ресурсы, а затем удаляет пропущенные, начиная с зависимых:

```sql
INSERT INTO stackql_preview.iac.run (resources_file, collection, state, region, prune)
VALUES ('/path/to/smaller-collection.json', 'my-collection', 'demo', 'ap-southeast-2', 1)
RETURNING *;
```

Чтобы сначала проверить удаления, добавьте `prune = 1` в предварительный просмотр.  Каждый пропущенный ресурс возвращается с `action = 'delete'` и `reason = 'Omitted from desired state'`, а возвращенный набор изменений включает удаление пропущенных ресурсов, поэтому его применение с помощью `INSERT INTO stackql_preview.iac.plan` удаляет ровно то, что было показано при предварительном просмотре:

```sql
SELECT resource_key, action, reason, change_set
FROM stackql_preview.iac.plan
WHERE collection = 'my-collection' AND resources = '<inline JSON specification>' AND prune = 1;
```

Удаление пропущенных ресурсов отклоняется до внесения каких-либо изменений в следующих случаях:

- Спецификация пуста: `omnisdk: pruning requires a nonempty desired state; use Destroy to remove the whole collection`.  Чтобы удалить всю коллекцию, используйте [`DELETE FROM stackql_preview.iac.run`](#destroy).
- У пропущенного ресурса нет подтвержденного идентификатора в книге учета, например после прерванного запуска: `omnisdk: cannot prune <key> without a confirmed identity`.  Сначала выполните [восстановление](#recovery).
- От пропущенного ресурса зависит сохраняемый ресурс: `omnisdk: cannot prune <key>: retained resource <key> depends on it`.

`prune` принимает только `0` или `1`; любое другое значение приводит к ошибке `IaC prune must be 0 or 1`.  Не указывайте `prune`, чтобы сохранить ресурсы, которые отсутствуют в спецификации.

## Книга учета и расположение состояния {#ledger-and-state-location}

Корневой каталог состояния - `<approot>/iac`, где корневой каталог приложения по умолчанию - `.stackql` в рабочем каталоге процесса StackQL (или значение [`--approot`](/command-line-usage/global-flags)); `iacStateRoot` в `--preview` переопределяет его.  Книга учета хранится в `<root>/ledger/<collection>/`, а журналы запусков - в `<root>/journal/`; при `state = 'demo'` они перемещаются в `<root>/demo/ledger/<collection>/` и `<root>/demo/journal/`.  Значение `state` должно быть относительным именем внутри корневого каталога.  Если включено [управление доступом](/command-line-usage/access-management), корневой каталог дополнительно разделяется по атрибуту `tenant` вызывающей стороны или идентификатору субъекта.  Пути к файлам (`resources_file`, `inputs_file`, наложения `@file`) относятся к файловой системе процесса StackQL, то есть для MCP-сервера или сервера сетевого протокола PostgreSQL - к файловой системе хоста сервера.

Следующий запрос читает идентификатор и фазу каждого ресурса в коллекции:

```sql
SELECT resource_key, identity, phase, version
FROM stackql_preview.iac.ledger
WHERE collection = 'my-collection' AND state = 'demo';
```

Столбцы книги учета: `address`, `addressed_by`, `collection`, `depends_on`, `identity`, `key`, `phase` (`live` или `pending`), `provider`, `resource_key` и `version`.  `identity` в строке `pending` - это предыдущий зафиксированный идентификатор, а не доказательство того, что ожидающая операция была выполнена.

Сохраняйте одинаковыми `collection`, `state`, столбцы области, корневой каталог состояния и любое [наложение документа](#provider-overlays) для каждого запуска развертывания: другое расположение книги учета может привести к созданию дублирующихся ресурсов.  Никогда не удаляйте, не перемещайте и не редактируйте книгу учета или журналы, чтобы обойти ошибку, и никогда не переходите ради этого на новое имя коллекции; сначала изучите возвращенные строки и журнал.

## Восстановление {#recovery}

Прерванная или неудачная операция может оставить запись книги учета в фазе `pending`, например создание с неизвестным результатом или удаление, которое провайдер не завершил.  Пока запись ожидает, уничтожение завершается ошибкой `<key> has unresolved intent; recover its outcome before destroying this collection`, а предварительный просмотр, включающий этот ключ, - ошибкой `<key> has unresolved intent; recover it before planning`.  Ничего не воспроизводится автоматически.

1. Прочитайте запись и запомните ее `version`:

   ```sql
   SELECT resource_key, identity, phase, version
   FROM stackql_preview.iac.ledger
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet';
   ```

2. Установите фактический результат у провайдера и убедитесь, что операция больше не выполняется.  Проверяйте завершение и готовность, а не только существование; теги не являются доказательством.

3. Запишите результат с версией из шага 1 (и `state`, если развертывание его использует).  `absent` снимает неразрешенное первое создание:

   ```sql
   UPDATE stackql_preview.iac.recover SET outcome = 'absent'
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet' AND version = '1'
   RETURNING *;
   ```

   `applied` записывает завершенную операцию с ее проверенным идентификатором:

   ```sql
   UPDATE stackql_preview.iac.recover SET outcome = 'applied', identity = 'subnet-0123456789abcdef0'
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet' AND version = '3'
   RETURNING *;
   ```

4. Снова выполните исходное приведение в соответствие с той же коллекцией, тем же состоянием, теми же входными данными и той же спецификацией.

`absent` отклоняется, если запись не является первым созданием без предыдущего идентификатора и без зависимых ресурсов.  Для `applied` нужен `identity`, и он не может заменить предыдущий идентификатор.  Строки результата содержат `key`, `identity` и `status` (`recovered_absent` или `recovered_applied`).  Неактуальная версия отклоняется (`ledger: version conflict: recovery observed 2, current 1`), как и запись, которая не находится в ожидании (`<collection>/<key> is not pending`).  Каждое восстановление записывает в журнал постоянное утверждение.

## Наложения провайдера {#provider-overlays}

Развертывание, которому нужны изменения документов провайдера, например маршрут обновления, которого нет в опубликованном провайдере, может перед приведением в соответствие применить наложение к документам провайдера в том виде, в каком их видит сеанс, с помощью [`SET "$.document_merge"`](/getting-started/provider-sessions#document-merge):

```sql
SET "$.document_merge" = '@/absolute/path/merge.json';

INSERT INTO stackql_preview.iac.run (collection, region, resources_file, inputs_file)
VALUES ('my-collection', 'ap-southeast-2', '/path/to/resources.json', '/path/to/inputs.json')
RETURNING *;

UNSET "$.document_merge";
```

Наложение действует в пределах сеанса, поэтому в заново открытой оболочке перед продолжением развертывания нужно снова выполнить `SET`.

## Через MCP-сервер {#through-the-mcp-server}

Запустите [MCP-сервер](/command-line-usage/mcp) с явным включением предварительных возможностей, например `stackql mcp --mcp.server.type=stdio --preview '{"unstable":true}'`.  [`run_select_query`](/mcp/run_select_query) выполняет `SELECT` для `plan` и `ledger`, `SHOW` и `DESCRIBE`; [`run_mutation_query`](/mcp/run_mutation_query) выполняет инструкции `INSERT`, `DELETE` и `UPDATE`.  Каждый вызов инструмента - это отдельный сеанс, поэтому помещайте `SET "$.document_merge" = ...;` и инструкцию, которой он нужен, в один пакет `sql`.  Каждый вызов обрабатывается в соответствии с режимом сервера:

| Инструкция | Класс | `read_only` | `safe` (по умолчанию) | `delete_safe` | `full_access` |
|--|--|--|--|--|--|
| `SELECT` для `plan` или `ledger`, `SHOW`, `DESCRIBE` | `select` | разрешено | разрешено | разрешено | разрешено |
| `INSERT INTO` `run` или `plan`, `UPDATE` `recover` | `mutation_create` | отклонено | требуется подтверждение | разрешено | разрешено |
| `DELETE FROM` `run`; `INSERT INTO` `run` со столбцом `prune` (начиная с `v1.2.1028`) | `mutation_delete` | отклонено | требуется подтверждение | требуется подтверждение | разрешено |
| Пакет, содержащий `SET` или `UNSET` | `unknown` | отклонено | требуется подтверждение | требуется подтверждение | разрешено |

<br/>

Приведение в соответствие и уничтожение могут длиться дольше, чем `request_timeout` сервера.  Если на сервере включено [расширение задач](/command-line-usage/mcp#tasks) и клиент объявляет его, одиночная инструкция `INSERT` или `DELETE` для `stackql_preview.iac.run` или `INSERT` для `stackql_preview.iac.plan` выполняется как задача с собственным тайм-аутом (по умолчанию 30 минут); пакет, который также содержит `SET`, выполняется синхронно.  Приведение в соответствие или уничтожение, завершившееся по тайм-ауту, могло уже изменить ресурсы, поэтому перед повторной попыткой прочитайте книгу учета.  Если включено [расширение навыков](/command-line-usage/mcp#skills), сервер также предоставляет агенту навык `stackql-iac`, который описывает эти инструкции.

## Разрешения {#permissions}

Если включено [управление доступом](/command-line-usage/access-management), для приведения в соответствие требуется разрешение `execute` для `host/sql/insert` и `host/iac/run`, для уничтожения - для `host/sql/delete` и `host/iac/destroy`, а для восстановления - для `host/sql/update` и `host/iac/recover`, в дополнение к разрешениям на операции провайдера и на учетные данные, которые нужны ресурсам.  Для приведения в соответствие с `prune = 1` и для инструкции `INSERT` в `plan`, которая применяет набор изменений с удалением пропущенных ресурсов, также требуется разрешение `execute` для `host/iac/destroy`.

## Устранение неполадок {#troubleshooting}

- `'state' must name a directory inside the iac state root`: используйте относительное имя без `..`.
- `ledger accepts collection, state and optional resource_key predicates`: уберите `region` и другие столбцы области из запросов на чтение книги учета.
- Ошибки учетных данных при уничтожении: конфигурация `--auth` передается только провайдеру первого ресурса при приведении в соответствие или предварительном просмотре.  Уничтожение, а также провайдеры после первого определяют учетные данные из собственных настроек документа провайдера и переменных среды.
- Неудачный запуск, который сообщает, что для его ресурсов выполнена компенсация и незавершенных ресурсов нет, оставляет в книге учета маркеры удаления для этих ключей.  Перед повторным приведением в соответствие убедитесь у провайдера, что старые ресурсы удалены.
