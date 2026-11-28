---
title: OCTET_LENGTH
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventário de nuvem
description: "Função OCTET_LENGTH no StackQL: o número de bytes da codificação UTF-8 de uma string."
image: "/img/stackql-featured-image.png"
---
Retorna o número de bytes da codificação de uma string, enquanto [`LENGTH`](/language-spec/functions/string/length) conta caracteres.

Veja também:  
[[` SELECT `]](/language-spec/select) [[` LENGTH `]](/language-spec/functions/string/length)

* * * 

## Sintaxe {#syntax}

```sql
SELECT OCTET_LENGTH(string) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*string*__  
Uma string ou um BLOB.  Um número é medido em sua forma de texto.

## Valor(es) retornado(s) {#return-values}
Retorna um inteiro.  O resultado é `NULL` se *string* for `NULL`.

* * *

## Exemplos {#examples}

### Caracteres e bytes {#characters-and-bytes}

O caractere acentuado ocupa dois bytes em UTF-8:

```sql
SELECT LENGTH('héllo') AS chars, OCTET_LENGTH('héllo') AS bytes;
```

```
|-------|-------|
| bytes | chars |
|-------|-------|
| 6     | 5     |
|-------|-------|
```

Para obter mais informações, consulte [https://www.sqlite.org/lang_corefunc.html#octet_length](https://www.sqlite.org/lang_corefunc.html#octet_length)
