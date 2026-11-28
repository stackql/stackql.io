---
title: EXP
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaire cloud
description: "Fonction EXP dans StackQL : e (le nombre d'Euler) élevé à la puissance d'un argument numérique."
image: "/img/stackql-featured-image.png"
---
Renvoie *e* (le nombre d'Euler, environ 2.71828) élevé à la puissance d'un argument numérique.

Voir aussi :  
[[` SELECT `]](/language-spec/select) [[` LN `]](/language-spec/functions/math/logarithmic/ln) [[` POW `]](/language-spec/functions/math/pow)

* * * 

## Syntaxe {#syntax}

```sql
SELECT EXP(numeric_expression) FROM <multipartIdentifier>;
```

## Arguments {#arguments}

__*numeric_expression*__  
Une expression de la catégorie des types de données numériques exacts ou approchés.

## Valeur(s) renvoyée(s) {#return-values}
Renvoie un nombre à virgule flottante.  Le résultat est `NULL` si *numeric_expression* est `NULL`.

* * *

## Exemples {#examples}

### Valeurs exponentielles {#exponential-values}

La requête suivante renvoie *e*, *e* à la puissance 0 et *e* à la puissance -1 :

```sql
SELECT EXP(1) AS e, EXP(0) AS one, EXP(-1) AS inverse_e;
```

```
|-------------------|---------------------|-----|
|         e         |      inverse_e      | one |
|-------------------|---------------------|-----|
| 2.718281828459045 | 0.36787944117144233 | 1   |
|-------------------|---------------------|-----|
```

Pour plus d'informations, consultez [https://www.sqlite.org/lang_mathfunc.html#exp](https://www.sqlite.org/lang_mathfunc.html#exp)
