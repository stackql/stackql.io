---
title: GLOB
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaire cloud
description: "Fonction GLOB dans StackQL : correspondance, sensible à la casse, d'une chaîne avec un motif à caractères génériques de style Unix."
image: "/img/stackql-featured-image.png"
---
Teste si une chaîne de caractères correspond à un motif utilisant les caractères génériques des noms de fichiers Unix.  La correspondance est sensible à la casse : `*` correspond à n'importe quelle séquence de caractères, `?` à un seul caractère et `[...]` à un caractère d'un ensemble.

Voir aussi :  
[[` SELECT `]](/language-spec/select) [[` REGEXP_LIKE `]](/language-spec/functions/re/regexp_like) [[` INSTR `]](/language-spec/functions/string/instr)

* * * 

## Syntaxe {#syntax}

```sql
SELECT GLOB(pattern, string) FROM <multipartIdentifier>;
```

## Arguments {#arguments}

__*pattern*__  
Le motif à caractères génériques.

__*string*__  
La chaîne comparée au motif.

> La forme opérateur `string GLOB pattern` n'est pas acceptée par l'analyseur syntaxique de StackQL ; utilisez la forme fonction.

## Valeur(s) renvoyée(s) {#return-values}
Renvoie une valeur vraie lorsque *string* correspond à *pattern*, sinon une valeur fausse : `1` ou `0` dans une requête sans relation de provider, `true` ou `false` lorsque la fonction est évaluée sur des lignes de provider.  Utilisez-la comme condition plutôt que de comparer le résultat à un nombre.

* * *

## Exemples {#examples}

### Correspondance sensible à la casse {#case-sensitive-matching}

Le second motif ne correspond pas, car `GLOB` tient compte de la casse :

```sql
SELECT GLOB('*.io', 'stackql.io') AS a, GLOB('*.IO', 'stackql.io') AS b;
```

```
|---|---|
| a | b |
|---|---|
| 1 | 0 |
|---|---|
```

### Filtrer des lignes selon un motif de nom {#filter-rows-by-a-name-pattern}

La requête suivante renvoie les dépôts d'une organisation GitHub dont le nom commence par `docusaurus-plugin-` :

```sql
SELECT name
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND GLOB('docusaurus-plugin-*', name);
```

Pour plus d'informations, consultez [https://www.sqlite.org/lang_corefunc.html#glob](https://www.sqlite.org/lang_corefunc.html#glob)
