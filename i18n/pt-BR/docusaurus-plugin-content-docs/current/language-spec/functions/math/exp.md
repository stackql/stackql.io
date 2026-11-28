---
title: EXP
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventário de nuvem
description: "Função EXP no StackQL: e (o número de Euler) elevado à potência de um argumento numérico."
image: "/img/stackql-featured-image.png"
---
Retorna *e* (o número de Euler, aproximadamente 2.71828) elevado à potência de um argumento numérico.

Veja também:  
[[` SELECT `]](/language-spec/select) [[` LN `]](/language-spec/functions/math/logarithmic/ln) [[` POW `]](/language-spec/functions/math/pow)

* * * 

## Sintaxe {#syntax}

```sql
SELECT EXP(numeric_expression) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*numeric_expression*__  
Uma expressão da categoria de tipos de dados numéricos exatos ou numéricos aproximados.

## Valor(es) retornado(s) {#return-values}
Retorna um número de ponto flutuante.  O resultado é `NULL` se *numeric_expression* for `NULL`.

* * *

## Exemplos {#examples}

### Valores exponenciais {#exponential-values}

A consulta a seguir retorna *e*, *e* elevado a 0 e *e* elevado a -1:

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

Para obter mais informações, consulte [https://www.sqlite.org/lang_mathfunc.html#exp](https://www.sqlite.org/lang_mathfunc.html#exp)
