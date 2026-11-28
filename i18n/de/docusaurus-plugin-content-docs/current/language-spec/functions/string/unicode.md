---
title: UNICODE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - Cloud-Inventar
description: "Die Funktion UNICODE in StackQL: der Unicode-Codepoint des ersten Zeichens eines Strings."
image: "/img/stackql-featured-image.png"
---
Gibt den numerischen Unicode-Codepoint des ersten Zeichens eines Strings zurück.

Siehe auch:  
[[` SELECT `]](/language-spec/select) [[` CHAR `]](/language-spec/functions/string/char)

* * * 

## Syntax {#syntax}

```sql
SELECT UNICODE(string) FROM <multipartIdentifier>;
```

## Argumente {#arguments}

__*string*__  
Ein String.

## Rückgabewert(e) {#return-values}
Gibt eine Ganzzahl zurück.  Für `NULL` oder einen leeren String ist das Ergebnis `NULL`.

* * *

## Beispiele {#examples}

### Codepoint des ersten Zeichens {#code-point-of-the-first-character}

Die folgende Abfrage gibt die Codepoints von `S` und `é` zurück:

```sql
SELECT UNICODE('StackQL') AS a, UNICODE('é') AS b;
```

```
|----|-----|
| a  |  b  |
|----|-----|
| 83 | 233 |
|----|-----|
```

Weitere Informationen finden Sie unter [https://www.sqlite.org/lang_corefunc.html#unicode](https://www.sqlite.org/lang_corefunc.html#unicode)
