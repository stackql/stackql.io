---
title: PRINTF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - Cloud-Inventar
description: "Die Funktion PRINTF in StackQL: Werte mit einem Formatstring im Stil von C-printf zu einem String formatieren."
image: "/img/stackql-featured-image.png"
---
Formatiert ihre Argumente gemäß einem Formatstring im Stil von C-`printf` zu einem String.

Siehe auch:  
[[` SELECT `]](/language-spec/select) [[` CONCAT `]](/language-spec/functions/string/concat)

* * * 

## Syntax {#syntax}

```sql
SELECT PRINTF(format [, value ...]) FROM <multipartIdentifier>;
```

## Argumente {#arguments}

__*format*__  
Ein Formatstring.  Zu den Konvertierungen gehören `%d` (Ganzzahl), `%f` (Gleitkommazahl, zum Beispiel `%.2f`), `%s` (String), `%x` (hexadezimal), `%q` (String in SQL-Anführungszeichen) und `%%` (ein literales Prozentzeichen), mit optionalen Flags, Breite und Genauigkeit wie `%-30s` oder `%08d`.

__*value*__  
Die Werte, die der Reihe nach in die Konvertierungen eingesetzt werden.

> StackQL akzeptiert nur `PRINTF`; der Alias `FORMAT`, den SQLite ebenfalls bereitstellt, wird vom StackQL-Parser nicht akzeptiert.

## Rückgabewert(e) {#return-values}
Gibt einen String zurück.

* * *

## Beispiele {#examples}

### Zahlen formatieren {#format-numbers}

Die folgende Abfrage rundet auf zwei Dezimalstellen mit einem literalen Prozentzeichen, füllt eine Ganzzahl mit Nullen auf und gibt eine Zahl hexadezimal aus:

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

### Spalten in einem Textbericht ausrichten {#align-columns-in-a-text-report}

Die folgende Abfrage füllt Repository-Namen auf eine feste Breite auf und richtet ihre Sternanzahl rechtsbündig aus:

```sql
SELECT PRINTF('%-35s %5d stars', name, stargazers_count) AS line
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Weitere Informationen finden Sie unter [https://www.sqlite.org/printf.html](https://www.sqlite.org/printf.html)
