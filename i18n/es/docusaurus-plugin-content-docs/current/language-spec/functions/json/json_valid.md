---
title: JSON_VALID
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventario de nube
description: "Funciones JSON_VALID y JSON_ERROR_POSITION en StackQL: comprobar si un valor es JSON válido y localizar el primer error de sintaxis."
image: "/img/stackql-featured-image.png"
---
Comprueba si una cadena es JSON bien formado.  `JSON_ERROR_POSITION` devuelve en su lugar la posición del primer error de sintaxis.

Consulte también:  
[[` SELECT `]](/language-spec/select) [[` JSON `]](/language-spec/functions/json/json-fn) [[` JSON_TYPE `]](/language-spec/functions/json/json_type)

* * * 

## Sintaxis {#syntax}

```sql
SELECT JSON_VALID(value) FROM <multipartIdentifier>;
SELECT JSON_ERROR_POSITION(value) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*value*__  
La cadena que se va a comprobar.

## Valor(es) devuelto(s) {#return-values}
`JSON_VALID` devuelve `1` para JSON bien formado (RFC 8259) y `0` en caso contrario, también para JSON5, como las claves sin comillas; el resultado es `NULL` para `NULL`.  `JSON_ERROR_POSITION` devuelve `0` para JSON válido y, en caso contrario, la posición del primer error, contando los caracteres desde uno.

* * *

## Ejemplos {#examples}

### Comprobar valores {#test-values}

El segundo valor tiene una clave sin comillas, por lo que no es JSON válido:

```sql
SELECT JSON_VALID('{"a": 1}') AS a, JSON_VALID('{a: 1}') AS b, JSON_VALID(NULL) AS c;
```

```
|---|---|------|
| a | b |  c   |
|---|---|------|
| 1 | 0 | null |
|---|---|------|
```

### Localizar un error de sintaxis {#locate-a-syntax-error}

Al segundo valor le falta un valor después de los dos puntos:

```sql
SELECT JSON_ERROR_POSITION('{"a": 1}') AS a, JSON_ERROR_POSITION('{"a": }') AS b;
```

```
|---|---|
| a | b |
|---|---|
| 0 | 6 |
|---|---|
```

Para obtener más información, consulte [https://www.sqlite.org/json1.html#jvalid](https://www.sqlite.org/json1.html#jvalid)
