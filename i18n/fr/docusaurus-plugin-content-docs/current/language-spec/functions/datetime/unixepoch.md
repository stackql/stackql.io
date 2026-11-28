---
title: UNIXEPOCH
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaire cloud
description: "Fonction UNIXEPOCH dans StackQL : convertir une valeur temporelle, avec des modificateurs facultatifs, en secondes écoulées depuis 1970-01-01 00:00:00 UTC."
image: "/img/stackql-featured-image.png"
---
Renvoie une valeur temporelle sous forme de nombre de secondes écoulées depuis 1970-01-01 00:00:00 UTC (un horodatage Unix), après application des éventuels modificateurs.

Voir aussi :  
[[` SELECT `]](/language-spec/select) [[` DATETIME `]](/language-spec/functions/datetime/datetime-fn) [[` TIMEDIFF `]](/language-spec/functions/datetime/timediff)

* * * 

## Syntaxe {#syntax}

```sql
SELECT UNIXEPOCH(time_value [, modifier ...]) FROM <multipartIdentifier>;
```

## Arguments {#arguments}

__*time_value*__  
Une valeur temporelle dans n'importe quel format accepté par les fonctions de date et d'heure, comme `2024-01-01 00:00:00`, un horodatage ISO 8601 tel que `2024-01-01T00:00:00Z`, ou `now`.

__*modifier*__  
Des [modificateurs de date](/language-spec/functions/datetime/date_modifiers) facultatifs, comme `+1 day` ou `-365 days`.  Le modificateur `subsec` conserve les fractions de seconde.

## Valeur(s) renvoyée(s) {#return-values}
Renvoie un entier, ou un nombre à virgule flottante avec `subsec`.  Le résultat est `NULL` pour une valeur temporelle non valide.

* * *

## Exemples {#examples}

### Convertir des valeurs temporelles {#convert-time-values}

Les deux premières valeurs désignent le même instant dans deux formats ; la troisième ajoute un jour :

```sql
SELECT UNIXEPOCH('2024-01-01 00:00:00') AS a,
UNIXEPOCH('2024-01-01T00:00:00Z') AS b,
UNIXEPOCH('2024-01-01', '+1 day') AS c;
```

```
|------------|------------|------------|
|     a      |     b      |     c      |
|------------|------------|------------|
| 1704067200 | 1704067200 | 1704153600 |
|------------|------------|------------|
```

### Filtrer des lignes selon leur âge {#filter-rows-by-age}

La requête suivante renvoie les dépôts d'une organisation GitHub qui ont reçu un push au cours de la dernière année :

```sql
SELECT name
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND UNIXEPOCH(pushed_at) > UNIXEPOCH('now', '-365 days');
```

Pour plus d'informations, consultez [https://www.sqlite.org/lang_datefunc.html](https://www.sqlite.org/lang_datefunc.html)
