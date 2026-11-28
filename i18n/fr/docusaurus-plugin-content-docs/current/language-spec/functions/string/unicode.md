---
title: UNICODE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaire cloud
description: "Fonction UNICODE dans StackQL : le point de code Unicode du premier caractère d'une chaîne."
image: "/img/stackql-featured-image.png"
---
Renvoie le point de code Unicode numérique du premier caractère d'une chaîne de caractères.

Voir aussi :  
[[` SELECT `]](/language-spec/select) [[` CHAR `]](/language-spec/functions/string/char)

* * * 

## Syntaxe {#syntax}

```sql
SELECT UNICODE(string) FROM <multipartIdentifier>;
```

## Arguments {#arguments}

__*string*__  
Une chaîne.

## Valeur(s) renvoyée(s) {#return-values}
Renvoie un entier.  Le résultat est `NULL` pour `NULL` ou pour une chaîne vide.

* * *

## Exemples {#examples}

### Point de code du premier caractère {#code-point-of-the-first-character}

La requête suivante renvoie les points de code de `S` et de `é` :

```sql
SELECT UNICODE('StackQL') AS a, UNICODE('é') AS b;
```

```
|----|-----|
| a  |  b  |
|----|-----|
| 83 | 233 |
|----|-----|
```

Pour plus d'informations, consultez [https://www.sqlite.org/lang_corefunc.html#unicode](https://www.sqlite.org/lang_corefunc.html#unicode)
