---
title: SOUNDEX
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventario de nube
description: "Función SOUNDEX en StackQL: el código Soundex de cuatro caracteres de una cadena, para relacionar nombres que suenan parecido."
image: "/img/stackql-featured-image.png"
---
Devuelve el código Soundex de cuatro caracteres de una cadena, para poder relacionar nombres que suenan parecido en inglés, como `Robert` y `Rupert`.

Consulte también:  
[[` SELECT `]](/language-spec/select) [[` LOWER `]](/language-spec/functions/string/lower)

* * * 

## Sintaxis {#syntax}

```sql
SELECT SOUNDEX(string) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*string*__  
Una cadena.

## Valor(es) devuelto(s) {#return-values}
Devuelve una cadena de cuatro caracteres, una letra seguida de tres dígitos.  El resultado es `?000` para `NULL` o para una cadena sin letras ASCII.

* * *

## Ejemplos {#examples}

### Comparar nombres por su sonido {#compare-names-by-sound}

`Robert` y `Rupert` comparten código:

```sql
SELECT SOUNDEX('Robert') AS a, SOUNDEX('Rupert') AS b, SOUNDEX('Tymczak') AS c;
```

```
|------|------|------|
|  a   |  b   |  c   |
|------|------|------|
| R163 | R163 | T522 |
|------|------|------|
```

Para obtener más información, consulte [https://www.sqlite.org/lang_corefunc.html#soundex](https://www.sqlite.org/lang_corefunc.html#soundex)
