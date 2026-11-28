---
title: TYPEOF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaire cloud
description: "Fonction TYPEOF dans StackQL : le type de stockage d'une valeur, parmi null, integer, real, text ou blob."
image: "/img/stackql-featured-image.png"
---
Renvoie le type de stockage d'une valeur : `null`, `integer`, `real`, `text` ou `blob`.  Les champs objet et tableau des réponses des providers sont stockés sous forme de texte JSON, si bien qu'ils indiquent `text`.

Voir aussi :  
[[` SELECT `]](/language-spec/select) [[ Types de données ]](/language-spec/data-types) [[` JSON_TYPE `]](/language-spec/functions/json/json_type)

* * * 

## Syntaxe {#syntax}

```sql
SELECT TYPEOF(expression) FROM <multipartIdentifier>;
```

## Arguments {#arguments}

__*expression*__  
N'importe quelle expression.

## Valeur(s) renvoyée(s) {#return-values}
Renvoie une chaîne de caractères.

* * *

## Exemples {#examples}

### Types des valeurs littérales {#types-of-literal-values}

Chaque littéral indique son propre type :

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

### Types des champs de provider {#types-of-provider-fields}

La requête suivante montre les types d'un champ entier, d'un champ tableau et d'un champ objet parfois absent dans les lignes de dépôts GitHub :

```sql
SELECT name,
TYPEOF(stargazers_count) AS stars_type,
TYPEOF(topics) AS topics_type,
TYPEOF(license) AS license_type
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Pour plus d'informations, consultez [https://www.sqlite.org/lang_corefunc.html#typeof](https://www.sqlite.org/lang_corefunc.html#typeof)
