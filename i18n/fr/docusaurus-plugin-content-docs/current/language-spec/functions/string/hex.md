---
title: HEX
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaire cloud
description: "Fonction HEX dans StackQL : la représentation hexadécimale en majuscules des octets d'une valeur."
image: "/img/stackql-featured-image.png"
---
Renvoie les octets d'une valeur sous forme de chaîne de caractères hexadécimale en majuscules.  Un nombre est d'abord converti sous sa forme texte, si bien que `HEX(255)` encode les caractères `255`, et non l'entier.

Voir aussi :  
[[` SELECT `]](/language-spec/select) [[` PRINTF `]](/language-spec/functions/string/printf) [[ MD5 ]](/language-spec/functions/hash/md5)

* * * 

## Syntaxe {#syntax}

```sql
SELECT HEX(value) FROM <multipartIdentifier>;
```

## Arguments {#arguments}

__*value*__  
Une chaîne, un nombre ou un BLOB.

## Valeur(s) renvoyée(s) {#return-values}
Renvoie une chaîne.  `HEX(NULL)` renvoie une chaîne vide.

* * *

## Exemples {#examples}

### Encoder des valeurs en hexadécimal {#encode-values-as-hexadecimal}

La requête suivante encode une chaîne et un nombre :

```sql
SELECT HEX('stackql') AS h, HEX(255) AS n;
```

```
|----------------|--------|
|       h        |   n    |
|----------------|--------|
| 737461636B716C | 323535 |
|----------------|--------|
```

Pour plus d'informations, consultez [https://www.sqlite.org/lang_corefunc.html#hex](https://www.sqlite.org/lang_corefunc.html#hex)
