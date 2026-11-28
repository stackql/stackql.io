---
title: CONCAT_WS
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaire cloud
description: "Fonction CONCAT_WS dans StackQL : réunir des valeurs en une seule chaîne avec un séparateur entre elles, en ignorant les valeurs NULL."
image: "/img/stackql-featured-image.png"
---
Concatène ses arguments, à partir du deuxième, en une seule chaîne de caractères, en plaçant le premier argument entre eux comme séparateur.  Les valeurs `NULL` sont ignorées, ainsi que leur séparateur.

Voir aussi :  
[[` SELECT `]](/language-spec/select) [[` CONCAT `]](/language-spec/functions/string/concat) [[ Concaténation ]](/language-spec/functions/string/concatenation)

* * * 

## Syntaxe {#syntax}

```sql
SELECT CONCAT_WS(separator, value [, value ...]) FROM <multipartIdentifier>;
```

## Arguments {#arguments}

__*separator*__  
La chaîne placée entre deux valeurs consécutives.

__*value*__  
Une ou plusieurs expressions.  Les nombres sont convertis en texte.

## Valeur(s) renvoyée(s) {#return-values}
Renvoie une chaîne.  Le résultat est `NULL` si *separator* est `NULL`.

* * *

## Exemples {#examples}

### Réunir des valeurs avec un séparateur {#join-values-with-a-separator}

La valeur `NULL` et son séparateur sont omis :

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

### Construire un chemin à partir de colonnes {#build-a-path-from-columns}

La requête suivante construit un chemin `owner/repository/branch` pour chaque dépôt d'une organisation GitHub :

```sql
SELECT CONCAT_WS('/', 'stackql-labs', name, default_branch) AS repo_path
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Pour plus d'informations, consultez [https://www.sqlite.org/lang_corefunc.html#concat_ws](https://www.sqlite.org/lang_corefunc.html#concat_ws)
