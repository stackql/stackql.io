---
title: TIMEDIFF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventário de nuvem
description: "Função TIMEDIFF no StackQL: a diferença entre dois valores de tempo como uma string com sinal de anos, meses, dias e hora."
image: "/img/stackql-featured-image.png"
---
Retorna a diferença entre dois valores de tempo como uma string no formato `(+|-)YYYY-MM-DD HH:MM:SS.SSS`, ou seja, a quantidade de tempo que precisa ser somada ao segundo valor para chegar ao primeiro.

Veja também:  
[[` SELECT `]](/language-spec/select) [[` JULIANDAY `]](/language-spec/functions/datetime/julianday) [[` UNIXEPOCH `]](/language-spec/functions/datetime/unixepoch)

* * * 

## Sintaxe {#syntax}

```sql
SELECT TIMEDIFF(time_value1, time_value2) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*time_value1*__  
O valor de tempo posterior, em qualquer formato aceito pelas funções de data e hora.

__*time_value2*__  
O valor de tempo anterior.

## Valor(es) retornado(s) {#return-values}
Retorna uma string, negativa quando *time_value1* é anterior a *time_value2*.  O resultado é `NULL` para um valor de tempo inválido.

* * *

## Exemplos {#examples}

### Diferenças entre valores de tempo {#differences-between-time-values}

A parte dos meses depende do calendário, então a diferença invertida não tem a mesma magnitude:

```sql
SELECT TIMEDIFF('2024-03-01', '2024-01-15') AS a,
TIMEDIFF('2024-01-15', '2024-03-01') AS b,
TIMEDIFF('2024-01-01 12:00:00', '2024-01-01 09:30:15') AS c;
```

```
|--------------------------|--------------------------|--------------------------|
|            a             |            b             |            c             |
|--------------------------|--------------------------|--------------------------|
| +0000-01-15 00:00:00.000 | -0000-01-17 00:00:00.000 | +0000-00-00 02:29:45.000 |
|--------------------------|--------------------------|--------------------------|
```

### Idade de um recurso {#age-of-a-resource}

A consulta a seguir mostra quanto tempo depois da criação cada repositório de uma organização do GitHub recebeu o último push:

```sql
SELECT name, TIMEDIFF(pushed_at, created_at) AS active_for
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Para obter mais informações, consulte [https://www.sqlite.org/lang_datefunc.html](https://www.sqlite.org/lang_datefunc.html)
