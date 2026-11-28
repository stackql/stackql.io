---
title: GLOB
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventario de nube
description: "Función GLOB en StackQL: comparación de una cadena con un patrón de comodines al estilo de Unix, con distinción entre mayúsculas y minúsculas."
image: "/img/stackql-featured-image.png"
---
Comprueba si una cadena coincide con un patrón con comodines de nombres de archivo de Unix.  La coincidencia distingue entre mayúsculas y minúsculas: `*` coincide con cualquier secuencia de caracteres, `?` coincide con un carácter y `[...]` coincide con un carácter de un conjunto.

Consulte también:  
[[` SELECT `]](/language-spec/select) [[` REGEXP_LIKE `]](/language-spec/functions/re/regexp_like) [[` INSTR `]](/language-spec/functions/string/instr)

* * * 

## Sintaxis {#syntax}

```sql
SELECT GLOB(pattern, string) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*pattern*__  
El patrón de comodines.

__*string*__  
La cadena que se compara con el patrón.

> El analizador sintáctico de StackQL no acepta la forma de operador `string GLOB pattern`; use la forma de función.

## Valor(es) devuelto(s) {#return-values}
Devuelve un valor verdadero cuando *string* coincide con *pattern* y, en caso contrario, un valor falso: `1` o `0` en una consulta sin una relación de provider, `true` o `false` cuando se evalúa sobre filas de un provider.  Úsela como condición en lugar de comparar el resultado con un número.

* * *

## Ejemplos {#examples}

### Coincidencia con distinción entre mayúsculas y minúsculas {#case-sensitive-matching}

El segundo patrón no coincide porque `GLOB` distingue entre mayúsculas y minúsculas:

```sql
SELECT GLOB('*.io', 'stackql.io') AS a, GLOB('*.IO', 'stackql.io') AS b;
```

```
|---|---|
| a | b |
|---|---|
| 1 | 0 |
|---|---|
```

### Filtrar filas por un patrón de nombre {#filter-rows-by-a-name-pattern}

La siguiente consulta devuelve los repositorios de una organización de GitHub cuyos nombres empiezan por `docusaurus-plugin-`:

```sql
SELECT name
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND GLOB('docusaurus-plugin-*', name);
```

Para obtener más información, consulte [https://www.sqlite.org/lang_corefunc.html#glob](https://www.sqlite.org/lang_corefunc.html#glob)
