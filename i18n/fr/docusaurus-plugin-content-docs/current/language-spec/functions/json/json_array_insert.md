---
title: JSON_ARRAY_INSERT
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaire cloud
description: "Fonction JSON_ARRAY_INSERT dans StackQL : insérer des valeurs dans un tableau JSON à des positions données, en décalant les éléments suivants."
image: "/img/stackql-featured-image.png"
---
Insère une ou plusieurs valeurs dans un tableau JSON aux positions indiquées.  Les éléments existants situés à une position et après celle-ci sont décalés d'un rang vers la droite ; `$[#]` ajoute à la fin.

Voir aussi :  
[[` SELECT `]](/language-spec/select) [[` JSON_INSERT `]](/language-spec/functions/json/json_insert) [[` JSON_ARRAY_LENGTH `]](/language-spec/functions/json/json_array_length)

* * * 

## Syntaxe {#syntax}

```sql
SELECT JSON_ARRAY_INSERT(json_array, path, value [, path, value ...]) FROM <multipartIdentifier>;
```

## Arguments {#arguments}

__*json_array*__  
Une valeur JSON contenant le tableau.

__*path*__  
Le chemin JSON de la position d'insertion, par exemple `$[0]`, `$[1]` ou `$[#]` (après le dernier élément).

__*value*__  
La valeur insérée à cette position.

## Valeur(s) renvoyée(s) {#return-values}
Renvoie la chaîne JSON modifiée.

* * *

## Exemples {#examples}

### Insérer et ajouter à la fin {#insert-and-append}

Le premier appel insère à la deuxième position, le second ajoute à la fin :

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

### Ajouter au début d'un champ tableau {#prepend-to-an-array-field}

La requête suivante ajoute une valeur au début du tableau `topics` de chaque dépôt d'une organisation GitHub :

```sql
SELECT name, JSON_ARRAY_INSERT(topics, '$[0]', 'stackql') AS topics
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Pour plus d'informations, consultez [https://www.sqlite.org/json1.html#jarrayins](https://www.sqlite.org/json1.html#jarrayins)
