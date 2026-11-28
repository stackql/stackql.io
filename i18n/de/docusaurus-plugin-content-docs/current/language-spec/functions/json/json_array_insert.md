---
title: JSON_ARRAY_INSERT
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - Cloud-Inventar
description: "Die Funktion JSON_ARRAY_INSERT in StackQL: Werte an angegebenen Positionen in ein JSON-Array einfügen und spätere Elemente verschieben."
image: "/img/stackql-featured-image.png"
---
Fügt einen oder mehrere Werte an den angegebenen Positionen in ein JSON-Array ein.  Vorhandene Elemente an und nach einer Position rücken um eine Stelle nach rechts; `$[#]` hängt am Ende an.

Siehe auch:  
[[` SELECT `]](/language-spec/select) [[` JSON_INSERT `]](/language-spec/functions/json/json_insert) [[` JSON_ARRAY_LENGTH `]](/language-spec/functions/json/json_array_length)

* * * 

## Syntax {#syntax}

```sql
SELECT JSON_ARRAY_INSERT(json_array, path, value [, path, value ...]) FROM <multipartIdentifier>;
```

## Argumente {#arguments}

__*json_array*__  
Ein JSON-Wert, der das Array enthält.

__*path*__  
Der JSON-Pfad der Einfügeposition, zum Beispiel `$[0]`, `$[1]` oder `$[#]` (nach dem letzten Element).

__*value*__  
Der Wert, der an dieser Position eingefügt wird.

## Rückgabewert(e) {#return-values}
Gibt den geänderten JSON-String zurück.

* * *

## Beispiele {#examples}

### Einfügen und anhängen {#insert-and-append}

Der erste Aufruf fügt an der zweiten Position ein, der zweite hängt an:

```sql
SELECT JSON_ARRAY_INSERT('[1, 2, 3]', '$[1]', 'x') AS a,
JSON_ARRAY_INSERT('[1, 2, 3]', '$[#]', 'end') AS b;
```

```
|---------------|-----------------|
|       a       |        b        |
|---------------|-----------------|
| [1,"x",2,3]   | [1,2,3,"end"]   |
|---------------|-----------------|
```

### Einem Array-Feld einen Wert voranstellen {#prepend-to-an-array-field}

Die folgende Abfrage fügt am Anfang des Arrays `topics` jedes Repositorys einer GitHub-Organisation einen Wert hinzu:

```sql
SELECT name, JSON_ARRAY_INSERT(topics, '$[0]', 'stackql') AS topics
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Weitere Informationen finden Sie unter [https://www.sqlite.org/json1.html#jarrayins](https://www.sqlite.org/json1.html#jarrayins)
