---
title: PRINTF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventário de nuvem
description: "Função PRINTF no StackQL: formatar valores em uma string com uma string de formato no estilo do printf da linguagem C."
image: "/img/stackql-featured-image.png"
---
Formata os seus argumentos em uma string de acordo com uma string de formato no estilo do `printf` da linguagem C.

Veja também:  
[[` SELECT `]](/language-spec/select) [[` CONCAT `]](/language-spec/functions/string/concat)

* * * 

## Sintaxe {#syntax}

```sql
SELECT PRINTF(format [, value ...]) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*format*__  
Uma string de formato.  As conversões incluem `%d` (inteiro), `%f` (ponto flutuante, por exemplo `%.2f`), `%s` (string), `%x` (hexadecimal), `%q` (string entre aspas no estilo SQL) e `%%` (um sinal de porcentagem literal), com flags, largura e precisão opcionais, como `%-30s` ou `%08d`.

__*value*__  
Os valores substituídos nas conversões, em ordem.

> O StackQL aceita apenas `PRINTF`; o alias `FORMAT`, que o SQLite também oferece, não é aceito pelo analisador sintático do StackQL.

## Valor(es) retornado(s) {#return-values}
Retorna uma string.

* * *

## Exemplos {#examples}

### Formatar números {#format-numbers}

A consulta a seguir arredonda para duas casas decimais com um sinal de porcentagem literal, preenche um inteiro com zeros e exibe um número em hexadecimal:

```sql
SELECT PRINTF('%.2f%%', 12.3456) AS pct, PRINTF('%08d', 42) AS padded, PRINTF('%x', 255) AS hex;
```

```
|-----|----------|--------|
| hex |  padded  |  pct   |
|-----|----------|--------|
| ff  | 00000042 | 12.35% |
|-----|----------|--------|
```

### Alinhar colunas em um relatório de texto {#align-columns-in-a-text-report}

A consulta a seguir preenche os nomes dos repositórios até uma largura fixa e alinha à direita os seus números de estrelas:

```sql
SELECT PRINTF('%-35s %5d stars', name, stargazers_count) AS line
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Para obter mais informações, consulte [https://www.sqlite.org/printf.html](https://www.sqlite.org/printf.html)
