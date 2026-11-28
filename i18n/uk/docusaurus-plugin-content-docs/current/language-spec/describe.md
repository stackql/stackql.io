---
title: DESCRIBE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - інвентаризація хмарних ресурсів
description: "DESCRIBE у StackQL: виведення полів ресурсу або параметрів і типу значення, що повертається, певного методу перед запитом до нього чи зміненням даних."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';
import Tabs from '@theme/Tabs';
import TabItem from '@theme/TabItem';

Описує ресурс або певний метод ресурсу.

Див. також:
[[ Ієрархія ресурсів StackQL ]](/getting-started/resource-hierarchy)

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

Під час опису ресурсу `DESC` можна використовувати як псевдонім `DESCRIBE`; `DESCRIBE METHOD` потребує повного ключового слова.

## Відповідь {#response}

<Tabs
  defaultValue="describe-resource"
  values={[
    { label: 'DESCRIBE', value: 'describe-resource', },
    { label: 'DESCRIBE METHOD', value: 'describe-method', },
  ]
}>
<TabItem value="describe-resource">

| Стовпець | Опис |
| --- | --- |
| `name` | Ім'я поля |
| `type` | Тип даних (`string`, `integer`, `boolean`, `number`, `object`, `array`) |
| `description` | Опис поля (якщо вказано `EXTENDED`) |

</TabItem>
<TabItem value="describe-method">

| Стовпець | Опис |
| --- | --- |
| `name` | Ім'я поля |
| `type` | Тип даних (`string`, `integer`, `boolean`, `number`, `object`, `array`) |
| `param_type` | `input_required`, `input_optional` або `output` |
| `shape` | Об'єкт JSON, що описує поле: `type`, а також, де це застосовно, `format`, `enum`, `wire_name` (власне ім'я поля в API), `child_count`, `properties`, `required` і `items`.  Вкладені об'єкти й масиви розгортаються на один рівень; вузол, схема якого продовжується далі, містить `truncated: true`.  З `EXTENDED` також `description` |
| `description` | Опис поля (якщо вказано `EXTENDED`) |

</TabItem>
</Tabs>

* * *

## Приклади {#examples}

### Базова інструкція `DESCRIBE` {#basic-describe-statement}
Виконайте базову інструкцію `DESCRIBE`, щоб вивести список полів ресурсу з автентифікованого сеансу.

```sql
-- Show the available fields in a Compute Engine resource
DESCRIBE google.compute.instances;
```

### Розширена інструкція `DESCRIBE` {#extended-describe-statement}
Виконайте розширену інструкцію `DESCRIBE`, щоб вивести список полів ресурсу та їхні описи з автентифікованого сеансу.

```sql
-- Show the available fields in a Compute Engine resource
DESCRIBE EXTENDED google.compute.instances;
```

### Псевдонім `DESC` {#desc-alias}
`DESC` - скорочений запис `DESCRIBE` для ресурсу, з `EXTENDED` або без нього.  Його вважають інструкцією лише для читання скрізь, де такою вважають `DESCRIBE`, зокрема в інструменті `run_select_query` сервера MCP у режимах `read_only` і `safe`.

```sql
-- Same result as DESCRIBE EXTENDED google.compute.instances
DESC EXTENDED google.compute.instances;
```

### Базова інструкція `DESCRIBE METHOD` {#basic-describe-method-statement}
Отримайте опис окремого методу ресурсу. Результат містить вхідні параметри й поля відповіді, а перший рівень вкладеної структури відображено в стовпці `shape`.  Починаючи з `v1.1.959`, `DESCRIBE METHOD` повертає цей типізований поверхневий опис і зчитує лише перевірені документи провайдера, без викликів API провайдера; `EXTENDED` додає описи.

```sql
-- Show the inputs and outputs for the buckets.get method
DESCRIBE METHOD google.storage.buckets.get;
```

### Розширена інструкція `DESCRIBE METHOD` {#extended-describe-method-statement}
Виконайте розширену інструкцію `DESCRIBE METHOD`, щоб разом із формою отримати опис кожного поля.

```sql
-- Show inputs, outputs, and descriptions for the buckets.insert method
DESCRIBE METHOD EXTENDED google.storage.buckets.insert;
```

### Визначення корисного навантаження для `INSERT` {#discovering-an-insert-payload}
`DESCRIBE METHOD` - канонічний спосіб дізнатися, які поля приймає `INSERT` (або будь-який метод, що змінює дані). Поля тіла запиту відображаються як вхідні параметри `data__` з оголошеними типами, а стовпець `shape` показує перший рівень кожного вкладеного поля.

```sql
-- See what google.compute.instances.insert accepts
DESCRIBE METHOD EXTENDED google.compute.instances.insert;
```

### Деталізація вкладеного поля {#drilling-into-a-nested-field}
Відношення `stackql_preview.metadata.method_fields` повертає той самий опис із керуванням розгортанням і не потребує прапорця `--preview`.  Воно приймає `SELECT *` і вимагає предикатів `provider`, `service`, `resource` і `method`.  Необов'язкові предикати: `path` (шлях через крапку до поля, яке потрібно розгорнути, з неявним обходом елементів масивів), `depth` (кількість рівнів для розгортання, за замовчуванням `1`, максимум `32`), `descriptions` (`'true'`, щоб включити описи), `param_type` (`input`, `output`, `input_required` або `input_optional`) і `include_global` (`'true'`, щоб включити необов'язкові параметри запиту, які документ провайдера оголошує глобально).  Опис обмежено 4096 вузлами схеми.  Інструмент MCP [`describe_method`](/mcp/describe_method) приймає ті самі параметри.

Наведений нижче запит розгортає конфігурації доступу мережевих інтерфейсів екземпляра на два рівні вглиб, з описами, і показує лише вхідні параметри запиту:

```sql
SELECT * FROM stackql_preview.metadata.method_fields
WHERE provider = 'google' AND service = 'compute'
  AND resource = 'instances' AND method = 'insert'
  AND path = 'data__networkInterfaces.accessConfigs'
  AND depth = 2 AND descriptions = 'true' AND param_type = 'input';
```
