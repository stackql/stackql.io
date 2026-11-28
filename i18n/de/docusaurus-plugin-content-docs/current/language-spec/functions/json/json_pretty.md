---
title: JSON_PRETTY
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - Cloud-Inventar
description: "Die Funktion JSON_PRETTY in StackQL: einen JSON-Wert zum Lesen über mehrere Zeilen mit Einrückung formatieren."
image: "/img/stackql-featured-image.png"
---
Gibt einen JSON-Wert über mehrere Zeilen mit Einrückung formatiert zurück, um verschachtelte Provider-Felder zu lesen.

Siehe auch:  
[[` SELECT `]](/language-spec/select) [[` JSON `]](/language-spec/functions/json/json-fn) [[` JSON_EXTRACT `]](/language-spec/functions/json/json_extract)

* * * 

## Syntax {#syntax}

```sql
SELECT JSON_PRETTY(json_value [, indent]) FROM <multipartIdentifier>;
```

## Argumente {#arguments}

__*json_value*__  
Ein JSON-String.

__*indent*__  
Optional.  Der String, der für jede Einrückungsebene verwendet wird.  Ohne Angabe vier Leerzeichen.

## Rückgabewert(e) {#return-values}
Gibt einen JSON-String zurück.  Ein Argument, das kein gültiges JSON ist, löst einen Fehler aus.

* * *

## Beispiele {#examples}

### Mit zwei Leerzeichen einrücken {#indent-with-two-spaces}

Das zweite Argument legt die Einrückung fest:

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

### Ein verschachteltes Provider-Feld lesen {#read-a-nested-provider-field}

Die folgende Abfrage formatiert das Objekt `license` eines Repositorys einer GitHub-Organisation:

```sql
SELECT name, JSON_PRETTY(license) AS license
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND license IS NOT NULL
LIMIT 1;
```

Weitere Informationen finden Sie unter [https://www.sqlite.org/json1.html#jpretty](https://www.sqlite.org/json1.html#jpretty)
