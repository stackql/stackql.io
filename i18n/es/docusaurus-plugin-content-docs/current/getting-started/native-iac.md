---
title: IaC nativa (versión preliminar)
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infraestructura como código
  - iac
  - estado deseado
  - converger
  - versión preliminar
description: "Hacer converger, previsualizar, aplicar, destruir y recuperar despliegues en la nube desde una especificación de recursos de estado deseado con SQL sobre las relaciones stackql_preview.iac, en versión preliminar."
image: "/img/stackql-featured-image.png"
---

Consulte también:  
[[ Transacciones ]](/language-spec/transactions) [[ Sesiones de provider y secretos ]](/getting-started/provider-sessions) [[` mcp `]](/command-line-usage/mcp) [[ Opciones globales ]](/command-line-usage/global-flags)

StackQL expone un motor de estado deseado como relaciones SQL en `stackql_preview.iac`.  Una colección de recursos con nombre, declarada en una especificación de recursos JSON o generada a partir de un blueprint incorporado, se hace converger con `INSERT`, se previsualiza con `SELECT`, se destruye con `DELETE` y se recupera con `UPDATE`.  StackQL registra en un libro mayor local qué recursos gestiona, con sus identidades y dependencias, y las ejecuciones posteriores sobre la misma colección usan ese libro mayor para actualizar o eliminar los mismos recursos.  El libro mayor contiene la propiedad y el progreso, no una copia de los atributos de los recursos: el estado deseado se compara con el estado en vivo del provider en cada ejecución.

:::caution[Versión preliminar]

La IaC nativa es una funcionalidad en versión preliminar: su comportamiento, su sintaxis y su salida pueden cambiar entre versiones sin previo aviso, así que no dependa de ella en producción.  Los verbos SQL descritos aquí están disponibles a partir de StackQL `v1.1.975`.  Las versiones de `v1.0` a `v1.1.959` usaban en su lugar `SELECT` sobre `stackql_preview.iac.run` y `stackql_preview.iac.destroy`; ninguna de las dos formas se acepta ya.

:::

