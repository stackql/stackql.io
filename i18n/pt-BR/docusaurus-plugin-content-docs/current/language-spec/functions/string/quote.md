---
title: QUOTE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventário de nuvem
description: "Função QUOTE no StackQL: o texto de um valor como literal SQL, com as strings entre aspas simples e as aspas internas duplicadas."
image: "/img/stackql-featured-image.png"
---
Retorna o texto de um valor como um literal SQL: strings são colocadas entre aspas simples, com as aspas simples internas duplicadas, números são retornados como estão e `NULL` é retornado como a palavra `NULL`.

Veja também:  
[[` SELECT `]](/language-spec/select) [[` JSON_QUOTE `]](/language-spec/functions/json/json_quote)

* * * 

## Sintaxe {#syntax}

```sql
SELECT QUOTE(value) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*value*__  
Qualquer valor.

## Valor(es) retornado(s) {#return-values}
Retorna uma string.

* * *

## Exemplos {#examples}

### Colocar valores entre aspas como literais SQL {#quote-values-as-sql-literals}

A consulta a seguir coloca entre aspas uma string que contém um apóstrofo, um número e `NULL`:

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

Para obter mais informações, consulte [https://www.sqlite.org/lang_corefunc.html#quote](https://www.sqlite.org/lang_corefunc.html#quote)
