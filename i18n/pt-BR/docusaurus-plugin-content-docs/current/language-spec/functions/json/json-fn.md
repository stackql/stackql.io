---
title: JSON
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventário de nuvem
description: "Função JSON no StackQL: validar um valor JSON e retorná-lo na forma canônica minificada, aceitando entrada JSON5."
image: "/img/stackql-featured-image.png"
---
Verifica se o seu argumento é um JSON válido e o retorna na forma canônica e minificada.  Uma entrada JSON5, como chaves sem aspas, é aceita e convertida em JSON padrão.

Veja também:  
[[` SELECT `]](/language-spec/select) [[` JSON_VALID `]](/language-spec/functions/json/json_valid) [[` JSON_PRETTY `]](/language-spec/functions/json/json_pretty)

* * * 

## Sintaxe {#syntax}

```sql
SELECT JSON(json_value) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*json_value*__  
Uma string JSON ou JSON5.

## Valor(es) retornado(s) {#return-values}
Retorna uma string JSON.  Um argumento que não seja JSON ou JSON5 válido gera um erro; use [`JSON_VALID`](/language-spec/functions/json/json_valid) para testar um valor antes.

* * *

## Exemplos {#examples}

### Minificar um valor JSON {#minify-a-json-value}

Os espaços em branco são removidos:

```sql
SELECT JSON(' { "a" : [1, 2] } ') AS v;
```

```
|-------------|
|      v      |
|-------------|
| {"a":[1,2]} |
|-------------|
```

### Converter JSON5 em JSON {#convert-json5-to-json}

A chave sem aspas aparece entre aspas no resultado:

```sql
SELECT JSON('{a:1}') AS v;
```

```
|---------|
|    v    |
|---------|
| {"a":1} |
|---------|
```

Para obter mais informações, consulte [https://www.sqlite.org/json1.html#jmini](https://www.sqlite.org/json1.html#jmini)