La IaC nativa es independiente de [stackql-deploy](https://stackql-deploy.io/), el framework de despliegue de StackQL, que ejecuta consultas ordinarias de StackQL desde un manifiesto y no mantiene ningún estado propio.

## Habilitar la IaC nativa {#enabling-native-iac}

Las relaciones solo existen cuando StackQL se inicia con la activación explícita de la versión preliminar.  Sin ella, una instrucción falla con `could not locate table`:

```bash
stackql shell --preview '{"unstable":true}'
```

La misma opción funciona con `exec`, `srv` y `mcp`.  La clave `iacStateRoot` de `--preview` traslada el libro mayor desde su ubicación predeterminada, bajo la raíz de la aplicación (consulte [Libro mayor y ubicación del estado](#ledger-and-state-location)):

```bash
stackql shell --preview '{"unstable":true,"iacStateRoot":"/srv/stackql/iac"}'
```

La convergencia, la previsualización y la destrucción también necesitan credenciales para los providers de la especificación, que se resuelven como en cualquier otra consulta.

## Relaciones y verbos {#relations-and-verbs}

<div className="table-stack-mobile">

| Instrucción | Efecto |
|--|--|
| `INSERT INTO stackql_preview.iac.run` | Hace converger una colección hacia el estado deseado: crea, actualiza o deja sin cambios cada recurso. |
| `DELETE FROM stackql_preview.iac.run` | Destruye los recursos de la colección, usando las identidades y dependencias del libro mayor.  Los dependientes se eliminan primero. |
| `SELECT ... FROM stackql_preview.iac.plan` | Previsualiza una convergencia: una fila por recurso con su acción planificada y un conjunto de cambios.  Lee el libro mayor y el estado del provider; no envía mutaciones y no escribe nada. |
| `INSERT INTO stackql_preview.iac.plan` | Aplica un conjunto de cambios devuelto por una previsualización. |
| `UPDATE stackql_preview.iac.recover` | Registra un resultado verificado por el operador para una entrada pendiente del libro mayor.  Solo el libro mayor local; sin llamadas al provider. |
| `SELECT ... FROM stackql_preview.iac.ledger` | Lee las identidades y fases de los recursos.  Sin bloqueos, diarios ni llamadas al provider. |
| `INSERT INTO stackql_preview.iac.run (blueprint, ...)` | Hace converger un blueprint incorporado como `aws_vpc_subnet`. |

</div>

<br/>

Cualquier otro verbo se rechaza con un mensaje que indica la instrucción que se debe usar, por ejemplo `SELECT` desde `run`:

```sql
/*
SELECT * FROM stackql_preview.iac.run WHERE collection = 'demo';
-- FAILS with use INSERT INTO stackql_preview.iac.run to converge or DELETE FROM stackql_preview.iac.run to destroy
*/
```

### Descubrimiento {#discovery}

`SHOW` y `DESCRIBE` enumeran las relaciones y lo que aceptan, no necesitan ninguna colección y no hacen llamadas al provider:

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

`SHOW METHODS` proporciona los verbos y las entradas obligatorias de una relación:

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

`SHOW METHODS IN stackql_preview.iac.plan` enumera `preview` (`SELECT`, que requiere `collection` y `resources`) y `apply` (`INSERT`, que requiere `collection` y `change_set`).  `DESCRIBE stackql_preview.iac.plan` enumera las cinco columnas de la previsualización, y `DESCRIBE EXTENDED stackql_preview.iac.aws_vpc_subnet` enumera las entradas de un blueprint.  `DESCRIBE` sobre `run`, `ledger` o `recover` responde que la relación toma una especificación en lugar de columnas.

## Reglas de las instrucciones {#statement-rules}

- Use siempre el nombre completo `stackql_preview.iac.<relation>`.
- Un `INSERT` necesita una lista de columnas y exactamente una fila `VALUES`.
- Cada valor es un literal de cadena o numérico; las expresiones como `concat(...)` se rechazan.  El JSON va en un literal de cadena SQL.  Las [variables de sesión](/getting-started/session-variables) (`$name`) se resuelven primero en literales y se aceptan.
- `WHERE` acepta solo predicados `column = literal` unidos por `AND`; `LIKE`, `>`, `OR` y `ORDER BY` se rechazan.
- Con `RETURNING *`, una instrucción devuelve sus filas de resultado.  Sin ella, una convergencia o una destrucción se ejecuta igualmente hasta el final, no devuelve filas y falla si algún recurso ha fallado o ha quedado sin completar.
- Un recurso fallido, con error o sin completar hace que la instrucción falle, y `stackql exec` termina con el estado `1`; las filas de diagnóstico se siguen devolviendo con `RETURNING *`.

## Parámetros {#parameters}

| Parámetro | Usado por | Regla |
|--|--|--|
| `collection` | todas las instrucciones | Obligatorio.  El prefijo de clave del libro mayor, el ámbito de la concesión y la forma en que las ejecuciones posteriores se dirigen a los mismos recursos. |
| `resources` | `run` `INSERT`, `plan` `SELECT` | Una [especificación de recursos](#resource-specification) JSON en línea.  El único origen que acepta una previsualización. |
| `resources_file` | `run` `INSERT` | Ruta a un archivo de especificación JSON, que lee el proceso de StackQL. |
| `blueprint` | `run` `INSERT` | El identificador de un [blueprint](#blueprints), por ejemplo `aws_vpc_subnet`; sus entradas son columnas adicionales. |
| `inputs` | `run` `INSERT`, `plan` | Un objeto JSON de entradas de vinculación.  Los números JSON conservan su precisión; las cadenas son valores literales, no SQL ni plantillas. |
| `inputs_file` | `run` `INSERT`, `plan` | Ruta a un archivo que contiene el mismo objeto.  Proporcione `inputs` o `inputs_file`, no ambos. |
| `state` | todas las instrucciones | Nombre de directorio opcional, relativo a la raíz de estado de IaC y dentro de ella.  Valor predeterminado: la propia raíz. |
| `region` y cualquier otra columna | `run`, `plan` | StackQL no las consume: se pasan como el ámbito de ejecución de esa ejecución (parámetros del provider).  `ledger` y `recover` las rechazan. |
| `run_id` | `run` | Opcional.  Cuando se omite, StackQL marca cada ejecución con un ID único `<UTC timestamp>-<random>`; un ID explícito debe ser único dentro del directorio de estado. |
| `prune` | `run` `INSERT`, `plan` `SELECT` | Opcional, `0` (valor predeterminado) o `1`.  Con `1`, se eliminan los recursos registrados en el libro mayor de la colección que faltan en la especificación.  Consulte [Podar los recursos omitidos](#pruning-omitted-resources).  A partir de `v1.2.1025`. |
| `change_set` | `plan` `INSERT` | Obligatorio.  La cadena `change_set` de una fila de la previsualización. |
| `keys` | `run` `DELETE` | Opcional.  Un array JSON no vacío de claves de recurso para una destrucción parcial, por ejemplo `'["aws/ec2/subnet"]'`. |
| `resource_key` | `ledger`, `recover` | Filtro opcional en `ledger`; obligatorio en `recover`. |
| `version`, `outcome`, `identity` | `recover` | Consulte [Recuperación](#recovery). |

<br/>

`INSERT INTO stackql_preview.iac.run` necesita exactamente uno de `blueprint`, `resources` o `resources_file`.  `SELECT FROM stackql_preview.iac.plan` requiere `collection` y `resources`.  `ledger` solo acepta `collection`, `state` y `resource_key`.  `recover` acepta `collection`, `state`, `resource_key` y `version` en `WHERE`, y solo `outcome` y `identity` en `SET`.

## Especificación de recursos {#resource-specification}

Una especificación es una lista JSON de recursos, o un objeto cuyo miembro `resources` es esa lista.  Las claves de recurso deben ser únicas.  Cada recurso indica su provider, la dirección `service.resource` a través de la cual se crea, el campo de la respuesta que contiene su identidad y el parámetro de la solicitud que se dirige a él por esa identidad, junto con sus propiedades deseadas y sus dependencias de otros recursos.  La siguiente especificación, tomada de los [ejemplos de omnisdk](https://github.com/stackql-labs/omnisdk/tree/main/cicd/examples/aws-vpc-subnet), declara una VPC de AWS y una subred que depende de ella:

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

| Campo | Significado |
|--|--|
| `key` | Clave de recurso única dentro de la colección. |
| `provider`, `address` | El provider y el `service.resource` a través del cual se crea el recurso. |
| `identity` | El campo de la respuesta que contiene el ID del recurso. |
| `addressed_by` | El parámetro de la solicitud que recibe ese ID para lecturas, actualizaciones y eliminaciones. |
| `write_once` | Entradas de la solicitud que solo se envían cuando se crea el recurso. |
| `desired` | Propiedades que se mantienen en cada convergencia.  Un valor puede ser una vinculación tipada como `{"from": "self", "attribute": "key"}`, una entrada, un valor del entorno o un atributo de otro recurso. |
| `inbound` | Dependencias: `[{"from": "<key>", "as": "<parameter>"}]` pasa la identidad del recurso `<key>` como `<parameter>` y ordena los recursos para la creación y la destrucción. |

<br/>

Los campos retirados `params` y `correlationParam` se rechazan.  El formato completo lo define [omnisdk](https://github.com/stackql-labs/omnisdk).

## Convergencia {#converge}

Un `INSERT` en `stackql_preview.iac.run` con un archivo de especificación, el nombre de la colección y el ámbito de ejecución hace converger la colección:

```sql
INSERT INTO stackql_preview.iac.run (resources_file, collection, state, region)
VALUES ('/path/to/resources.json', 'my-collection', 'demo', 'ap-southeast-2')
RETURNING *;
```

Las filas del resultado tienen `key` (`<collection>/<resource_key>`), `status` y `identity`.  Ejecutar de nuevo la misma instrucción comprueba la idempotencia: las identidades no deben cambiar y no se duplica nada.  También se informa `status = 'applied'` para un recurso que no necesitaba ningún cambio.  Siga haciendo converger con el documento de estado deseado más reciente: volver a aplicar un documento anterior es un cambio y puede solicitar la eliminación de campos que el documento anterior no declara.

### Blueprints {#blueprints}

Un blueprint genera una especificación a partir de unas pocas entradas.  `aws_vpc_subnet` es una VPC y una subred dentro de ella; `region`, `vpc_cidr` y `subnet_cidr` son obligatorias, y `vpc_tags` y `subnet_tags` son objetos JSON.  Sus bloques CIDR son inmutables, por lo que un cambio en ellos se rechaza en lugar de reemplazar los recursos, y las tags se aplican al crear y no se hacen converger:

```sql
INSERT INTO stackql_preview.iac.run (blueprint, collection, region, vpc_cidr, subnet_cidr)
VALUES ('aws_vpc_subnet', 'my-vpc', 'ap-southeast-2', '10.42.0.0/16', '10.42.1.0/24')
RETURNING *;
```

Una entrada que falta provoca un error antes de enviar nada, por ejemplo `omnisdk: vpc_cidr is required`.

## Previsualización y aplicación {#preview-and-apply}

Un `SELECT` sobre `stackql_preview.iac.plan` con una especificación en línea previsualiza la convergencia sin cambiar nada:

```sql
SELECT resource_key, action, reason, depends_on, change_set
FROM stackql_preview.iac.plan
WHERE collection = 'my-collection' AND resources = '<inline JSON specification>';
```

`action` es `create`, `update`, `replace`, `no-op` o `unknown` (que se informa, por ejemplo, para un recurso que depende de otro que aún no se ha creado).  `depends_on` es un array JSON.  Todas las filas llevan el mismo `change_set`, que un `INSERT` en la misma relación aplica:

```sql
INSERT INTO stackql_preview.iac.plan (collection, change_set)
VALUES ('my-collection', '<change_set>')
RETURNING status;
```

- Use los mismos `collection`, `state`, columnas de ámbito y entradas que en la previsualización.
- La aplicación vuelve a comprobar el plan bajo la concesión de la colección y se rechaza por obsoleta si el estado ha cambiado desde la previsualización; vuelva a previsualizar.
- El conjunto de cambios es JSON dentro de un literal de cadena SQL, por lo que cada `'` y cada `\` que contiene deben duplicarse.

## Destrucción {#destroy}

Un `DELETE` de `stackql_preview.iac.run` con la misma colección, el mismo estado y el mismo ámbito que la convergencia destruye la colección, empezando por los dependientes:

```sql
DELETE FROM stackql_preview.iac.run
WHERE collection = 'my-collection' AND state = 'demo' AND region = 'ap-southeast-2'
RETURNING *;
```

Las filas del resultado tienen `key`, `status` y, cuando un recurso no se ha destruido, `reason`.  Una fila con `status = 'outstanding'` significa que el recurso permanece, y la instrucción falla con `IaC operation did not complete successfully for key <key> (status outstanding); inspect the journal`.

Añadir `keys` destruye solo los recursos indicados.  Una selección vacía es un error, y no se elimina un recurso del que dependen recursos que se conservan:

```sql
DELETE FROM stackql_preview.iac.run
WHERE collection = 'my-collection' AND state = 'demo' AND region = 'ap-southeast-2'
  AND keys = '["aws/ec2/subnet"]'
RETURNING *;
```

Después de una destrucción parcial, quite de la especificación las declaraciones eliminadas antes de volver a hacer converger: sin [poda](#pruning-omitted-resources), omitir un recurso no lo elimina, y volver a aplicar su declaración lo vuelve a crear.

## Podar los recursos omitidos {#pruning-omitted-resources}

A partir de `v1.2.1025`, una convergencia también puede eliminar lo que la especificación ya no declara.  Pase el estado deseado completo con `prune = 1`.  El libro mayor aporta la identidad de cada recurso omitido; StackQL hace converger primero los recursos que se conservan y después elimina los omitidos, empezando por los dependientes:

```sql
INSERT INTO stackql_preview.iac.run (resources_file, collection, state, region, prune)
VALUES ('/path/to/smaller-collection.json', 'my-collection', 'demo', 'ap-southeast-2', 1)
RETURNING *;
```

Para revisar antes las eliminaciones, añada `prune = 1` a la previsualización.  Cada recurso omitido se devuelve con `action = 'delete'` y `reason = 'Omitted from desired state'`, y el conjunto de cambios devuelto incluye la poda, de modo que aplicarlo con `INSERT INTO stackql_preview.iac.plan` elimina exactamente lo que se ha previsualizado:

```sql
SELECT resource_key, action, reason, change_set
FROM stackql_preview.iac.plan
WHERE collection = 'my-collection' AND resources = '<inline JSON specification>' AND prune = 1;
```

La poda se rechaza, antes de cambiar nada, en estos casos:

- La especificación está vacía: `omnisdk: pruning requires a nonempty desired state; use Destroy to remove the whole collection`.  Use [`DELETE FROM stackql_preview.iac.run`](#destroy) para eliminar una colección completa.
- Un recurso omitido no tiene una identidad confirmada en el libro mayor, por ejemplo después de una ejecución interrumpida: `omnisdk: cannot prune <key> without a confirmed identity`.  Resuélvalo primero con la [recuperación](#recovery).
- Un recurso que se conserva depende de uno omitido: `omnisdk: cannot prune <key>: retained resource <key> depends on it`.

`prune` solo acepta `0` o `1`; cualquier otro valor falla con `IaC prune must be 0 or 1`.  Omita `prune` para conservar los recursos que faltan en la especificación.

## Libro mayor y ubicación del estado {#ledger-and-state-location}

La raíz de estado es `<approot>/iac`, donde la raíz de la aplicación es de forma predeterminada `.stackql` en el directorio de trabajo del proceso de StackQL (o el valor de [`--approot`](/command-line-usage/global-flags)); `iacStateRoot` en `--preview` la anula.  El libro mayor se guarda en `<root>/ledger/<collection>/` y los diarios de ejecución en `<root>/journal/`; con `state = 'demo'` pasan a `<root>/demo/ledger/<collection>/` y `<root>/demo/journal/`.  Un valor de `state` debe ser un nombre relativo dentro de la raíz.  Con la [gestión de accesos](/command-line-usage/access-management) habilitada, la raíz se particiona además por el atributo `tenant` del llamador o por el ID del principal.  Las rutas de archivo (`resources_file`, `inputs_file`, superposiciones `@file`) hacen referencia al sistema de archivos del proceso de StackQL, que para un servidor MCP o un servidor del protocolo de red de PostgreSQL es el host del servidor.

La siguiente consulta lee la identidad y la fase de cada recurso de una colección:

```sql
SELECT resource_key, identity, phase, version
FROM stackql_preview.iac.ledger
WHERE collection = 'my-collection' AND state = 'demo';
```

Las columnas del libro mayor son `address`, `addressed_by`, `collection`, `depends_on`, `identity`, `key`, `phase` (`live` o `pending`), `provider`, `resource_key` y `version`.  La `identity` de una fila `pending` es la identidad confirmada anterior, no una prueba de que la operación pendiente haya ocurrido.

Mantenga iguales `collection`, `state`, las columnas de ámbito, la raíz de estado y cualquier [superposición de documentos](#provider-overlays) en todas las ejecuciones de un despliegue: una ubicación distinta del libro mayor puede crear recursos duplicados.  Nunca elimine, mueva ni edite el libro mayor o los diarios para sortear un error, y nunca cambie a un nombre de colección nuevo para evitarlo; inspeccione primero las filas devueltas y el diario.

## Recuperación {#recovery}

Una operación interrumpida o fallida puede dejar una entrada del libro mayor como `pending`, por ejemplo una creación cuyo resultado se desconoce o una eliminación que el provider no completó.  Mientras una entrada está pendiente, una destrucción falla con `<key> has unresolved intent; recover its outcome before destroying this collection`, y una previsualización que incluye la clave falla con `<key> has unresolved intent; recover it before planning`.  Nada se vuelve a ejecutar automáticamente.

1. Lea la entrada y anote su `version`:

   ```sql
   SELECT resource_key, identity, phase, version
   FROM stackql_preview.iac.ledger
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet';
   ```

2. Establezca el resultado real en el provider y compruebe que la operación ya no está en curso.  Verifique la finalización y la disponibilidad, no solo la existencia; las tags no son una prueba.

3. Registre el resultado con la versión del paso 1 (y `state` si el despliegue lo usa).  `absent` elimina una primera creación no resuelta:

   ```sql
   UPDATE stackql_preview.iac.recover SET outcome = 'absent'
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet' AND version = '1'
   RETURNING *;
   ```

   `applied` registra una operación completada con su identidad verificada:

   ```sql
   UPDATE stackql_preview.iac.recover SET outcome = 'applied', identity = 'subnet-0123456789abcdef0'
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet' AND version = '3'
   RETURNING *;
   ```

4. Vuelva a ejecutar la convergencia original con la misma colección, el mismo estado, las mismas entradas y la misma especificación.

`absent` se rechaza a menos que la entrada sea una primera creación sin identidad previa y sin dependientes.  `applied` necesita `identity` y no puede reemplazar una identidad previa.  Las filas del resultado tienen `key`, `identity` y `status` (`recovered_absent` o `recovered_applied`).  Una versión obsoleta se rechaza (`ledger: version conflict: recovery observed 2, current 1`), al igual que una entrada que no está pendiente (`<collection>/<key> is not pending`).  Cada recuperación escribe una aserción duradera en el diario.

## Superposiciones del provider {#provider-overlays}

Un despliegue que necesita cambios en los documentos del provider, como una ruta de actualización que le falta al provider publicado, puede aplicar una superposición a la vista que tiene la sesión de los documentos del provider con [`SET "$.document_merge"`](/getting-started/provider-sessions#document-merge) antes de hacer converger:

```sql
SET "$.document_merge" = '@/absolute/path/merge.json';

INSERT INTO stackql_preview.iac.run (collection, region, resources_file, inputs_file)
VALUES ('my-collection', 'ap-southeast-2', '/path/to/resources.json', '/path/to/inputs.json')
RETURNING *;

UNSET "$.document_merge";
```

La superposición tiene como ámbito la sesión, por lo que un shell que se vuelve a abrir necesita de nuevo el `SET` antes de continuar con el despliegue.

## A través del servidor MCP {#through-the-mcp-server}

Inicie el [servidor MCP](/command-line-usage/mcp) con la activación explícita de la versión preliminar, por ejemplo `stackql mcp --mcp.server.type=stdio --preview '{"unstable":true}'`.  [`run_select_query`](/mcp/run_select_query) ejecuta `SELECT` sobre `plan` y `ledger`, `SHOW` y `DESCRIBE`; [`run_mutation_query`](/mcp/run_mutation_query) ejecuta las instrucciones `INSERT`, `DELETE` y `UPDATE`.  Cada llamada a una herramienta es una sesión nueva, así que ponga un `SET "$.document_merge" = ...;` y la instrucción que lo necesita en el mismo lote `sql`.  El modo del servidor decide cada llamada:

| Instrucción | Clase | `read_only` | `safe` (valor predeterminado) | `delete_safe` | `full_access` |
|--|--|--|--|--|--|
| `SELECT` sobre `plan` o `ledger`, `SHOW`, `DESCRIBE` | `select` | permitir | permitir | permitir | permitir |
| `INSERT INTO` `run` o `plan`, `UPDATE` `recover` | `mutation_create` | rechazar | requiere aprobación | permitir | permitir |
| `DELETE FROM` `run`; `INSERT INTO` `run` con una columna `prune` (a partir de `v1.2.1025`) | `mutation_delete` | rechazar | requiere aprobación | requiere aprobación | permitir |
| Un lote que contiene `SET` o `UNSET` | `unknown` | rechazar | requiere aprobación | requiere aprobación | permitir |

<br/>

La convergencia y la destrucción pueden tardar más que el `request_timeout` del servidor.  Con la [extensión de tareas](/command-line-usage/mcp#tasks) habilitada en el servidor y declarada por el cliente, un único `INSERT` o `DELETE` sobre `stackql_preview.iac.run` o un `INSERT` sobre `stackql_preview.iac.plan` se ejecuta como una tarea con su propio tiempo de espera (30 minutos de forma predeterminada); un lote que además lleva `SET` se ejecuta de forma síncrona.  Una convergencia o una destrucción que ha agotado el tiempo de espera puede haber cambiado ya recursos, así que lea el libro mayor antes de reintentar.  Con la [extensión de skills](/command-line-usage/mcp#skills) habilitada, el servidor también sirve una skill `stackql-iac` que describe estas instrucciones al agente.

## Permisos {#permissions}

Con la [gestión de accesos](/command-line-usage/access-management) habilitada, una convergencia requiere `execute` sobre `host/sql/insert` y `host/iac/run`, una destrucción `host/sql/delete` y `host/iac/destroy`, y una recuperación `host/sql/update` y `host/iac/recover`, además de los permisos sobre las operaciones del provider y las credenciales que necesitan los recursos.  Una convergencia con `prune = 1`, y un `INSERT` en `plan` que aplica un conjunto de cambios con poda, también requieren `execute` sobre `host/iac/destroy`.

## Solución de problemas {#troubleshooting}

- `'state' must name a directory inside the iac state root`: use un nombre relativo sin `..`.
- `ledger accepts collection, state and optional resource_key predicates`: quite `region` y las demás columnas de ámbito de las lecturas del libro mayor.
- Errores de credenciales al destruir: la configuración de `--auth` solo se pasa para el provider del primer recurso de una convergencia o una previsualización.  Una destrucción, y los providers posteriores al primero, resuelven las credenciales a partir de la configuración propia del documento del provider y de las variables de entorno.
- Una ejecución fallida que informa de que sus recursos se compensaron y de que ninguno ha quedado sin completar deja marcadores de eliminación para esas claves en el libro mayor.  Verifique que los recursos antiguos ya no existen en el provider antes de volver a hacer converger.
