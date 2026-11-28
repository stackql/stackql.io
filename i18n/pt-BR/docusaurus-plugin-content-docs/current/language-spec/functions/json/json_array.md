---
title: JSON_ARRAY
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventário de nuvem
description: "Função JSON_ARRAY no StackQL: criar um array JSON a partir de uma lista de valores."
image: "/img/stackql-featured-image.png"
---
Retorna um array JSON cujos elementos são os seus argumentos.  Strings se tornam strings JSON, números se tornam números JSON e `NULL` se torna o `null` JSON; um valor JSON produzido por outra função JSON é incorporado como JSON, e não como string.

Veja também:  
[[` SELECT `]](/language-spec/select) [[` JSON_OBJECT `]](/language-spec/functions/json/json_object) [[` JSON_GROUP_ARRAY `]](/language-spec/functions/json/json_group_array)

* * * 

## Sintaxe {#syntax}

```sql
SELECT JSON_ARRAY([value, ...]) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*value*__  
Zero ou mais valores.

## Valor(es) retornado(s) {#return-values}
Retorna uma string com um array JSON.

* * *

## Exemplos {#examples}

### Criar um array a partir de literais {#build-an-array-from-literals}

O último elemento é incorporado como array porque vem da função `JSON`:

```sql
SELECT JSON_ARRAY(1, 2.5, 'three', NULL, JSON('[4]')) AS v;
```

```
|----------------------------|
|             v              |
|----------------------------|
| [1,2.5,"three",null,[4]]   |
|----------------------------|
```

### Criar um array a partir de colunas {#build-an-array-from-columns}

A consulta a seguir retorna o nome, o número de estrelas e o número de forks de cada repositório de uma organização do GitHub como um único array:

```sql
SELECT name, JSON_ARRAY(name, stargazers_count, forks_count) AS stats
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Para obter mais informações, consulte [https://www.sqlite.org/json1.html#jarray](https://www.sqlite.org/json1.html#jarray)
