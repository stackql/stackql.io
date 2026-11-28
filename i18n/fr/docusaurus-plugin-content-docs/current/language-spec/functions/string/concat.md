---
title: CONCAT
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaire cloud
description: "Fonction CONCAT dans StackQL : réunir un nombre quelconque de valeurs en une seule chaîne, en ignorant les arguments NULL."
image: "/img/stackql-featured-image.png"
---
Concatène ses arguments en une seule chaîne de caractères.  Les arguments `NULL` sont ignorés, contrairement à l'[opérateur `||`](/language-spec/functions/string/concatenation), qui renvoie `NULL` lorsque l'un des opérandes est `NULL`.

Voir aussi :  
[[` SELECT `]](/language-spec/select) [[` CONCAT_WS `]](/language-spec/functions/string/concat_ws) [[ Concaténation ]](/language-spec/functions/string/concatenation)

* * * 

## Syntaxe {#syntax}

```sql
SELECT CONCAT(value [, value ...]) FROM <multipartIdentifier>;
```

## Arguments {#arguments}

__*value*__  
Une ou plusieurs expressions.  Les nombres sont convertis en texte.

## Valeur(s) renvoyée(s) {#return-values}
Renvoie une chaîne.  Si tous les arguments sont `NULL`, le résultat est une chaîne vide.

* * *

## Exemples {#examples}

### Ignorer les valeurs NULL {#skip-null-values}

L'argument `NULL` n'apporte rien au résultat :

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

### Construire un libellé à partir de colonnes {#build-a-label-from-columns}

La requête suivante associe à chaque dépôt d'une organisation GitHub un libellé indiquant son langage principal :

```sql
SELECT name, CONCAT(name, ' (', language, ')') AS label
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Pour plus d'informations, consultez [https://www.sqlite.org/lang_corefunc.html#concat](https://www.sqlite.org/lang_corefunc.html#concat)
