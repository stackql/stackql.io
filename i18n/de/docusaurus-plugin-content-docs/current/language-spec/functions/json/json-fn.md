---
title: JSON
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - Cloud-Inventar
description: "Die Funktion JSON in StackQL: einen JSON-Wert validieren und in kanonischer, minimierter Form zurückgeben, wobei JSON5-Eingaben akzeptiert werden."
image: "/img/stackql-featured-image.png"
---
Prüft, ob ihr Argument gültiges JSON ist, und gibt es in kanonischer, minimierter Form zurück.  JSON5-Eingaben, etwa Schlüssel ohne Anführungszeichen, werden akzeptiert und in Standard-JSON umgewandelt.

Siehe auch:  
[[` SELECT `]](/language-spec/select) [[` JSON_VALID `]](/language-spec/functions/json/json_valid) [[` JSON_PRETTY `]](/language-spec/functions/json/json_pretty)

* * * 

## Syntax {#syntax}

```sql
SELECT JSON(json_value) FROM <multipartIdentifier>;
```

## Argumente {#arguments}

__*json_value*__  
Ein JSON- oder JSON5-String.

## Rückgabewert(e) {#return-values}
Gibt einen JSON-String zurück.  Ein Argument, das kein gültiges JSON oder JSON5 ist, löst einen Fehler aus; prüfen Sie einen Wert vorher mit [`JSON_VALID`](/language-spec/functions/json/json_valid).

* * *

## Beispiele {#examples}

### Einen JSON-Wert minimieren {#minify-a-json-value}

Whitespace wird entfernt:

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

### JSON5 in JSON umwandeln {#convert-json5-to-json}

Der Schlüssel ohne Anführungszeichen steht im Ergebnis in Anführungszeichen:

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

Weitere Informationen finden Sie unter [https://www.sqlite.org/json1.html#jmini](https://www.sqlite.org/json1.html#jmini)
