---
title: CONCAT
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventario de nube
description: "Función CONCAT en StackQL: unir cualquier número de valores en una cadena, omitiendo los argumentos NULL."
image: "/img/stackql-featured-image.png"
---
Concatena sus argumentos en una cadena.  Los argumentos `NULL` se omiten, a diferencia del [operador `||`](/language-spec/functions/string/concatenation), que devuelve `NULL` cuando cualquiera de los operandos es `NULL`.

Consulte también:  
[[` SELECT `]](/language-spec/select) [[` CONCAT_WS `]](/language-spec/functions/string/concat_ws) [[ Concatenación ]](/language-spec/functions/string/concatenation)

* * * 

## Sintaxis {#syntax}

```sql
SELECT CONCAT(value [, value ...]) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*value*__  
Una o más expresiones.  Los números se convierten en texto.

## Valor(es) devuelto(s) {#return-values}
Devuelve una cadena.  Si todos los argumentos son `NULL`, el resultado es una cadena vacía.

* * *

## Ejemplos {#examples}

### Omitir valores NULL {#skip-null-values}

El argumento `NULL` no aporta nada al resultado:

```sql
SELECT CONCAT('stackql', '-', NULL, 'labs') AS v;
```

```
|--------------|
|      v       |
|--------------|
| stackql-labs |
|--------------|
```

### Construir una etiqueta a partir de columnas {#build-a-label-from-columns}

La siguiente consulta etiqueta cada repositorio de una organización de GitHub con su lenguaje principal:

```sql
SELECT name, CONCAT(name, ' (', language, ')') AS label
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Para obtener más información, consulte [https://www.sqlite.org/lang_corefunc.html#concat](https://www.sqlite.org/lang_corefunc.html#concat)
