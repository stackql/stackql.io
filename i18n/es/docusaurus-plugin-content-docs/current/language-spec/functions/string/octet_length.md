---
title: OCTET_LENGTH
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventario de nube
description: "Función OCTET_LENGTH en StackQL: el número de bytes de la codificación UTF-8 de una cadena."
image: "/img/stackql-featured-image.png"
---
Devuelve el número de bytes de la codificación de una cadena, mientras que [`LENGTH`](/language-spec/functions/string/length) cuenta caracteres.

Consulte también:  
[[` SELECT `]](/language-spec/select) [[` LENGTH `]](/language-spec/functions/string/length)

* * * 

## Sintaxis {#syntax}

```sql
SELECT OCTET_LENGTH(string) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*string*__  
Una cadena o un BLOB.  Un número se mide en su forma de texto.

## Valor(es) devuelto(s) {#return-values}
Devuelve un entero.  El resultado es `NULL` si *string* es `NULL`.

* * *

## Ejemplos {#examples}

### Caracteres y bytes {#characters-and-bytes}

El carácter acentuado ocupa dos bytes en UTF-8:

```sql
SELECT LENGTH('héllo') AS chars, OCTET_LENGTH('héllo') AS bytes;
```

```
|-------|-------|
| bytes | chars |
|-------|-------|
| 6     | 5     |
|-------|-------|
```

Para obtener más información, consulte [https://www.sqlite.org/lang_corefunc.html#octet_length](https://www.sqlite.org/lang_corefunc.html#octet_length)
