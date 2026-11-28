---
title: UNICODE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventário de nuvem
description: "Função UNICODE no StackQL: o ponto de código Unicode do primeiro caractere de uma string."
image: "/img/stackql-featured-image.png"
---
Retorna o ponto de código Unicode numérico do primeiro caractere de uma string.

Veja também:  
[[` SELECT `]](/language-spec/select) [[` CHAR `]](/language-spec/functions/string/char)

* * * 

## Sintaxe {#syntax}

```sql
SELECT UNICODE(string) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*string*__  
Uma string.

## Valor(es) retornado(s) {#return-values}
Retorna um inteiro.  O resultado é `NULL` para `NULL` ou para uma string vazia.

* * *

## Exemplos {#examples}

### Ponto de código do primeiro caractere {#code-point-of-the-first-character}

A consulta a seguir retorna os pontos de código de `S` e `é`:

```sql
SELECT UNICODE('StackQL') AS a, UNICODE('é') AS b;
```

```
|----|-----|
| a  |  b  |
|----|-----|
| 83 | 233 |
|----|-----|
```

Para obter mais informações, consulte [https://www.sqlite.org/lang_corefunc.html#unicode](https://www.sqlite.org/lang_corefunc.html#unicode)
