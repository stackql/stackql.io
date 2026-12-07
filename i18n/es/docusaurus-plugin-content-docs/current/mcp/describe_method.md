---
title: describe_method
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - mcp
  - describe_method
  - model context protocol
description: Herramienta MCP que devuelve el contrato de E/S tipado de un método de acceso de StackQL, con los esquemas anidados expandidos por profundidad o por ruta
image: "/img/stackql-featured-image.png"
---

Devuelve el contrato de E/S tipado de un único método de acceso: sus entradas, incluidos los campos del cuerpo de la solicitud, y los campos de la respuesta de cada fila.  Aquí es donde un agente obtiene los nombres de las columnas: cada fila lleva un `param_type` con el valor `input_required` (un predicado `WHERE` obligatorio y de coincidencia exacta), `input_optional` u `output` (un campo al que un `SELECT` o un `RETURNING` puede hacer referencia).  Un recurso no tiene una lista única de campos, porque cada método devuelve su propia forma, así que llame a esta herramienta para el método elegido de [`list_methods`](/mcp/list_methods) antes de la primera consulta sobre él.

A partir de `v1.1.959`, el resultado es superficial de forma predeterminada: los objetos y arrays anidados se expanden un nivel, con recuentos de hijos y marcadores de truncamiento donde el esquema continúa, y se omiten las descripciones.  Use `depth` y `path` para profundizar en un campo anidado, y `descriptions` para incluir las descripciones de los campos.  El descubrimiento lee documentos de provider verificados y no hace llamadas a la API del provider.  En las versiones anteriores, la herramienta siempre devolvía el contrato completo y extendido.

Consulte también:
[[ Descripción general de MCP ]](/command-line-usage/mcp) [[ `list_methods` ]](/mcp/list_methods) [[ `run_select_query` ]](/mcp/run_select_query)

* * *

## Entradas {#inputs}

| Argumento | Obligatorio | Descripción |
|--|--|--|
|`provider`|Sí|Nombre del provider.|
|`service`|Sí|Servicio de ese provider.|
|`resource`|Sí|Recurso de `provider.service`.|
|`method`|Sí|Nombre del método tal como lo devuelve [`list_methods`](/mcp/list_methods).|
|`depth`|No|Cuántos niveles del esquema anidado se expanden.  Valor predeterminado: `1`; máximo: `32`.|
|`path`|No|Una ruta con puntos a un campo anidado que se expande en lugar del contrato completo, por ejemplo `data__networkInterfaces.accessConfigs`.  Los elementos de los arrays se recorren de forma implícita.|
|`descriptions`|No|`true` incluye las descripciones de los campos.  Valor predeterminado: `false`.|
|`param_type`|No|Devuelve solo los campos `input`, `output`, `input_required` o `input_optional`.|
|`include_global`|No|`true` incluye los controles de consulta opcionales que un documento de provider declara de forma global en lugar de por método.  Valor predeterminado: `false`.|
|`format`|No|Renderizado del texto: `markdown` o `json`.  Cuando se omite, usa la configuración de renderizado del servidor.|

<br/>

Una vista está limitada a 4096 nodos de esquema; una mayor falla con un error que pide una `path` o una `depth` más restringida.  La misma vista está disponible en SQL mediante [`DESCRIBE METHOD`](/language-spec/describe) y la relación `stackql_preview.metadata.method_fields`.

<br/>

:::info

Los identificadores no pueden contener espacios en blanco, signos de punto y coma ni barras invertidas; una entrada de ese tipo se rechaza antes de construir ninguna instrucción.  A partir de `v1.2.1025`, el nombre del provider tampoco puede contener comillas, acentos graves, barras ni `..`, y se rechaza con `forbidden characters in provider`.

:::

* * *

## Salida {#output}

| Renderizador | Forma |
|--|--|
| KV | Una fila por campo de entrada y de salida: nombre, tipo, `param_type` (`input_required`, `input_optional` u `output`), `shape` (un subconjunto de JSON Schema con propiedades o elementos, enums, formatos, nombres de red, recuentos de hijos y marcadores de truncamiento) y, con `descriptions`, la descripción |

* * *

## Control {#gating}

Permitida en todos los modos del servidor.  De solo lectura.

* * *

## Ejemplo {#example}

Pruebe este prompt con cualquier cliente MCP que tenga registrado el servidor MCP de StackQL:

```
Show me everything I need to know to call the insert method  
on Google Compute networks -- required parameters,  
optional parameters, and the request body shape.
```

Este es un ejemplo en Claude Desktop:

<video autoPlay loop muted playsInline style={{maxWidth: '600px', width: '100%', display: 'block', margin: '0 auto', border: 'none', outline: 'none'}}>
  <source src="/img/videos/claude_desktop_mcp_describe_method_web.webm" type="video/webm" />
  <source src="/img/videos/claude_desktop_mcp_describe_method_web.mp4" type="video/mp4" />
</video>
