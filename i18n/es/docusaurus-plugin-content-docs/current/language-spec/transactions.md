---
title: Transacciones
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - transacciones
  - begin
  - commit
  - rollback
  - compensación
description: "BEGIN, COMMIT y ROLLBACK en StackQL: agrupar instrucciones INSERT de provider para que una reversión descarte o elimine los recursos que crearían, con diarios duraderos, recuperación y configuración por sesión."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

Agrupa instrucciones de provider para que se confirmen juntas o se reviertan eliminando los recursos que crearon.  Disponible a partir de StackQL `v1.1.959`.

Consulte también:  
[[` INSERT `]](/language-spec/insert) [[` SET `]](/language-spec/set) [[ IaC nativa (versión preliminar) ]](/getting-started/native-iac) [[ Opciones globales ]](/command-line-usage/global-flags)

* * *

## Sintaxis {#syntax}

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

Las API en la nube no tienen transacciones propias, por lo que StackQL implementa una transacción como compensación: cada mutación del provider dentro de la transacción se registra en un diario duradero, y `ROLLBACK` deshace las mutaciones ejecutadas llamando a la operación inversa que declara el provider (para una creación, la eliminación).  No es aislamiento de base de datos: los demás clientes ven cada cambio en cuanto el provider lo aplica, y no se emula ningún aislamiento para el backend SQL.

A partir de `v1.1.959`, toda transacción la ejecuta la funcionalidad de transacciones de `omnisdk` del motor, sin necesidad de configuración.  Los coordinadores de transacciones anteriores y la opción `--acid` se eliminaron en esa versión.

## Comportamiento {#behaviour}

En el modo diferido (`lazy`), el predeterminado, una mutación dentro de una transacción se pone en cola en lugar de enviarse, y `ROLLBACK` descarta la cola, por lo que las siguientes instrucciones no envían nada al provider:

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

