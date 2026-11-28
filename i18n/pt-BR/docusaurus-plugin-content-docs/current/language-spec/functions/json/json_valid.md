---
title: JSON_VALID
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventário de nuvem
description: "Funções JSON_VALID e JSON_ERROR_POSITION no StackQL: testar se um valor é JSON válido e localizar o primeiro erro de sintaxe."
image: "/img/stackql-featured-image.png"
---
Testa se uma string é um JSON bem formado.  `JSON_ERROR_POSITION`, por sua vez, retorna a posição do primeiro erro de sintaxe.

Veja também:  
[[` SELECT `]](/language-spec/select) [[` JSON `]](/language-spec/functions/json/json-fn) [[` JSON_TYPE `]](/language-spec/functions/json/json_type)

* * * 

## Sintaxe {#syntax}

```sql
SELECT JSON_VALID(value) FROM <multipartIdentifier>;
SELECT JSON_ERROR_POSITION(value) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*value*__  
A string a ser testada.

## Valor(es) retornado(s) {#return-values}
`JSON_VALID` retorna `1` para um JSON bem formado (RFC 8259) e `0` caso contrário, inclusive para JSON5, como chaves sem aspas; o resultado é `NULL` para `NULL`.  `JSON_ERROR_POSITION` retorna `0` para um JSON válido e, caso contrário, a posição do caractere do primeiro erro, contada a partir de 1.

* * *

## Exemplos {#examples}

### Testar valores {#test-values}

O segundo valor tem uma chave sem aspas, portanto não é um JSON válido:

```sql
SELECT JSON_VALID('{"a": 1}') AS a, JSON_VALID('{a: 1}') AS b, JSON_VALID(NULL) AS c;
```

```
|---|---|------|
| a | b |  c   |
|---|---|------|
| 1 | 0 | null |
|---|---|------|
```

### Localizar um erro de sintaxe {#locate-a-syntax-error}

No segundo valor falta um valor depois dos dois-pontos:

```sql
SELECT JSON_ERROR_POSITION('{"a": 1}') AS a, JSON_ERROR_POSITION('{"a": }') AS b;
```

```
|---|---|
| a | b |
|---|---|
| 0 | 6 |
|---|---|
```

Para obter mais informações, consulte [https://www.sqlite.org/json1.html#jvalid](https://www.sqlite.org/json1.html#jvalid)
