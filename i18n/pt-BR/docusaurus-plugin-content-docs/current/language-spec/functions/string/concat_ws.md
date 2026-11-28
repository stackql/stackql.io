---
title: CONCAT_WS
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventário de nuvem
description: "Função CONCAT_WS no StackQL: juntar valores em uma única string com um separador entre eles, ignorando os valores NULL."
image: "/img/stackql-featured-image.png"
---
Concatena os argumentos posteriores ao primeiro em uma única string, com o primeiro argumento colocado entre eles como separador.  Valores `NULL` são ignorados, junto com o seu separador.

Veja também:  
[[` SELECT `]](/language-spec/select) [[` CONCAT `]](/language-spec/functions/string/concat) [[ Concatenação ]](/language-spec/functions/string/concatenation)

* * * 

## Sintaxe {#syntax}

```sql
SELECT CONCAT_WS(separator, value [, value ...]) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*separator*__  
A string colocada entre valores consecutivos.

__*value*__  
Uma ou mais expressões.  Números são convertidos em texto.

## Valor(es) retornado(s) {#return-values}
Retorna uma string.  O resultado é `NULL` se *separator* for `NULL`.

* * *

## Exemplos {#examples}

### Juntar valores com um separador {#join-values-with-a-separator}

O valor `NULL` e o seu separador ficam de fora:

```sql
SELECT CONCAT_WS('-', 'a', 'b', NULL, 'c') AS v;
```

```
|-------|
|   v   |
|-------|
| a-b-c |
|-------|
```

### Criar um caminho a partir de colunas {#build-a-path-from-columns}

A consulta a seguir cria um caminho `owner/repository/branch` para cada repositório de uma organização do GitHub:

```sql
SELECT CONCAT_WS('/', 'stackql-labs', name, default_branch) AS repo_path
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Para obter mais informações, consulte [https://www.sqlite.org/lang_corefunc.html#concat_ws](https://www.sqlite.org/lang_corefunc.html#concat_ws)
