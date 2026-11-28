---
title: JSON_QUOTE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventário de nuvem
description: "Função JSON_QUOTE no StackQL: converter um valor SQL em sua representação JSON, colocando as strings entre aspas e com escape."
image: "/img/stackql-featured-image.png"
---
Converte um valor SQL em sua representação JSON: uma string é colocada entre aspas duplas, com escape dos caracteres especiais, um número é retornado como número JSON e `NULL` como `null` JSON.

Veja também:  
[[` SELECT `]](/language-spec/select) [[` QUOTE `]](/language-spec/functions/string/quote) [[` JSON_OBJECT `]](/language-spec/functions/json/json_object)

* * * 

## Sintaxe {#syntax}

```sql
SELECT JSON_QUOTE(value) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*value*__  
Uma string, um número ou `NULL`.

## Valor(es) retornado(s) {#return-values}
Retorna um valor JSON como string.

* * *

## Exemplos {#examples}

### Colocar valores entre aspas como JSON {#quote-values-as-json}

As aspas duplas internas recebem escape:

```sql
SELECT JSON_QUOTE('say "hi"') AS a, JSON_QUOTE(3.5) AS b, JSON_QUOTE(NULL) AS c;
```

```
|--------------|-----|------|
|      a       |  b  |  c   |
|--------------|-----|------|
| "say \"hi\"" | 3.5 | null |
|--------------|-----|------|
```

Para obter mais informações, consulte [https://www.sqlite.org/json1.html#jquote](https://www.sqlite.org/json1.html#jquote)
