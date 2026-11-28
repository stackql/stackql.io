---
title: UNICODE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventario de nube
description: "Función UNICODE en StackQL: el punto de código Unicode del primer carácter de una cadena."
image: "/img/stackql-featured-image.png"
---
Devuelve el punto de código Unicode numérico del primer carácter de una cadena.

Consulte también:  
[[` SELECT `]](/language-spec/select) [[` CHAR `]](/language-spec/functions/string/char)

* * * 

## Sintaxis {#syntax}

```sql
SELECT UNICODE(string) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*string*__  
Una cadena.

## Valor(es) devuelto(s) {#return-values}
Devuelve un entero.  El resultado es `NULL` para `NULL` o para una cadena vacía.

* * *

## Ejemplos {#examples}

### Punto de código del primer carácter {#code-point-of-the-first-character}

La siguiente consulta devuelve los puntos de código de `S` y `é`:

```sql
SELECT UNICODE('StackQL') AS a, UNICODE('é') AS b;
```

```
|----|-----|
| a  |  b  |
|----|-----|
| 83 | 233 |
|----|-----|
```

Para obtener más información, consulte [https://www.sqlite.org/lang_corefunc.html#unicode](https://www.sqlite.org/lang_corefunc.html#unicode)
