---
title: SOUNDEX
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaire cloud
description: "Fonction SOUNDEX dans StackQL : le code Soundex à quatre caractères d'une chaîne, pour rapprocher des noms qui se prononcent de la même façon."
image: "/img/stackql-featured-image.png"
---
Renvoie le code Soundex à quatre caractères d'une chaîne de caractères, afin de pouvoir rapprocher des noms qui se prononcent de la même façon en anglais, comme `Robert` et `Rupert`.

Voir aussi :  
[[` SELECT `]](/language-spec/select) [[` LOWER `]](/language-spec/functions/string/lower)

* * * 

## Syntaxe {#syntax}

```sql
SELECT SOUNDEX(string) FROM <multipartIdentifier>;
```

## Arguments {#arguments}

__*string*__  
Une chaîne.

## Valeur(s) renvoyée(s) {#return-values}
Renvoie une chaîne de quatre caractères : une lettre suivie de trois chiffres.  Le résultat est `?000` pour `NULL` ou pour une chaîne sans lettre ASCII.

* * *

## Exemples {#examples}

### Comparer des noms selon leur prononciation {#compare-names-by-sound}

`Robert` et `Rupert` ont le même code :

```sql
SELECT SOUNDEX('Robert') AS a, SOUNDEX('Rupert') AS b, SOUNDEX('Tymczak') AS c;
```

```
|------|------|------|
|  a   |  b   |  c   |
|------|------|------|
| R163 | R163 | T522 |
|------|------|------|
```

Pour plus d'informations, consultez [https://www.sqlite.org/lang_corefunc.html#soundex](https://www.sqlite.org/lang_corefunc.html#soundex)