- `BEGIN` imprime `transaction begun: <id>`, una mutación en cola imprime `mutating statement queued`, `COMMIT` imprime `transaction committed` y `ROLLBACK` imprime `Rollback OK`.
- Solo se pueden confirmar creaciones: un `INSERT` a través de un método del provider cuya declaración `inverse` indica el método de eliminación y el campo de la respuesta que identifica el recurso creado.  `UPDATE`, `DELETE`, `REPLACE` y otras mutaciones, y un `INSERT` a través de un método sin operación inversa declarada, fallan antes de enviar nada al provider, en `COMMIT` en el modo diferido (`lazy`) o al ejecutarse en el modo inmediato (`eager`).  Las declaraciones de operaciones inversas son nuevas y la mayoría de los métodos de providers publicados aún no tienen una, así que compruebe un provider antes de confiar en una transacción para él.  Los autores de providers las declaran como se describe en [Desarrollar providers de StackQL](/developers/developing-stackql-providers#transaction-inverses).
- En el modo diferido (`lazy`), las mutaciones en cola se envían en `COMMIT`.  Una lectura, o una instrucción con `RETURNING`, envía primero las mutaciones en cola para ver su efecto.  En el modo inmediato (`eager`), cada mutación se envía cuando se ejecuta, y `ROLLBACK` elimina los recursos ya creados.  El modo se establece con [`$.transaction`](#transaction-configuration) o con `rollback_type` en la opción [`--session`](/command-line-usage/global-flags) (`nop`, el valor predeterminado, selecciona `lazy`; `eager` selecciona `eager`).
- Dentro de una transacción, la primera instrucción que falla termina el lote.  Un error de sintaxis o una instrucción DDL local (`CREATE TABLE`, `CREATE VIEW`, `CREATE MATERIALIZED VIEW`) se rechaza y aborta la transacción; a continuación, `COMMIT` se rechaza hasta `ROLLBACK`.  Fuera de una transacción, el DDL local se comporta como antes.
- `SET`, `UNSET` y otras instrucciones que no son lecturas ni creaciones del provider se rechazan dentro de una transacción con `statement cannot execute inside a provider transaction`.  Configure la sesión antes de `BEGIN`.
- Las transacciones anidadas se rechazan, y `COMMIT` o `ROLLBACK` sin una transacción abierta falla con `no active provider transaction`.
- `stackql exec` termina con el estado `1` cuando falla una instrucción de una transacción.
- Los cursores de lectura deben consumirse antes de `COMMIT` o `ROLLBACK`.  Los clientes de PostgreSQL que abren transacciones de forma implícita (SQLAlchemy, psycopg) necesitan una conexión `AUTOCOMMIT` para ejecutar DDL local.

El diario y los registros de transacción se guardan con el estado de la [IaC nativa](/getting-started/native-iac#ledger-and-state-location) en `<approot>/iac`: los registros de transacción en `ledger/<collection>/.transactions/` y los diarios en `journal/txn-<id>.jsonl`.

## Estado de la transacción {#transaction-status}

`stackql_preview.txn.status` devuelve el `id`, el `status`, la `version` y las mutaciones `pending` (un array JSON) de la transacción abierta, y no acepta predicados:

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

## Configuración de la transacción {#transaction-configuration}

De forma predeterminada, una transacción usa la colección `sql` en la raíz de estado de IaC.  `SET "$.transaction"` reemplaza la configuración de la siguiente transacción de la sesión; debe ser un objeto JSON completo, necesita una `collection` y no puede cambiar mientras hay una transacción abierta:

```sql
SET "$.transaction" = '{"collection": "demo", "mode": "lazy"}';
BEGIN;
SELECT * FROM stackql_preview.txn.status;
COMMIT;
```

| Clave | Descripción |
|--|--|
| `collection` | Obligatorio.  Colección del libro mayor en la que la transacción registra sus recursos. |
| `state` | Directorio opcional bajo la raíz de estado de IaC, como en la IaC nativa. |
| `mode` | `lazy` o `eager`, que anula `rollback_type`. |
| `keys`, `targets` | Direccionamiento explícito de recursos.  `targets` asigna a una relación su clave de recurso, su campo de identidad y su parámetro de direccionamiento, por ejemplo `{"aws.ec2.vpcs": {"key": "vpc", "identity": "VpcId", "addressed_by": "VpcId"}}`.  Solo se necesita cuando la identidad de una creación no se puede derivar de la operación inversa declarada por el provider. |
| `lease_seconds` | Concesión que se mantiene sobre la colección.  Valor predeterminado: `300`. |
| `timeout_seconds` | Duración máxima de la ejecución.  Valor predeterminado: `900`. |
| `resume_id` | ID de una transacción anterior que se va a reanudar; consulte [Recuperación](#recovery). |

<br/>

`UNSET "$.transaction"` restablece los valores predeterminados.  Los alias de provider (`$.providers`) no se pueden usar dentro de una transacción.

## Recuperación {#recovery}

Un proceso que termina con una transacción abierta la deja en el diario, y su concesión caduca después de `lease_seconds`.  Para terminarla, vuelva a conectarse, establezca la misma colección y el mismo estado con `resume_id` y luego ejecute `BEGIN`; lea el estado de la transacción antes de cualquier otra cosa y después ejecute `COMMIT` o `ROLLBACK`:

```sql
SET "$.transaction" = '{"collection": "demo", "resume_id": "SHFQN2KCDNFPWNN6XXWPC22KX4"}';
BEGIN;
SELECT * FROM stackql_preview.txn.status;
ROLLBACK;
```

Detenga o aísle primero el proceso anterior: una concesión no puede bloquear las solicitudes al provider que ya están en curso.  Un ID de transacción cerrada no se puede reanudar.

Cuando el resultado de una mutación es incierto, verifique el estado del provider y regístrelo con `stackql_preview.txn.recover`, pasando la `version` de la transacción que muestra su estado, un array JSON `resources` con `key`, `outcome` (`applied` o `absent`), la `version` observada del recurso y, para una creación aplicada, la `identity` verificada, y `continue`: `'true'` certifica que la instrucción se completó, `'false'` la aborta para una reversión posterior.  La recuperación no envía ninguna solicitud al provider:

```sql
SELECT * FROM stackql_preview.txn.recover
WHERE version = '7'
  AND resources = '[{"key": "item", "outcome": "applied", "version": "2", "identity": "id-0123"}]'
  AND continue = 'false';
ROLLBACK;
```

## Permisos {#permissions}

Con la [gestión de accesos](/command-line-usage/access-management) habilitada, `BEGIN`, `COMMIT` y `ROLLBACK` requieren `execute` sobre `host/sql/begin`, `host/sql/commit` y `host/sql/rollback`, y las comprobaciones de propiedad y de permisos se aplican a cada operación de la transacción.  Sin ella, una transacción abierta está vinculada a su sesión, pero un ID de transacción duradero no establece la propiedad por parte de un usuario.
