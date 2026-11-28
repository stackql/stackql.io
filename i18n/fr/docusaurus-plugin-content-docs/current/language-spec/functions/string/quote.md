---
title: QUOTE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaire cloud
description: "Fonction QUOTE dans StackQL : le texte d'une valeur sous forme de littéral SQL, avec les chaînes entre guillemets simples et les guillemets simples imbriqués doublés."
image: "/img/stackql-featured-image.png"
---
Renvoie le texte d'une valeur sous forme de littéral SQL : les chaînes de caractères sont placées entre guillemets simples et les guillemets simples qu'elles contiennent sont doublés, les nombres sont renvoyés tels quels, et `NULL` est renvoyé sous la forme du mot `NULL`.

Voir aussi :  
[[` SELECT `]](/language-spec/select) [[` JSON_QUOTE `]](/language-spec/functions/json/json_quote)

* * * 

## Syntaxe {#syntax}

```sql
SELECT QUOTE(value) FROM <multipartIdentifier>;
```

## Arguments {#arguments}

__*value*__  
N'importe quelle valeur.

## Valeur(s) renvoyée(s) {#return-values}
Renvoie une chaîne.

* * *

## Exemples {#examples}

### Convertir des valeurs en littéraux SQL {#quote-values-as-sql-literals}

La requête suivante met entre guillemets une chaîne contenant une apostrophe, un nombre et `NULL` :

```sql
SELECT QUOTE('it''s') AS s, QUOTE(42) AS n, QUOTE(NULL) AS z;
```

```
|---------|----|------|
|    s    | n  |  z   |
|---------|----|------|
| 'it''s' | 42 | NULL |
|---------|----|------|
```

Pour plus d'informations, consultez [https://www.sqlite.org/lang_corefunc.html#quote](https://www.sqlite.org/lang_corefunc.html#quote)
