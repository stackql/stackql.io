---
title: Sesiones de provider y secretos
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - sesiones de provider
  - multicuenta
  - credenciales
  - secretos
  - keychain
description: "Sesiones de provider en StackQL: vincular alias de provider con credenciales, tenancy y valores predeterminados propios, anular campos de credenciales por sesión y guardar secretos en memoria o en un almacén del SO."
image: "/img/stackql-featured-image.png"
---

Consulte también:  
[[` SET `]](/language-spec/set) [[` UNSET `]](/language-spec/unset) [[ Variables de sesión ]](/getting-started/session-variables) [[ Opciones globales ]](/command-line-usage/global-flags)

Una sesión puede vincular un provider bajo un alias con sus propias credenciales, etiqueta de tenancy, valores predeterminados de parámetros y límites de concurrencia de solicitudes, de modo que se pueden consultar varias cuentas o tenants del mismo provider en una sesión, y en una instrucción.  Los campos de credenciales también se pueden anular para la sesión, y los secretos se pueden guardar en la memoria de la sesión o, con una activación explícita del operador, en el almacén de secretos del sistema operativo.  A partir de `v1.1.959`, una sesión también puede establecer valores predeterminados de ajuste y de parámetros para un provider canónico y superponer parches a los documentos del provider.  Todo esto se configura con [`SET`](/language-spec/set) y [`UNSET`](/language-spec/unset); los alias, la anulación de credenciales y los secretos de sesión están disponibles a partir de StackQL `v1.0`.  La configuración de la próxima [transacción](/language-spec/transactions#transaction-configuration) de la sesión, `$.transaction`, se establece de la misma forma.

Todo lo descrito aquí tiene como ámbito la sesión actual.  Las conexiones independientes a un servidor `stackql srv` no comparten vinculaciones ni secretos, y cada solicitud MCP es su propia sesión, así que configure y consulte en un mismo lote de instrucciones cuando use el servidor MCP.  El servidor MCP clasifica un lote así como `unknown`, por lo que [requiere aprobación](/command-line-usage/mcp#statement-classification) salvo que el servidor se ejecute en el modo `full_access`, y se rechaza en el modo `read_only`.

## Alias de provider {#provider-aliases}

`SET "$.providers.<alias>"` vincula un alias a un provider.  El valor es un documento JSON contenido en una cadena:

| Clave | Obligatorio | Descripción |
|--|--|--|
| `provider` | Sí | El provider canónico al que se resuelve el alias, por ejemplo `aws`. |
| `tenancy` | Sí | Una etiqueta de agrupación, como un nombre de cuenta o de tenant.  StackQL no la verifica con el provider. |
| `auth` | Uno de `auth` o `auth_secret` | Un documento de autenticación en el formato de alias, que difiere de la entrada del provider en el objeto [`--auth`](/command-line-usage/global-flags): para AWS, las claves son `access_key_id_env_var` y `secret_access_key_env_var`, no `keyIDenvvar` y `credentialsenvvar`, y una clave que el formato de alias no conoce falla con `invalid session configuration field or type`.  El alias no toma prestadas las credenciales del provider canónico. |
| `auth_secret` | Uno de `auth` o `auth_secret` | El nombre de un [secreto de sesión](#session-secrets) que contiene el documento de autenticación. |
| `params` | No | Valores predeterminados para los parámetros declarados del provider, incluidos los parámetros de servidor declarados.  Un predicado en la consulta anula un valor predeterminado. |
| `tuning` | No | Límites `max_concurrent` y `max_per_host` para las solicitudes del alias y, a partir de `v1.1.959`, `page_limit`, `proxy_port`, `retry_tries` y `retry_rate` (consulte [Valores predeterminados del provider](#provider-defaults)).  Los alias que comparten provider y tenancy comparten estos controles y deben declarar ajustes idénticos. |
<br/>
El siguiente ejemplo vincula dos cuentas de AWS con alias distintos, cada una de las cuales lee sus claves de variables de entorno con nombres diferentes, y consulta ambas en una instrucción:

```sql
SET "$.providers.production" = '{
  "provider": "aws",
  "tenancy": "production-account",
  "auth": {
    "type": "aws_signing_v4",
    "access_key_id_env_var": "PRODUCTION_AWS_ACCESS_KEY_ID",
    "secret_access_key_env_var": "PRODUCTION_AWS_SECRET_ACCESS_KEY"
  },
  "params": {"region": "ap-southeast-2"},
  "tuning": {"max_concurrent": 4, "max_per_host": 4}
}';

SET "$.providers.development" = '{
  "provider": "aws",
  "tenancy": "development-account",
  "auth": {
    "type": "aws_signing_v4",
    "access_key_id_env_var": "DEVELOPMENT_AWS_ACCESS_KEY_ID",
    "secret_access_key_env_var": "DEVELOPMENT_AWS_SECRET_ACCESS_KEY"
  },
  "params": {"region": "ap-southeast-2"},
  "tuning": {"max_concurrent": 2}
}';

SELECT name, 'production' AS account FROM production.s3.buckets
UNION ALL
SELECT name, 'development' AS account FROM development.s3.buckets;
```

Las referencias a variables de entorno se resuelven a partir del entorno del proceso de StackQL; no existe un entorno local de la sesión.  Las credenciales temporales de AWS también necesitan el campo del token de sesión o la referencia a su variable de entorno.

Un alias se comporta como su provider en las instrucciones de metadatos y de datos: `SHOW`, `DESCRIBE`, `SELECT`, `INSERT`, `UPDATE`, `DELETE` y `EXEC` aceptan el alias en lugar del nombre del provider.  Los alias no se extienden a las relaciones nativas incorporadas ni a las relaciones de IaC en versión preliminar.  Las ramas de `UNION ALL` que usan alias distintos se ejecutan de forma secuencial.

Cada consulta toma una instantánea independiente de las credenciales del alias.  Cambiar una vinculación afecta a las consultas posteriores, no a una que ya esté en ejecución.  `UNSET "$.providers.<alias>"` elimina la vinculación.

## Anular campos de credenciales {#overriding-credential-fields}

`SET "$.auth.<provider>.<field>"` cambia un campo del contexto de autenticación de un provider para la sesión; los nombres de campo son las claves de la entrada `--auth` del provider:

```sql
SET "$.auth.github.password_var" = 'GITHUB_TOKEN_READONLY';
SELECT name FROM github.repos.repos WHERE org = 'stackql';
UNSET "$.auth.github.password_var";
```

`SET "$.auth.<provider>"` reemplaza todo el documento de autenticación del provider para la sesión, en el formato de `--auth`, por ejemplo para cambiar a un [rol de AWS asumido](/ai/how-tos/authenticate-stackql-to-aws#assume-a-role):

```sql
SET "$.auth.aws" = '{"type": "aws_assume_role", "keyIDenvvar": "AWS_ACCESS_KEY_ID", "credentialsenvvar": "AWS_SECRET_ACCESS_KEY", "aws_role_arn": "arn:aws:iam::123456789012:role/StackQLReadOnly"}';
```

Como con los alias, el cambio se aplica a las consultas iniciadas después del `SET`.  Las consultas a un provider cuya autenticación se ha eliminado, o cuyo alias no tiene un `auth` utilizable, fallan antes de enviar ninguna solicitud.

## Valores predeterminados del provider {#provider-defaults}

A partir de `v1.1.959`, `SET "$.tuning_by_provider.<provider>"` y `SET "$.params_by_provider.<provider>"` establecen valores predeterminados de ajuste de las solicitudes y de parámetros para un provider canónico durante el resto de la sesión, sin vincular un alias:

```sql
SET "$.tuning_by_provider.google" = '{"page_limit": 3}';
SET "$.params_by_provider.google" = '{"maxResults": "200"}';
```

| Clave de ajuste | Descripción |
|--|--|
| `page_limit` | Número máximo de páginas que se leen por recurso.  `0` hereda el valor y un valor negativo elimina el límite. |
| `max_concurrent`, `max_per_host` | Límites de concurrencia de solicitudes. |
| `retry_tries`, `retry_rate` | Intentos y frecuencia de reintento HTTP, con el mismo significado que los ajustes globales de reintento del motor. |
| `proxy_port` | Reemplaza el puerto del proxy que el transporte HTTP selecciona para una solicitud.  `0` hereda el valor y `-1` restablece el puerto propio del transporte.  El transporte sigue decidiendo qué solicitudes usan un proxy, incluidas las exclusiones de `NO_PROXY`; `--http.proxy.port` sigue configurando el transporte del registro. |

<br/>

Un límite de páginas se resuelve a partir del `tuning.page_limit` de un alias, después del ajuste del provider canónico y después de [`--http.response.pageLimit`](/command-line-usage/global-flags).  Para las lecturas que declaran un parámetro de consulta `maxResults`, el valor procede del propio predicado de la consulta, después del `params.maxResults` de un alias, después de los parámetros del provider canónico y después de `--http.response.maxResults`.  Cada `SET` reemplaza el objeto de ese provider; `UNSET` en cualquiera de las dos rutas restablece los valores predeterminados heredados.  Las nuevas sesiones de cliente de un servidor `stackql srv` heredan estos valores predeterminados de la configuración del servidor, y los cambios posteriores permanecen dentro de la sesión.

## Combinación de documentos {#document-merge}

`SET "$.document_merge"` superpone parches a los documentos del provider para la sesión actual, de modo que las descripciones de documentos, las consultas basadas en documentos y las ejecuciones de [IaC nativa](/getting-started/native-iac) posteriores usan la vista con los parches aplicados mientras la copia del registro permanece sin cambios.  El valor es un objeto JSON con un array `patches`, en el que cada parche nombra un servicio basado en documentos y el fragmento que se combina en él, o `@` seguido de la ruta absoluta de un archivo JSON en el host de StackQL:

```sql
SET "$.document_merge" = '{"patches":[{"service":"stackql_unstable_google.compute","merge":{"components":{"x-stackQL-resources":{"networks":{"methods":{"list":{"response":{"objectKey":"$.items"}}}}}}}}]}';
-- or read the same configuration from a file on the StackQL host
SET "$.document_merge" = '@/absolute/path/merge.json';
UNSET "$.document_merge";
```

- Disponible a partir de StackQL `v1.1.959`.
- Cada `SET` reemplaza todo el conjunto de parches sobre los documentos base, así que incluya todos los fragmentos que necesite, en orden.  Un `SET` que falla conserva la vista anterior, un array `patches` vacío se rechaza y `UNSET` restablece la base.
- La vista combinada se construye en `<approot>/cache/document-views`, salvo que un objeto `doc_cache` junto a `patches` nombre otro directorio (`{"patches": [...], "doc_cache": {"dir": "/path/to/cache"}}`); `"fresh": true` se rechaza, así que use en su lugar un directorio de caché nuevo.  Mantenga la caché disponible mientras los lectores la usen.
- La construcción de la vista crea vínculos simbólicos a los documentos base.  En Windows, esto requiere un proceso con permiso para crear vínculos simbólicos (modo de desarrollador o una sesión con privilegios elevados); de lo contrario, el `SET` falla con `A required privilege is not held by the client`.
- El JSON en línea sigue el escape de cadenas de SQL; use la forma `@file` para los parches que incluyen programas o muchas comillas.  Las rutas de archivo se refieren al sistema de archivos del proceso de StackQL, no al de un cliente SQL remoto.

## Secretos de sesión {#session-secrets}

De forma predeterminada, cada sesión tiene un almacén de secretos solo en memoria, sin necesidad de configuración.  `SET "$.secrets.<name>"` almacena una cadena literal, normalmente un documento JSON de autenticación, y un alias de provider hace referencia a ella con `auth_secret`:

```sql
SET "$.secrets.production" = '{"type":"aws_signing_v4","access_key_id_env_var":"PRODUCTION_AWS_ACCESS_KEY_ID","secret_access_key_env_var":"PRODUCTION_AWS_SECRET_ACCESS_KEY"}';
SET "$.providers.production" = '{"provider":"aws","tenancy":"production-account","auth_secret":"production","params":{"region":"ap-southeast-2"}}';

SELECT name FROM production.s3.buckets;

UNSET "$.secrets.production";
```

Rotar un secreto afecta a las consultas posteriores; eliminarlo hace que fallen los usos posteriores.  Una sesión nueva recibe un almacén nuevo y vacío, y al terminar la sesión este se libera.  `UNSET "$.secret_store"` descarta la vinculación del almacén actual y vuelve a empezar con la memoria de la sesión vacía.

El uso normal de las credenciales, y las instrucciones `SET` que almacenan variables o configuración, no escriben secretos en el backend SQL.  Guardar datos confidenciales en una variable o una tabla ordinaria es responsabilidad del llamador.

## Almacenes de secretos persistentes del SO {#persistent-os-secret-stores}

El almacenamiento persistente está deshabilitado de forma predeterminada y solo lo puede habilitar el operador iniciando StackQL con `--allow-persistent-secrets`; SQL no puede concederlo.  Con la opción definida, una sesión selecciona un almacén del SO con:

```sql
SET "$.secret_store" = '{"backend": "os", "namespace": "stackql/provider-auth"}';
```

El almacén es el Keychain de macOS, el Secret Service de Linux (`secret-tool` con un servicio de sesión operativo) o el Credential Manager de Windows.  Solo se acepta el backend `os`: los almacenes de archivo plano, las rutas de archivo y cualquier recurso implícito a un archivo se rechazan incluso con la opción definida, y un servicio del SO no disponible falla en lugar de recurrir a un archivo.

Los valores escritos en un almacén del SO sobreviven a la sesión SQL y se eliminan explícitamente con `UNSET "$.secrets.<name>"`.  Restablecer la vinculación del almacén no elimina los valores ya persistidos.  El acceso al almacén lo determina la identidad del sistema operativo del proceso de StackQL; un espacio de nombres no es un control de acceso por usuario, así que no trate esta activación explícita como un almacén de secretos multiusuario.

## Valores secretos en SQL {#secret-values-in-sql}

Los valores secretos nunca se desreferencian en SQL a menos que el operador inicie StackQL con `--allow-secret-dereference`.  Con esa opción, referencias como `"$secrets.production"`, `"$secrets.production.credentials"`, `"$auth.github.password"` y `"$providers.production.auth.credentials"` se resuelven en las expresiones:

```sql
SELECT upper("$secrets.production.credentials") AS credential;

/*
-- the same statement in a session started without --allow-secret-dereference
SELECT upper("$secrets.production.credentials") AS credential;
-- FAILS with secret variable dereferencing is disabled
*/
```

Si se inicia sin la opción, la misma instrucción se rechaza antes de evaluar nada, como muestra la copia comentada.  La opción es un reconocimiento de que los valores desreferenciados explícitamente pueden llegar al almacenamiento intermedio de SQL, a los resultados, a los logs y a los artefactos de consulta persistidos.  La autenticación normal de los providers no la requiere.

## Permisos {#permissions}

Con la [gestión de accesos](/command-line-usage/access-management) habilitada, leer variables y secretos requiere `session/variables:read`, y `SET` o `UNSET` requiere `session/config:write`.  Un alias resuelto se autoriza como su provider canónico antes de la ejecución.  No se han implementado la propiedad ni las concesiones por variable y por secreto.
