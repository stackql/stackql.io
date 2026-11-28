---
title: UNIXEPOCH
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - Cloud-Inventar
description: "Die Funktion UNIXEPOCH in StackQL: einen Zeitwert, optional mit Modifikatoren, in Sekunden seit 1970-01-01 00:00:00 UTC umwandeln."
image: "/img/stackql-featured-image.png"
---
Gibt einen Zeitwert als Anzahl der Sekunden seit 1970-01-01 00:00:00 UTC (einen Unix-Zeitstempel) zurück, nachdem etwaige Modifikatoren angewendet wurden.

Siehe auch:  
[[` SELECT `]](/language-spec/select) [[` DATETIME `]](/language-spec/functions/datetime/datetime-fn) [[` TIMEDIFF `]](/language-spec/functions/datetime/timediff)

* * * 

## Syntax {#syntax}

```sql
SELECT UNIXEPOCH(time_value [, modifier ...]) FROM <multipartIdentifier>;
```

## Argumente {#arguments}

__*time_value*__  
Ein Zeitwert in einem beliebigen Format, das die Datums- und Zeitfunktionen akzeptieren, etwa `2024-01-01 00:00:00`, ein ISO-8601-Zeitstempel wie `2024-01-01T00:00:00Z` oder `now`.

__*modifier*__  
Optionale [Datumsmodifikatoren](/language-spec/functions/datetime/date_modifiers) wie `+1 day` oder `-365 days`.  Der Modifikator `subsec` behält Sekundenbruchteile bei.

## Rückgabewert(e) {#return-values}
Gibt eine Ganzzahl zurück, mit `subsec` eine Gleitkommazahl.  Bei einem ungültigen Zeitwert ist das Ergebnis `NULL`.

* * *

## Beispiele {#examples}

### Zeitwerte umwandeln {#convert-time-values}

Die ersten beiden Werte sind derselbe Zeitpunkt in zwei Formaten; der dritte addiert einen Tag:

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

### Zeilen nach Alter filtern {#filter-rows-by-age}

Die folgende Abfrage gibt die Repositorys einer GitHub-Organisation zurück, die im letzten Jahr einen Push erhalten haben:

```sql
SELECT name
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND UNIXEPOCH(pushed_at) > UNIXEPOCH('now', '-365 days');
```

Weitere Informationen finden Sie unter [https://www.sqlite.org/lang_datefunc.html](https://www.sqlite.org/lang_datefunc.html)
