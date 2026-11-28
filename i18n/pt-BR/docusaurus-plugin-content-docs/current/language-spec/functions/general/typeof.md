---
title: TYPEOF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventário de nuvem
description: "Função TYPEOF no StackQL: o tipo de armazenamento de um valor, que é null, integer, real, text ou blob."
image: "/img/stackql-featured-image.png"
---
Retorna o tipo de armazenamento de um valor: `null`, `integer`, `real`, `text` ou `blob`.  Campos de objeto e de array das respostas dos providers são armazenados como texto JSON, então retornam `text`.

Veja também:  
[[` SELECT `]](/language-spec/select) [[ Tipos de dados ]](/language-spec/data-types) [[` JSON_TYPE `]](/language-spec/functions/json/json_type)

* * * 

## Sintaxe {#syntax}

```sql
SELECT TYPEOF(expression) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*expression*__  
Qualquer expressão.

## Valor(es) retornado(s) {#return-values}
Retorna uma string.

* * *

## Exemplos {#examples}

### Tipos de valores literais {#types-of-literal-values}

Cada literal retorna o seu próprio tipo:

```sql
SELECT TYPEOF(42) AS i, TYPEOF(4.2) AS r, TYPEOF('42') AS t, TYPEOF(NULL) AS n, TYPEOF(x'00') AS b;
```

```
|------|---------|------|------|------|
|  b   |    i    |  n   |  r   |  t   |
|------|---------|------|------|------|
| blob | integer | null | real | text |
|------|---------|------|------|------|
```

### Tipos de campos de providers {#types-of-provider-fields}

A consulta a seguir mostra os tipos de um campo inteiro, de um campo array e de um campo objeto que às vezes está ausente nas linhas de repositórios do GitHub:

```sql
SELECT name,
TYPEOF(stargazers_count) AS stars_type,
TYPEOF(topics) AS topics_type,
TYPEOF(license) AS license_type
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Para obter mais informações, consulte [https://www.sqlite.org/lang_corefunc.html#typeof](https://www.sqlite.org/lang_corefunc.html#typeof)
