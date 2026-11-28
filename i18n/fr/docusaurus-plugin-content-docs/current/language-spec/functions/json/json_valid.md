---
title: JSON_VALID
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaire cloud
description: "Fonctions JSON_VALID et JSON_ERROR_POSITION dans StackQL : tester si une valeur est du JSON valide et localiser la première erreur de syntaxe."
image: "/img/stackql-featured-image.png"
---
Teste si une chaîne de caractères est du JSON bien formé.  `JSON_ERROR_POSITION` renvoie à la place la position de la première erreur de syntaxe.

Voir aussi :  
[[` SELECT `]](/language-spec/select) [[` JSON `]](/language-spec/functions/json/json-fn) [[` JSON_TYPE `]](/language-spec/functions/json/json_type)

* * * 

## Syntaxe {#syntax}

```sql
SELECT JSON_VALID(value) FROM <multipartIdentifier>;
SELECT JSON_ERROR_POSITION(value) FROM <multipartIdentifier>;
```

## Arguments {#arguments}

__*value*__  
La chaîne à tester.

## Valeur(s) renvoyée(s) {#return-values}
`JSON_VALID` renvoie `1` pour du JSON bien formé (RFC 8259) et `0` dans le cas contraire, y compris pour du JSON5 comme des clés sans guillemets ; le résultat est `NULL` pour `NULL`.  `JSON_ERROR_POSITION` renvoie `0` pour du JSON valide, sinon la position, numérotée à partir de 1, du caractère de la première erreur.

* * *

## Exemples {#examples}

### Tester des valeurs {#test-values}

La deuxième valeur a une clé sans guillemets ; ce n'est donc pas du JSON valide :

```sql
SELECT JSON_VALID('{"a": 1}') AS a, JSON_VALID('{a: 1}') AS b, JSON_VALID(NULL) AS c;
```

```
|---|---|------|
| a | b |  c   |
|---|---|------|
| 1 | 0 | null |
|---|---|------|
```

### Localiser une erreur de syntaxe {#locate-a-syntax-error}

Il manque une valeur après les deux-points dans la deuxième valeur :

```sql
SELECT JSON_ERROR_POSITION('{"a": 1}') AS a, JSON_ERROR_POSITION('{"a": }') AS b;
```

```
|---|---|
| a | b |
|---|---|
| 0 | 6 |
|---|---|
```

Pour plus d'informations, consultez [https://www.sqlite.org/json1.html#jvalid](https://www.sqlite.org/json1.html#jvalid)
