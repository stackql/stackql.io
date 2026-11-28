---
title: GLOB
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventário de nuvem
description: "Função GLOB no StackQL: correspondência de uma string com um padrão de curingas no estilo Unix, diferenciando maiúsculas de minúsculas."
image: "/img/stackql-featured-image.png"
---
Testa se uma string corresponde a um padrão com os curingas de nomes de arquivo do Unix.  A correspondência diferencia maiúsculas de minúsculas: `*` corresponde a qualquer sequência de caracteres, `?` corresponde a um caractere e `[...]` corresponde a um caractere de um conjunto.

Veja também:  
[[` SELECT `]](/language-spec/select) [[` REGEXP_LIKE `]](/language-spec/functions/re/regexp_like) [[` INSTR `]](/language-spec/functions/string/instr)

* * * 

## Sintaxe {#syntax}

```sql
SELECT GLOB(pattern, string) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*pattern*__  
O padrão com curingas.

__*string*__  
A string testada em relação ao padrão.

> A forma de operador `string GLOB pattern` não é aceita pelo analisador sintático do StackQL; use a forma de função.

## Valor(es) retornado(s) {#return-values}
Retorna um valor verdadeiro quando *string* corresponde a *pattern* e, caso contrário, um valor falso: `1` ou `0` em uma consulta sem uma relação de provider, `true` ou `false` quando avaliada sobre linhas de providers.  Use-a como condição em vez de comparar o resultado com um número.

* * *

## Exemplos {#examples}

### Correspondência com diferenciação de maiúsculas e minúsculas {#case-sensitive-matching}

O segundo padrão não corresponde porque `GLOB` diferencia maiúsculas de minúsculas:

```sql
SELECT GLOB('*.io', 'stackql.io') AS a, GLOB('*.IO', 'stackql.io') AS b;
```

```
|---|---|
| a | b |
|---|---|
| 1 | 0 |
|---|---|
```

### Filtrar linhas por um padrão de nome {#filter-rows-by-a-name-pattern}

A consulta a seguir retorna os repositórios de uma organização do GitHub cujos nomes começam com `docusaurus-plugin-`:

```sql
SELECT name
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND GLOB('docusaurus-plugin-*', name);
```

Para obter mais informações, consulte [https://www.sqlite.org/lang_corefunc.html#glob](https://www.sqlite.org/lang_corefunc.html#glob)
