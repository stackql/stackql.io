---
title: PRINTF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaire cloud
description: "Fonction PRINTF dans StackQL : mettre en forme des valeurs dans une chaîne à l'aide d'une chaîne de format de style printf du C."
image: "/img/stackql-featured-image.png"
---
Met en forme ses arguments dans une chaîne de caractères selon une chaîne de format de style `printf` du C.

Voir aussi :  
[[` SELECT `]](/language-spec/select) [[` CONCAT `]](/language-spec/functions/string/concat)

* * * 

## Syntaxe {#syntax}

```sql
SELECT PRINTF(format [, value ...]) FROM <multipartIdentifier>;
```

## Arguments {#arguments}

__*format*__  
Une chaîne de format.  Les conversions comprennent `%d` (entier), `%f` (virgule flottante, par exemple `%.2f`), `%s` (chaîne), `%x` (hexadécimal), `%q` (chaîne entre guillemets SQL) et `%%` (un signe pourcentage littéral), avec des indicateurs, une largeur et une précision facultatifs, comme `%-30s` ou `%08d`.

__*value*__  
Les valeurs substituées aux conversions, dans l'ordre.

> StackQL accepte uniquement `PRINTF` ; l'alias `FORMAT` que SQLite fournit également n'est pas accepté par l'analyseur syntaxique de StackQL.

## Valeur(s) renvoyée(s) {#return-values}
Renvoie une chaîne.

* * *

## Exemples {#examples}

### Mettre en forme des nombres {#format-numbers}

La requête suivante arrondit à deux décimales avec un signe pourcentage littéral, complète un entier avec des zéros et affiche un nombre en hexadécimal :

```sql
SELECT PRINTF('%.2f%%', 12.3456) AS pct, PRINTF('%08d', 42) AS padded, PRINTF('%x', 255) AS hex;
```

```
|-----|----------|--------|
| hex |  padded  |  pct   |
|-----|----------|--------|
| ff  | 00000042 | 12.35% |
|-----|----------|--------|
```

### Aligner des colonnes dans un rapport texte {#align-columns-in-a-text-report}

La requête suivante complète les noms de dépôts jusqu'à une largeur fixe et aligne à droite leur nombre d'étoiles :

```sql
SELECT PRINTF('%-35s %5d stars', name, stargazers_count) AS line
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Pour plus d'informations, consultez [https://www.sqlite.org/printf.html](https://www.sqlite.org/printf.html)
