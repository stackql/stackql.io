---
title: JSON_PRETTY
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaire cloud
description: "Fonction JSON_PRETTY dans StackQL : mettre en forme une valeur JSON sur plusieurs lignes, avec indentation, pour la lecture."
image: "/img/stackql-featured-image.png"
---
Renvoie une valeur JSON mise en forme sur plusieurs lignes avec indentation, pour lire les champs imbriqués des providers.

Voir aussi :  
[[` SELECT `]](/language-spec/select) [[` JSON `]](/language-spec/functions/json/json-fn) [[` JSON_EXTRACT `]](/language-spec/functions/json/json_extract)

* * * 

## Syntaxe {#syntax}

```sql
SELECT JSON_PRETTY(json_value [, indent]) FROM <multipartIdentifier>;
```

## Arguments {#arguments}

__*json_value*__  
Une chaîne de caractères JSON.

__*indent*__  
Facultatif.  La chaîne utilisée pour chaque niveau d'indentation.  Quatre espaces si l'argument est omis.

## Valeur(s) renvoyée(s) {#return-values}
Renvoie une chaîne JSON.  Un argument qui n'est pas du JSON valide lève une erreur.

* * *

## Exemples {#examples}

### Indenter avec deux espaces {#indent-with-two-spaces}

Le second argument définit l'indentation :

```sql
SELECT JSON_PRETTY('{"a":[1,2]}', '  ') AS v;
```

```
{
  "a": [
    1,
    2
  ]
}
```

### Lire un champ imbriqué de provider {#read-a-nested-provider-field}

La requête suivante met en forme l'objet `license` d'un dépôt d'une organisation GitHub :

```sql
SELECT name, JSON_PRETTY(license) AS license
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND license IS NOT NULL
LIMIT 1;
```

Pour plus d'informations, consultez [https://www.sqlite.org/json1.html#jpretty](https://www.sqlite.org/json1.html#jpretty)
