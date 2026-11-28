---
title: CONCAT_WS
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventario de nube
description: "Función CONCAT_WS en StackQL: unir valores en una cadena con un separador entre ellos, omitiendo los valores NULL."
image: "/img/stackql-featured-image.png"
---
Concatena en una cadena los argumentos que siguen al primero, con el primer argumento colocado entre ellos como separador.  Los valores `NULL` se omiten, junto con su separador.

Consulte también:  
[[` SELECT `]](/language-spec/select) [[` CONCAT `]](/language-spec/functions/string/concat) [[ Concatenación ]](/language-spec/functions/string/concatenation)

* * * 

## Sintaxis {#syntax}

```sql
SELECT CONCAT_WS(separator, value [, value ...]) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*separator*__  
La cadena que se coloca entre valores consecutivos.

__*value*__  
Una o más expresiones.  Los números se convierten en texto.

## Valor(es) devuelto(s) {#return-values}
Devuelve una cadena.  El resultado es `NULL` si *separator* es `NULL`.

* * *

## Ejemplos {#examples}

### Unir valores con un separador {#join-values-with-a-separator}

El valor `NULL` y su separador se omiten:

```sql
SELECT CONCAT_WS('-', 'a', 'b', NULL, 'c') AS v;
```

```
|-------|
|   v   |
|-------|
| a-b-c |
|-------|
```

### Construir una ruta a partir de columnas {#build-a-path-from-columns}

La siguiente consulta construye una ruta `owner/repository/branch` para cada repositorio de una organización de GitHub:

```sql
SELECT CONCAT_WS('/', 'stackql-labs', name, default_branch) AS repo_path
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Para obtener más información, consulte [https://www.sqlite.org/lang_corefunc.html#concat_ws](https://www.sqlite.org/lang_corefunc.html#concat_ws)
