---
title: TYPEOF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventario de nube
description: "Función TYPEOF en StackQL: el tipo de almacenamiento de un valor, que es null, integer, real, text o blob."
image: "/img/stackql-featured-image.png"
---
Devuelve el tipo de almacenamiento de un valor: `null`, `integer`, `real`, `text` o `blob`.  Los campos de tipo objeto y array de las respuestas de los providers se almacenan como texto JSON, por lo que devuelven `text`.

Consulte también:  
[[` SELECT `]](/language-spec/select) [[ Tipos de datos ]](/language-spec/data-types) [[` JSON_TYPE `]](/language-spec/functions/json/json_type)

* * * 

## Sintaxis {#syntax}

```sql
SELECT TYPEOF(expression) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*expression*__  
Cualquier expresión.

## Valor(es) devuelto(s) {#return-values}
Devuelve una cadena.

* * *

## Ejemplos {#examples}

### Tipos de valores literales {#types-of-literal-values}

Cada literal devuelve su propio tipo:

```sql
SELECT TYPEOF(42) AS i, TYPEOF(4.2) AS r, TYPEOF('42') AS t, TYPEOF(NULL) AS n, TYPEOF(x'00') AS b;
```

```
|------|---------|------|------|------|
|  b   |    i    |  n   |  r   |  t   |
|------|---------|------|------|------|
| blob | integer | null | real | text |
|------|---------|------|------|------|
```

### Tipos de campos de providers {#types-of-provider-fields}

La siguiente consulta muestra los tipos de un campo entero, un campo array y un campo objeto que a veces falta en las filas de repositorios de GitHub:

```sql
SELECT name,
TYPEOF(stargazers_count) AS stars_type,
TYPEOF(topics) AS topics_type,
TYPEOF(license) AS license_type
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Para obtener más información, consulte [https://www.sqlite.org/lang_corefunc.html#typeof](https://www.sqlite.org/lang_corefunc.html#typeof)
