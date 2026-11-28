---
title: QUOTE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventario de nube
description: "Función QUOTE en StackQL: el texto de un valor como literal SQL, con las cadenas entre comillas simples y las comillas internas duplicadas."
image: "/img/stackql-featured-image.png"
---
Devuelve el texto de un valor como literal SQL: las cadenas se encierran entre comillas simples con las comillas simples internas duplicadas, los números se devuelven tal cual y `NULL` se devuelve como la palabra `NULL`.

Consulte también:  
[[` SELECT `]](/language-spec/select) [[` JSON_QUOTE `]](/language-spec/functions/json/json_quote)

* * * 

## Sintaxis {#syntax}

```sql
SELECT QUOTE(value) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*value*__  
Cualquier valor.

## Valor(es) devuelto(s) {#return-values}
Devuelve una cadena.

* * *

## Ejemplos {#examples}

### Entrecomillar valores como literales SQL {#quote-values-as-sql-literals}

La siguiente consulta entrecomilla una cadena que contiene un apóstrofo, un número y `NULL`:

```sql
SELECT QUOTE('it''s') AS s, QUOTE(42) AS n, QUOTE(NULL) AS z;
```

```
|---------|----|------|
|    s    | n  |  z   |
|---------|----|------|
| 'it''s' | 42 | NULL |
|---------|----|------|
```

Para obtener más información, consulte [https://www.sqlite.org/lang_corefunc.html#quote](https://www.sqlite.org/lang_corefunc.html#quote)
