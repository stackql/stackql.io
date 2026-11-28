---
title: DESCRIBE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventario de nube
description: "DESCRIBE en StackQL: enumerar los campos de un recurso, o los parámetros y el tipo de valor devuelto de un método concreto, antes de consultarlo o modificarlo."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';
import Tabs from '@theme/Tabs';
import TabItem from '@theme/TabItem';

Describe un recurso o un método concreto de un recurso.

Consulte también:
[[ Jerarquía de recursos de StackQL ]](/getting-started/resource-hierarchy)

* * *

## Sintaxis {#syntax}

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

`DESC` se acepta como alias de `DESCRIBE` al describir un recurso; `DESCRIBE METHOD` requiere la palabra clave completa.

## Respuesta {#response}

<Tabs
  defaultValue="describe-resource"
  values={[
    { label: 'DESCRIBE', value: 'describe-resource', },
    { label: 'DESCRIBE METHOD', value: 'describe-method', },
  ]
}>
<TabItem value="describe-resource">

| Columna | Descripción |
| --- | --- |
| `name` | Nombre del campo |
| `type` | Tipo de datos (`string`, `integer`, `boolean`, `number`, `object`, `array`) |
| `description` | Descripción del campo (si se especifica `EXTENDED`) |

</TabItem>
<TabItem value="describe-method">

| Columna | Descripción |
| --- | --- |
| `name` | Nombre del campo |
| `type` | Tipo de datos (`string`, `integer`, `boolean`, `number`, `object`, `array`) |
| `param_type` | `input_required`, `input_optional` u `output` |
| `shape` | Un objeto JSON que describe el campo: `type` y, donde corresponda, `format`, `enum`, `wire_name` (el nombre propio de la API para el campo), `child_count`, `properties`, `required` e `items`.  Los objetos y arrays anidados se expanden un nivel; un nodo cuyo esquema continúa lleva `truncated: true`.  Con `EXTENDED`, también `description` |
| `description` | Descripción del campo (si se especifica `EXTENDED`) |

</TabItem>
</Tabs>

* * *

## Ejemplos {#examples}

### Instrucción `DESCRIBE` básica {#basic-describe-statement}
Ejecute una instrucción `DESCRIBE` básica para enumerar los campos de un recurso desde una sesión autenticada.

```sql
-- Show the available fields in a Compute Engine resource
DESCRIBE google.compute.instances;
```

### Instrucción `DESCRIBE` extendida {#extended-describe-statement}
Ejecute una instrucción `DESCRIBE` extendida para enumerar los campos de un recurso y sus descripciones desde una sesión autenticada.

```sql
-- Show the available fields in a Compute Engine resource
DESCRIBE EXTENDED google.compute.instances;
```

### Alias `DESC` {#desc-alias}
`DESC` es la forma abreviada de `DESCRIBE` sobre un recurso, con o sin `EXTENDED`. Se trata como una instrucción de solo lectura en todos los lugares donde `DESCRIBE` lo es, incluida la herramienta `run_select_query` del servidor MCP en los modos `read_only` y `safe`.

```sql
-- Same result as DESCRIBE EXTENDED google.compute.instances
DESC EXTENDED google.compute.instances;
```

### Instrucción `DESCRIBE METHOD` básica {#basic-describe-method-statement}
Inspeccione un único método de un recurso. El resultado incluye los parámetros de entrada y los campos de la respuesta, con el primer nivel de la estructura anidada representado en la columna `shape`.  A partir de `v1.1.959`, `DESCRIBE METHOD` devuelve esta vista tipada y superficial y solo lee los documentos de provider verificados, sin llamadas a la API del provider; `EXTENDED` agrega las descripciones.

```sql
-- Show the inputs and outputs for the buckets.get method
DESCRIBE METHOD google.storage.buckets.get;
```

### Instrucción `DESCRIBE METHOD` extendida {#extended-describe-method-statement}
Ejecute una instrucción `DESCRIBE METHOD` extendida para incluir las descripciones de cada campo junto con la forma.

```sql
-- Show inputs, outputs, and descriptions for the buckets.insert method
DESCRIBE METHOD EXTENDED google.storage.buckets.insert;
```

### Descubrir la carga útil de un `INSERT` {#discovering-an-insert-payload}
`DESCRIBE METHOD` es la forma canónica de descubrir qué campos acepta un `INSERT` (o cualquier método de mutación). Los campos del cuerpo de la solicitud aparecen como entradas `data__` con sus tipos declarados, y la columna `shape` muestra el primer nivel de cada campo anidado.

```sql
-- See what google.compute.instances.insert accepts
DESCRIBE METHOD EXTENDED google.compute.instances.insert;
```

### Profundizar en un campo anidado {#drilling-into-a-nested-field}
La relación `stackql_preview.metadata.method_fields` devuelve la misma vista con control sobre la expansión y no necesita la opción `--preview`.  Admite `SELECT *` y requiere los predicados `provider`, `service`, `resource` y `method`.  Los predicados opcionales son `path` (una ruta con puntos al campo que se va a expandir, en la que los elementos de los arrays se recorren de forma implícita), `depth` (niveles que se expanden; valor predeterminado: `1`, máximo: `32`), `descriptions` (`'true'` para incluir las descripciones), `param_type` (`input`, `output`, `input_required` o `input_optional`) e `include_global` (`'true'` para incluir los parámetros de consulta opcionales que el documento del provider declara de forma global).  Una vista está limitada a 4096 nodos de esquema.  La herramienta MCP [`describe_method`](/mcp/describe_method) admite las mismas opciones.

La siguiente consulta expande las configuraciones de acceso de las interfaces de red de una instancia con dos niveles de profundidad, con descripciones, y muestra solo las entradas de la solicitud:

```sql
SELECT * FROM stackql_preview.metadata.method_fields
WHERE provider = 'google' AND service = 'compute'
  AND resource = 'instances' AND method = 'insert'
  AND path = 'data__networkInterfaces.accessConfigs'
  AND depth = 2 AND descriptions = 'true' AND param_type = 'input';
```
