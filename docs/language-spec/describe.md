---
title: DESCRIBE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - cloud inventory
description: "DESCRIBE in StackQL: list the fields of a resource, or the parameters and return type of a specific method, before you query or mutate it."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';
import Tabs from '@theme/Tabs';
import TabItem from '@theme/TabItem';

Describes a resource or a specific method on a resource.

See also:
[[ StackQL Resource Hierarchy ]](/getting-started/resource-hierarchy)

* * *

## Syntax {#syntax}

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

`DESC` is accepted as an alias for `DESCRIBE` when describing a resource; `DESCRIBE METHOD` requires the full keyword.

## Response {#response}

<Tabs
  defaultValue="describe-resource"
  values={[
    { label: 'DESCRIBE', value: 'describe-resource', },
    { label: 'DESCRIBE METHOD', value: 'describe-method', },
  ]
}>
<TabItem value="describe-resource">

| Column | Description |
| --- | --- |
| `name` | Field name |
| `type` | Datatype (`string`, `integer`, `boolean`, `number`, `object`, `array`) |
| `description` | Field description (if `EXTENDED` is supplied) |

</TabItem>
<TabItem value="describe-method">

| Column | Description |
| --- | --- |
| `name` | Field name |
| `type` | Datatype (`string`, `integer`, `boolean`, `number`, `object`, `array`) |
| `param_type` | `input_required`, `input_optional`, or `output` |
| `shape` | A JSON object describing the field: `type`, and where they apply `format`, `enum`, `wire_name` (the API's own name for the field), `child_count`, `properties`, `required` and `items`.  Nested objects and arrays are expanded one level; a node whose schema continues carries `truncated: true`.  With `EXTENDED`, `description` too |
| `description` | Field description (if `EXTENDED` is supplied) |

</TabItem>
</Tabs>

* * *

## Examples {#examples}

### Basic `DESCRIBE` Statement {#basic-describe-statement}
Run a basic `DESCRIBE` statement to list the fields in a resource from an authenticated session.

```sql
-- Show the available fields in a Compute Engine resource
DESCRIBE google.compute.instances;
```

### Extended `DESCRIBE` Statement {#extended-describe-statement}
Run an extended `DESCRIBE` statement to list the fields in a resource and their descriptions from an authenticated session.

```sql
-- Show the available fields in a Compute Engine resource
DESCRIBE EXTENDED google.compute.instances;
```

### `DESC` Alias {#desc-alias}
`DESC` is shorthand for `DESCRIBE` on a resource, with or without `EXTENDED`.  It is treated as a read-only statement everywhere `DESCRIBE` is, including the MCP server's `run_select_query` tool in `read_only` and `safe` modes.

```sql
-- Same result as DESCRIBE EXTENDED google.compute.instances
DESC EXTENDED google.compute.instances;
```

### Basic `DESCRIBE METHOD` Statement {#basic-describe-method-statement}
Introspect a single method on a resource. The result includes input parameters and response fields, with the first level of nested structure rendered in the `shape` column.  From `v1.1.959`, `DESCRIBE METHOD` returns this typed, shallow view and reads only the verified provider documents, with no provider API calls; `EXTENDED` adds descriptions.

```sql
-- Show the inputs and outputs for the buckets.get method
DESCRIBE METHOD google.storage.buckets.get;
```

### Extended `DESCRIBE METHOD` Statement {#extended-describe-method-statement}
Run an extended `DESCRIBE METHOD` statement to include per-field descriptions alongside the shape.

```sql
-- Show inputs, outputs, and descriptions for the buckets.insert method
DESCRIBE METHOD EXTENDED google.storage.buckets.insert;
```

### Discovering an `INSERT` Payload {#discovering-an-insert-payload}
`DESCRIBE METHOD` is the canonical way to discover what fields an `INSERT` (or any mutating method) accepts. Request body fields appear as `data__` inputs with their declared types, and the `shape` column shows the first level of each nested field.

```sql
-- See what google.compute.instances.insert accepts
DESCRIBE METHOD EXTENDED google.compute.instances.insert;
```

### Drilling into a Nested Field {#drilling-into-a-nested-field}
The `stackql_preview.metadata.method_fields` relation returns the same view with control over the expansion, and needs no `--preview` flag.  It takes `SELECT *` and requires `provider`, `service`, `resource` and `method` predicates.  Optional predicates are `path` (a dotted path to the field to expand, with array items traversed implicitly), `depth` (levels to expand, default `1`, maximum `32`), `descriptions` (`'true'` to include descriptions), `param_type` (`input`, `output`, `input_required` or `input_optional`) and `include_global` (`'true'` to include optional query parameters the provider document declares globally).  A view is limited to 4096 schema nodes.  The MCP [`describe_method`](/mcp/describe_method) tool takes the same options.

The following query expands the access configurations of an instance's network interfaces two levels deep, with descriptions, showing request inputs only:

```sql
SELECT * FROM stackql_preview.metadata.method_fields
WHERE provider = 'google' AND service = 'compute'
  AND resource = 'instances' AND method = 'insert'
  AND path = 'data__networkInterfaces.accessConfigs'
  AND depth = 2 AND descriptions = 'true' AND param_type = 'input';
```
