---
title: DESCRIBE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - инвентаризация облачных ресурсов
description: "DESCRIBE в StackQL: вывод полей ресурса или параметров и типа возвращаемого значения конкретного метода перед запросом к нему или изменением данных."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';
import Tabs from '@theme/Tabs';
import TabItem from '@theme/TabItem';

Описывает ресурс или конкретный метод ресурса.

См. также:
[[ Иерархия ресурсов StackQL ]](/getting-started/resource-hierarchy)

* * *

## Синтаксис {#syntax}

*describeStatement::=*

<RailroadDiagram
type="describe"
/>

&nbsp;
&nbsp;

```sql
DESCRIBE [ METHOD ] [ EXTENDED ] <multipartIdentifier> ;
DESC [ EXTENDED ] <multipartIdentifier> ;
```

`DESC` принимается как псевдоним `DESCRIBE` при описании ресурса; для `DESCRIBE METHOD` требуется полное ключевое слово.

## Ответ {#response}

<Tabs
  defaultValue="describe-resource"
  values={[
    { label: 'DESCRIBE', value: 'describe-resource', },
    { label: 'DESCRIBE METHOD', value: 'describe-method', },
  ]
}>
<TabItem value="describe-resource">

| Столбец | Описание |
| --- | --- |
| `name` | Имя поля |
| `type` | Тип данных (`string`, `integer`, `boolean`, `number`, `object`, `array`) |
| `description` | Описание поля (если указано `EXTENDED`) |

</TabItem>
<TabItem value="describe-method">

| Столбец | Описание |
| --- | --- |
| `name` | Имя поля |
| `type` | Тип данных (`string`, `integer`, `boolean`, `number`, `object`, `array`) |
| `param_type` | `input_required`, `input_optional` или `output` |
| `shape` | JSON-объект, описывающий поле: `type`, а там, где применимо, - `format`, `enum`, `wire_name` (собственное имя поля в API), `child_count`, `properties`, `required` и `items`.  Вложенные объекты и массивы раскрываются на один уровень; узел, схема которого продолжается глубже, содержит `truncated: true`.  С `EXTENDED` также включается `description` |
| `description` | Описание поля (если указано `EXTENDED`) |

</TabItem>
</Tabs>

* * *

## Примеры {#examples}

### Простая инструкция `DESCRIBE` {#basic-describe-statement}
Выполните простую инструкцию `DESCRIBE`, чтобы вывести список полей ресурса в аутентифицированном сеансе.

```sql
-- Show the available fields in a Compute Engine resource
DESCRIBE google.compute.instances;
```

### Расширенная инструкция `DESCRIBE` {#extended-describe-statement}
Выполните расширенную инструкцию `DESCRIBE`, чтобы вывести список полей ресурса и их описания в аутентифицированном сеансе.

```sql
-- Show the available fields in a Compute Engine resource
DESCRIBE EXTENDED google.compute.instances;
```

### Псевдоним `DESC` {#desc-alias}
`DESC` - сокращенная форма `DESCRIBE` для ресурса, с `EXTENDED` или без него.  Эта форма считается инструкцией только для чтения везде, где ею считается `DESCRIBE`, в том числе в инструменте `run_select_query` MCP-сервера в режимах `read_only` и `safe`.

```sql
-- Same result as DESCRIBE EXTENDED google.compute.instances
DESC EXTENDED google.compute.instances;
```

### Простая инструкция `DESCRIBE METHOD` {#basic-describe-method-statement}
Получите сведения об отдельном методе ресурса. Результат содержит входные параметры и поля ответа, а первый уровень вложенной структуры отображается в столбце `shape`.  Начиная с `v1.1.959` инструкция `DESCRIBE METHOD` возвращает эти типизированные сведения с раскрытием только первого уровня и читает только проверенные документы провайдеров, не вызывая API провайдеров; `EXTENDED` добавляет описания.

```sql
-- Show the inputs and outputs for the buckets.get method
DESCRIBE METHOD google.storage.buckets.get;
```

### Расширенная инструкция `DESCRIBE METHOD` {#extended-describe-method-statement}
Выполните расширенную инструкцию `DESCRIBE METHOD`, чтобы наряду с формой получить описание каждого поля.

```sql
-- Show inputs, outputs, and descriptions for the buckets.insert method
DESCRIBE METHOD EXTENDED google.storage.buckets.insert;
```

### Определение полезной нагрузки для инструкции `INSERT` {#discovering-an-insert-payload}
`DESCRIBE METHOD` - канонический способ узнать, какие поля принимает инструкция `INSERT` (или любой метод, изменяющий данные). Поля тела запроса отображаются как входные параметры `data__` с объявленными типами, а столбец `shape` показывает первый уровень каждого вложенного поля.

```sql
-- See what google.compute.instances.insert accepts
DESCRIBE METHOD EXTENDED google.compute.instances.insert;
```

### Раскрытие вложенного поля {#drilling-into-a-nested-field}
Отношение `stackql_preview.metadata.method_fields` возвращает те же сведения с возможностью управлять раскрытием и не требует флага `--preview`.  Оно поддерживает `SELECT *` и требует предикатов `provider`, `service`, `resource` и `method`.  Необязательные предикаты: `path` (путь через точку к раскрываемому полю; элементы массивов обходятся неявно), `depth` (число раскрываемых уровней, по умолчанию `1`, максимум `32`), `descriptions` (`'true'`, чтобы включить описания), `param_type` (`input`, `output`, `input_required` или `input_optional`) и `include_global` (`'true'`, чтобы включить необязательные параметры строки запроса, которые документ провайдера объявляет глобально).  Результат ограничен 4096 узлами схемы.  MCP-инструмент [`describe_method`](/mcp/describe_method) принимает те же параметры.

Следующий запрос раскрывает конфигурации доступа сетевых интерфейсов экземпляра на два уровня вглубь с описаниями и показывает только входные параметры запроса:

```sql
SELECT * FROM stackql_preview.metadata.method_fields
WHERE provider = 'google' AND service = 'compute'
  AND resource = 'instances' AND method = 'insert'
  AND path = 'data__networkInterfaces.accessConfigs'
  AND depth = 2 AND descriptions = 'true' AND param_type = 'input';
```
