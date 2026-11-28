---
title: JSON_ARRAY_INSERT
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventario de nube
description: "Función JSON_ARRAY_INSERT en StackQL: insertar valores en un array JSON en las posiciones indicadas, desplazando los elementos posteriores."
image: "/img/stackql-featured-image.png"
---
Inserta uno o más valores en un array JSON en las posiciones indicadas.  Los elementos existentes en una posición y a continuación de ella se desplazan un lugar a la derecha; `$[#]` agrega al final.

Consulte también:  
[[` SELECT `]](/language-spec/select) [[` JSON_INSERT `]](/language-spec/functions/json/json_insert) [[` JSON_ARRAY_LENGTH `]](/language-spec/functions/json/json_array_length)

* * * 

## Sintaxis {#syntax}

```sql
SELECT JSON_ARRAY_INSERT(json_array, path, value [, path, value ...]) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*json_array*__  
Un valor JSON que contiene el array.

__*path*__  
La ruta JSON de la posición de inserción, por ejemplo `$[0]`, `$[1]` o `$[#]` (después del último elemento).

__*value*__  
El valor que se inserta en esa posición.

## Valor(es) devuelto(s) {#return-values}
Devuelve la cadena JSON modificada.

* * *

## Ejemplos {#examples}

### Insertar y agregar al final {#insert-and-append}

La primera llamada inserta en la segunda posición y la segunda agrega al final:

```sql
SELECT JSON_ARRAY_INSERT('[1, 2, 3]', '$[1]', 'x') AS a,
JSON_ARRAY_INSERT('[1, 2, 3]', '$[#]', 'end') AS b;
```

```
|---------------|-----------------|
|       a       |        b        |
|---------------|-----------------|
| [1,"x",2,3]   | [1,2,3,"end"]   |
|---------------|-----------------|
```

### Agregar al principio de un campo array {#prepend-to-an-array-field}

La siguiente consulta agrega un valor al principio del array `topics` de cada repositorio de una organización de GitHub:

```sql
SELECT name, JSON_ARRAY_INSERT(topics, '$[0]', 'stackql') AS topics
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Para obtener más información, consulte [https://www.sqlite.org/json1.html#jarrayins](https://www.sqlite.org/json1.html#jarrayins)
