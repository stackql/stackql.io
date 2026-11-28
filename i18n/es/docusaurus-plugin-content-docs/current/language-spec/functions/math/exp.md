---
title: EXP
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventario de nube
description: "Función EXP en StackQL: e (el número de Euler) elevado a la potencia de un argumento numérico."
image: "/img/stackql-featured-image.png"
---
Devuelve *e* (el número de Euler, aproximadamente 2.71828) elevado a la potencia de un argumento numérico.

Consulte también:  
[[` SELECT `]](/language-spec/select) [[` LN `]](/language-spec/functions/math/logarithmic/ln) [[` POW `]](/language-spec/functions/math/pow)

* * * 

## Sintaxis {#syntax}

```sql
SELECT EXP(numeric_expression) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*numeric_expression*__  
Una expresión de la categoría de tipos de datos numéricos exactos o numéricos aproximados.

## Valor(es) devuelto(s) {#return-values}
Devuelve un número de punto flotante.  El resultado es `NULL` si *numeric_expression* es `NULL`.

* * *

## Ejemplos {#examples}

### Valores exponenciales {#exponential-values}

La siguiente consulta devuelve *e*, *e* elevado a 0 y *e* elevado a -1:

```sql
SELECT EXP(1) AS e, EXP(0) AS one, EXP(-1) AS inverse_e;
```

```
|-------------------|---------------------|-----|
|         e         |      inverse_e      | one |
|-------------------|---------------------|-----|
| 2.718281828459045 | 0.36787944117144233 | 1   |
|-------------------|---------------------|-----|
```

Para obtener más información, consulte [https://www.sqlite.org/lang_mathfunc.html#exp](https://www.sqlite.org/lang_mathfunc.html#exp)
