---
title: JSON_ARRAY_INSERT
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventário de nuvem
description: "Função JSON_ARRAY_INSERT no StackQL: inserir valores em um array JSON nas posições indicadas, deslocando os elementos seguintes."
image: "/img/stackql-featured-image.png"
---
Insere um ou mais valores em um array JSON nas posições indicadas.  Os elementos existentes na posição e depois dela se deslocam uma posição para a direita; `$[#]` acrescenta ao final.

Veja também:  
[[` SELECT `]](/language-spec/select) [[` JSON_INSERT `]](/language-spec/functions/json/json_insert) [[` JSON_ARRAY_LENGTH `]](/language-spec/functions/json/json_array_length)

* * * 

## Sintaxe {#syntax}

```sql
SELECT JSON_ARRAY_INSERT(json_array, path, value [, path, value ...]) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*json_array*__  
Um valor JSON que contém o array.

__*path*__  
O caminho JSON da posição de inserção, por exemplo `$[0]`, `$[1]` ou `$[#]` (depois do último elemento).

__*value*__  
O valor inserido nessa posição.

## Valor(es) retornado(s) {#return-values}
Retorna a string JSON modificada.

* * *

## Exemplos {#examples}

### Inserir e acrescentar {#insert-and-append}

A primeira chamada insere na segunda posição, a segunda acrescenta ao final:

```sql
SELECT JSON_ARRAY_INSERT('[1, 2, 3]', '$[1]', 'x') AS a,
JSON_ARRAY_INSERT('[1, 2, 3]', '$[#]', 'end') AS b;
```

```
|---------------|-----------------|
|       a       |        b        |
|---------------|-----------------|
| [1,"x",2,3]   | [1,2,3,"end"]   |
|---------------|-----------------|
```

### Inserir no início de um campo array {#prepend-to-an-array-field}

A consulta a seguir adiciona um valor no início do array `topics` de cada repositório de uma organização do GitHub:

```sql
SELECT name, JSON_ARRAY_INSERT(topics, '$[0]', 'stackql') AS topics
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Para obter mais informações, consulte [https://www.sqlite.org/json1.html#jarrayins](https://www.sqlite.org/json1.html#jarrayins)
