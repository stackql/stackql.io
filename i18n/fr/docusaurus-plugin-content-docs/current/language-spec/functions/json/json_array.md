---
title: JSON_ARRAY
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaire cloud
description: "Fonction JSON_ARRAY dans StackQL : construire un tableau JSON à partir d'une liste de valeurs."
image: "/img/stackql-featured-image.png"
---
Renvoie un tableau JSON dont les éléments sont ses arguments.  Les chaînes de caractères deviennent des chaînes JSON, les nombres des nombres JSON et `NULL` le `null` JSON ; une valeur JSON produite par une autre fonction JSON est intégrée en tant que JSON plutôt qu'en tant que chaîne.

Voir aussi :  
[[` SELECT `]](/language-spec/select) [[` JSON_OBJECT `]](/language-spec/functions/json/json_object) [[` JSON_GROUP_ARRAY `]](/language-spec/functions/json/json_group_array)

* * * 

## Syntaxe {#syntax}

```sql
SELECT JSON_ARRAY([value, ...]) FROM <multipartIdentifier>;
```

## Arguments {#arguments}

__*value*__  
Zéro ou plusieurs valeurs.

## Valeur(s) renvoyée(s) {#return-values}
Renvoie un tableau JSON sous forme de chaîne.

* * *

## Exemples {#examples}

### Construire un tableau à partir de littéraux {#build-an-array-from-literals}

Le dernier élément est intégré en tant que tableau, car il provient de la fonction `JSON` :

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

### Construire un tableau à partir de colonnes {#build-an-array-from-columns}

La requête suivante renvoie, sous la forme d'un seul tableau, le nom, le nombre d'étoiles et le nombre de forks de chaque dépôt d'une organisation GitHub :

```sql
SELECT name, JSON_ARRAY(name, stargazers_count, forks_count) AS stats
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Pour plus d'informations, consultez [https://www.sqlite.org/json1.html#jarray](https://www.sqlite.org/json1.html#jarray)
