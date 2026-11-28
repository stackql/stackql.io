---
title: JSON_ARRAY
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventario de nube
description: "Función JSON_ARRAY en StackQL: construir un array JSON a partir de una lista de valores."
image: "/img/stackql-featured-image.png"
---
Devuelve un array JSON cuyos elementos son sus argumentos.  Las cadenas se convierten en cadenas JSON, los números en números JSON y `NULL` en el `null` de JSON; un valor JSON producido por otra función JSON se incluye como JSON y no como cadena.

Consulte también:  
[[` SELECT `]](/language-spec/select) [[` JSON_OBJECT `]](/language-spec/functions/json/json_object) [[` JSON_GROUP_ARRAY `]](/language-spec/functions/json/json_group_array)

* * * 

## Sintaxis {#syntax}

```sql
SELECT JSON_ARRAY([value, ...]) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*value*__  
Cero o más valores.

## Valor(es) devuelto(s) {#return-values}
Devuelve una cadena con un array JSON.

* * *

## Ejemplos {#examples}

### Construir un array a partir de literales {#build-an-array-from-literals}

El último elemento se incluye como array porque procede de la función `JSON`:

```sql
SELECT JSON_ARRAY(1, 2.5, 'three', NULL, JSON('[4]')) AS v;
```

```
|----------------------------|
|             v              |
|----------------------------|
| [1,2.5,"three",null,[4]]   |
|----------------------------|
```

### Construir un array a partir de columnas {#build-an-array-from-columns}

La siguiente consulta devuelve el nombre, el número de estrellas y el número de forks de cada repositorio de una organización de GitHub como un único array:

```sql
SELECT name, JSON_ARRAY(name, stargazers_count, forks_count) AS stats
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Para obtener más información, consulte [https://www.sqlite.org/json1.html#jarray](https://www.sqlite.org/json1.html#jarray)
