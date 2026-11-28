---
title: UNIXEPOCH
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventário de nuvem
description: "Função UNIXEPOCH no StackQL: converter um valor de tempo, com modificadores opcionais, em segundos desde 1970-01-01 00:00:00 UTC."
image: "/img/stackql-featured-image.png"
---
Retorna um valor de tempo como o número de segundos desde 1970-01-01 00:00:00 UTC (um carimbo de data/hora Unix), depois de aplicar os modificadores informados.

Veja também:  
[[` SELECT `]](/language-spec/select) [[` DATETIME `]](/language-spec/functions/datetime/datetime-fn) [[` TIMEDIFF `]](/language-spec/functions/datetime/timediff)

* * * 

## Sintaxe {#syntax}

```sql
SELECT UNIXEPOCH(time_value [, modifier ...]) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*time_value*__  
Um valor de tempo em qualquer formato aceito pelas funções de data e hora, como `2024-01-01 00:00:00`, um carimbo de data/hora ISO 8601 como `2024-01-01T00:00:00Z`, ou `now`.

__*modifier*__  
[Modificadores de data](/language-spec/functions/datetime/date_modifiers) opcionais, como `+1 day` ou `-365 days`.  O modificador `subsec` mantém as frações de segundo.

## Valor(es) retornado(s) {#return-values}
Retorna um inteiro, ou um número de ponto flutuante com `subsec`.  O resultado é `NULL` para um valor de tempo inválido.

* * *

## Exemplos {#examples}

### Converter valores de tempo {#convert-time-values}

Os dois primeiros valores são o mesmo instante em dois formatos; o terceiro soma um dia:

```sql
SELECT UNIXEPOCH('2024-01-01 00:00:00') AS a,
UNIXEPOCH('2024-01-01T00:00:00Z') AS b,
UNIXEPOCH('2024-01-01', '+1 day') AS c;
```

```
|------------|------------|------------|
|     a      |     b      |     c      |
|------------|------------|------------|
| 1704067200 | 1704067200 | 1704153600 |
|------------|------------|------------|
```

### Filtrar linhas por idade {#filter-rows-by-age}

A consulta a seguir retorna os repositórios de uma organização do GitHub que receberam um push no último ano:

```sql
SELECT name
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND UNIXEPOCH(pushed_at) > UNIXEPOCH('now', '-365 days');
```

Para obter mais informações, consulte [https://www.sqlite.org/lang_datefunc.html](https://www.sqlite.org/lang_datefunc.html)
