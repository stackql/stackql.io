---
title: SOUNDEX
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventário de nuvem
description: "Função SOUNDEX no StackQL: o código Soundex de quatro caracteres de uma string, para associar nomes com som parecido."
image: "/img/stackql-featured-image.png"
---
Retorna o código Soundex de quatro caracteres de uma string, para que nomes com som parecido em inglês, como `Robert` e `Rupert`, possam ser associados.

Veja também:  
[[` SELECT `]](/language-spec/select) [[` LOWER `]](/language-spec/functions/string/lower)

* * * 

## Sintaxe {#syntax}

```sql
SELECT SOUNDEX(string) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*string*__  
Uma string.

## Valor(es) retornado(s) {#return-values}
Retorna uma string de quatro caracteres, uma letra seguida de três dígitos.  O resultado é `?000` para `NULL` ou para uma string sem letras ASCII.

* * *

## Exemplos {#examples}

### Comparar nomes pelo som {#compare-names-by-sound}

`Robert` e `Rupert` têm o mesmo código:

```sql
SELECT SOUNDEX('Robert') AS a, SOUNDEX('Rupert') AS b, SOUNDEX('Tymczak') AS c;
```

```
|------|------|------|
|  a   |  b   |  c   |
|------|------|------|
| R163 | R163 | T522 |
|------|------|------|
```

Para obter mais informações, consulte [https://www.sqlite.org/lang_corefunc.html#soundex](https://www.sqlite.org/lang_corefunc.html#soundex)
