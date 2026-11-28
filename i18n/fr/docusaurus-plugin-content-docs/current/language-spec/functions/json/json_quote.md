---
title: JSON_QUOTE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaire cloud
description: "Fonction JSON_QUOTE dans StackQL : convertir une valeur SQL en sa représentation JSON, en mettant les chaînes entre guillemets et en les échappant."
image: "/img/stackql-featured-image.png"
---
Convertit une valeur SQL en sa représentation JSON : une chaîne de caractères est placée entre guillemets doubles avec ses caractères spéciaux échappés, un nombre est renvoyé sous forme de nombre JSON, et `NULL` sous forme de `null` JSON.

Voir aussi :  
[[` SELECT `]](/language-spec/select) [[` QUOTE `]](/language-spec/functions/string/quote) [[` JSON_OBJECT `]](/language-spec/functions/json/json_object)

* * * 

## Syntaxe {#syntax}

```sql
SELECT JSON_QUOTE(value) FROM <multipartIdentifier>;
```

## Arguments {#arguments}

__*value*__  
Une chaîne, un nombre ou `NULL`.

## Valeur(s) renvoyée(s) {#return-values}
Renvoie une valeur JSON sous forme de chaîne.

* * *

## Exemples {#examples}

### Convertir des valeurs en JSON {#quote-values-as-json}

Les guillemets doubles imbriqués sont échappés :

```sql
SELECT JSON_QUOTE('say "hi"') AS a, JSON_QUOTE(3.5) AS b, JSON_QUOTE(NULL) AS c;
```

```
|--------------|-----|------|
|      a       |  b  |  c   |
|--------------|-----|------|
| "say \"hi\"" | 3.5 | null |
|--------------|-----|------|
```

Pour plus d'informations, consultez [https://www.sqlite.org/json1.html#jquote](https://www.sqlite.org/json1.html#jquote)
