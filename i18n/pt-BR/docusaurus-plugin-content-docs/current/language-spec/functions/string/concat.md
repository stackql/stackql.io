---
title: CONCAT
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventário de nuvem
description: "Função CONCAT no StackQL: juntar qualquer número de valores em uma única string, ignorando os argumentos NULL."
image: "/img/stackql-featured-image.png"
---
Concatena os seus argumentos em uma única string.  Argumentos `NULL` são ignorados, ao contrário do [operador `||`](/language-spec/functions/string/concatenation), que retorna `NULL` quando qualquer um dos operandos é `NULL`.

Veja também:  
[[` SELECT `]](/language-spec/select) [[` CONCAT_WS `]](/language-spec/functions/string/concat_ws) [[ Concatenação ]](/language-spec/functions/string/concatenation)

* * * 

## Sintaxe {#syntax}

```sql
SELECT CONCAT(value [, value ...]) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*value*__  
Uma ou mais expressões.  Números são convertidos em texto.

## Valor(es) retornado(s) {#return-values}
Retorna uma string.  Se todos os argumentos forem `NULL`, o resultado será uma string vazia.

* * *

## Exemplos {#examples}

### Ignorar valores NULL {#skip-null-values}

O argumento `NULL` não contribui com nada para o resultado:

```sql
SELECT CONCAT('stackql', '-', NULL, 'labs') AS v;
```

```
|--------------|
|      v       |
|--------------|
| stackql-labs |
|--------------|
```

### Criar um rótulo a partir de colunas {#build-a-label-from-columns}

A consulta a seguir rotula cada repositório de uma organização do GitHub com a sua linguagem principal:

```sql
SELECT name, CONCAT(name, ' (', language, ')') AS label
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Para obter mais informações, consulte [https://www.sqlite.org/lang_corefunc.html#concat](https://www.sqlite.org/lang_corefunc.html#concat)
