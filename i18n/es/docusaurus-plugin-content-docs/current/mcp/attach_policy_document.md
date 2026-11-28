---
title: attach_policy_document
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - mcp
  - attach_policy_document
  - carga de archivos
  - model context protocol
description: Herramienta MCP que acepta un documento de política o de cumplimiento en línea y lo expone como un recurso MCP de solo lectura, publicada cuando la extensión de archivos está habilitada
image: "/img/stackql-featured-image.png"
---

Acepta un documento de política o de cumplimiento como texto, como una política OPA/Rego, un conjunto de controles de cumplimiento u otro documento de GRC, y lo expone en modo de solo lectura como el recurso MCP `stackql://policies/<id>`, para que un agente pueda volver a leerlo mientras comprueba la infraestructura en vivo con respecto a él.  El documento se guarda solo en la memoria del servidor.  Disponible a partir de StackQL `v1.1.975`.

La herramienta solo se publica cuando el servidor se ejecuta con la [extensión de archivos](/command-line-usage/mcp#file-uploads) habilitada (`server.extensions.files.enabled: true`).

Consulte también:
[[ Descripción general de MCP ]](/command-line-usage/mcp) [[ Extensiones MCP ]](/command-line-usage/mcp#mcp-extensions) [[ `run_select_query` ]](/mcp/run_select_query)

* * *

## Entradas {#inputs}

| Argumento | Obligatorio | Descripción |
|--|--|--|
|`document`|Sí|El archivo como un `FileInput` de MCP con sus bytes en línea: `id`, `mimeType` y `size` son obligatorios, `data` lleva el contenido codificado en base64 (RFC 4648, alfabeto estándar, con relleno), y `name` y `digest` (`{"algorithm": "sha-256", "value": "<base64url, unpadded>"}`) son opcionales.|
|`label`|No|Un nombre para el documento.|

<br/>

Los archivos aceptados son `.rego`, `.yaml`, `.yml`, `.json`, `.md`, `.txt` y `.csv`, con un tipo de medio de texto (`text/*`, `application/json`, `application/yaml` o `application/octet-stream` evaluado por su contenido).  Un documento debe ser texto UTF-8 no vacío de un tamaño no superior a `server.extensions.files.max_inline_bytes` (1 MiB de forma predeterminada, 2 MiB como máximo).  Si falta `data`, el base64 no es válido, el `size` no coincide con los bytes decodificados, el archivo supera el límite, el hash es incorrecto, el contenido es binario o el archivo está vacío, se devuelve un error de herramienta y no se almacena nada.

* * *

## Salida {#output}

| Renderizador | Forma |
|--|--|
| Texto + enlace a recurso | Un resumen de una línea y un `resource_link` a `stackql://policies/<id>`, donde el servidor genera `<id>` |

<br/>

Vuelva a leer el documento con `resources/read` sobre el URI devuelto.  Los documentos almacenados no sobreviven a un reinicio y, cuando se superan los 100 documentos, se descarta el más antiguo.

* * *

## Control {#gating}

Permitida en todos los modos del servidor.  La herramienta no toca ningún recurso en la nube y solo escribe en la memoria del servidor, por lo que se clasifica como una lectura.  El registro de auditoría conserva el nombre, el tipo de medio, el tamaño y el hash del documento, nunca su contenido.
