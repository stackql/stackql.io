---
title: OCTET_LENGTH
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaire cloud
description: "Fonction OCTET_LENGTH dans StackQL : le nombre d'octets de l'encodage UTF-8 d'une chaîne."
image: "/img/stackql-featured-image.png"
---
Renvoie le nombre d'octets de l'encodage d'une chaîne de caractères, là où [`LENGTH`](/language-spec/functions/string/length) compte les caractères.

Voir aussi :  
[[` SELECT `]](/language-spec/select) [[` LENGTH `]](/language-spec/functions/string/length)

* * * 

## Syntaxe {#syntax}

```sql
SELECT OCTET_LENGTH(string) FROM <multipartIdentifier>;
```

## Arguments {#arguments}

__*string*__  
Une chaîne ou un BLOB.  Un nombre est mesuré sous sa forme texte.

## Valeur(s) renvoyée(s) {#return-values}
Renvoie un entier.  Le résultat est `NULL` si *string* est `NULL`.

* * *

## Exemples {#examples}

### Caractères et octets {#characters-and-bytes}

Le caractère accentué occupe deux octets en UTF-8 :

```sql
SELECT LENGTH('héllo') AS chars, OCTET_LENGTH('héllo') AS bytes;
```

```
|-------|-------|
| bytes | chars |
|-------|-------|
| 6     | 5     |
|-------|-------|
```

Pour plus d'informations, consultez [https://www.sqlite.org/lang_corefunc.html#octet_length](https://www.sqlite.org/lang_corefunc.html#octet_length)
