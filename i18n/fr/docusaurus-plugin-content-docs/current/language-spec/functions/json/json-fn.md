---
title: JSON
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaire cloud
description: "Fonction JSON dans StackQL : valider une valeur JSON et la renvoyer sous forme canonique minifiée, en acceptant une entrée JSON5."
image: "/img/stackql-featured-image.png"
---
Vérifie que son argument est du JSON valide et le renvoie sous forme canonique et minifiée.  Une entrée JSON5, comme des clés sans guillemets, est acceptée et convertie en JSON standard.

Voir aussi :  
[[` SELECT `]](/language-spec/select) [[` JSON_VALID `]](/language-spec/functions/json/json_valid) [[` JSON_PRETTY `]](/language-spec/functions/json/json_pretty)

* * * 

## Syntaxe {#syntax}

```sql
SELECT JSON(json_value) FROM <multipartIdentifier>;
```

## Arguments {#arguments}

__*json_value*__  
Une chaîne de caractères JSON ou JSON5.

## Valeur(s) renvoyée(s) {#return-values}
Renvoie une chaîne JSON.  Un argument qui n'est pas du JSON ou du JSON5 valide lève une erreur ; utilisez [`JSON_VALID`](/language-spec/functions/json/json_valid) pour tester une valeur au préalable.

* * *

## Exemples {#examples}

### Minifier une valeur JSON {#minify-a-json-value}

Les espaces blancs sont supprimés :

```sql
SELECT JSON(' { "a" : [1, 2] } ') AS v;
```

```
|-------------|
|      v      |
|-------------|
| {"a":[1,2]} |
|-------------|
```

### Convertir du JSON5 en JSON {#convert-json5-to-json}

La clé sans guillemets est mise entre guillemets dans le résultat :

```sql
SELECT JSON('{a:1}') AS v;
```

```
|---------|
|    v    |
|---------|
| {"a":1} |
|---------|
```

Pour plus d'informations, consultez [https://www.sqlite.org/json1.html#jmini](https://www.sqlite.org/json1.html#jmini)
