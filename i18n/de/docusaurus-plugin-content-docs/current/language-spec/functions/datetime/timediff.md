---
title: TIMEDIFF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - Cloud-Inventar
description: "Die Funktion TIMEDIFF in StackQL: die Differenz zwischen zwei Zeitwerten als vorzeichenbehafteter String aus Jahren, Monaten, Tagen und Uhrzeit."
image: "/img/stackql-featured-image.png"
---
Gibt die Differenz zwischen zwei Zeitwerten als String der Form `(+|-)YYYY-MM-DD HH:MM:SS.SSS` zurück, also die Zeitspanne, die zum zweiten Wert addiert werden muss, um den ersten zu erreichen.

Siehe auch:  
[[` SELECT `]](/language-spec/select) [[` JULIANDAY `]](/language-spec/functions/datetime/julianday) [[` UNIXEPOCH `]](/language-spec/functions/datetime/unixepoch)

* * * 

## Syntax {#syntax}

```sql
SELECT TIMEDIFF(time_value1, time_value2) FROM <multipartIdentifier>;
```

## Argumente {#arguments}

__*time_value1*__  
Der spätere Zeitwert, in einem beliebigen Format, das die Datums- und Zeitfunktionen akzeptieren.

__*time_value2*__  
Der frühere Zeitwert.

## Rückgabewert(e) {#return-values}
Gibt einen String zurück, der negativ ist, wenn *time_value1* vor *time_value2* liegt.  Bei einem ungültigen Zeitwert ist das Ergebnis `NULL`.

* * *

## Beispiele {#examples}

### Differenzen zwischen Zeitwerten {#differences-between-time-values}

Der Monatsanteil hängt vom Kalender ab, daher hat die umgekehrte Differenz nicht denselben Betrag:

```sql
SELECT TIMEDIFF('2024-03-01', '2024-01-15') AS a,
TIMEDIFF('2024-01-15', '2024-03-01') AS b,
TIMEDIFF('2024-01-01 12:00:00', '2024-01-01 09:30:15') AS c;
```

```
|--------------------------|--------------------------|--------------------------|
|            a             |            b             |            c             |
|--------------------------|--------------------------|--------------------------|
| +0000-01-15 00:00:00.000 | -0000-01-17 00:00:00.000 | +0000-00-00 02:29:45.000 |
|--------------------------|--------------------------|--------------------------|
```

### Alter einer Ressource {#age-of-a-resource}

Die folgende Abfrage zeigt, wie lange nach seiner Erstellung jedes Repository einer GitHub-Organisation zuletzt einen Push erhalten hat:

```sql
SELECT name, TIMEDIFF(pushed_at, created_at) AS active_for
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Weitere Informationen finden Sie unter [https://www.sqlite.org/lang_datefunc.html](https://www.sqlite.org/lang_datefunc.html)
