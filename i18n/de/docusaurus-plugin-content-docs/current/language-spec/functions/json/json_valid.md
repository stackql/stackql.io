---
title: JSON_VALID
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - Cloud-Inventar
description: "Die Funktionen JSON_VALID und JSON_ERROR_POSITION in StackQL: prüfen, ob ein Wert gültiges JSON ist, und den ersten Syntaxfehler finden."
image: "/img/stackql-featured-image.png"
---
Prüft, ob ein String wohlgeformtes JSON ist.  `JSON_ERROR_POSITION` gibt stattdessen die Position des ersten Syntaxfehlers zurück.

Siehe auch:  
[[` SELECT `]](/language-spec/select) [[` JSON `]](/language-spec/functions/json/json-fn) [[` JSON_TYPE `]](/language-spec/functions/json/json_type)

* * * 

## Syntax {#syntax}

```sql
SELECT JSON_VALID(value) FROM <multipartIdentifier>;
SELECT JSON_ERROR_POSITION(value) FROM <multipartIdentifier>;
```

## Argumente {#arguments}

__*value*__  
Der zu prüfende String.

## Rückgabewert(e) {#return-values}
`JSON_VALID` gibt `1` für wohlgeformtes JSON (RFC 8259) zurück und andernfalls `0`, auch für JSON5 wie Schlüssel ohne Anführungszeichen; für `NULL` ist das Ergebnis `NULL`.  `JSON_ERROR_POSITION` gibt für gültiges JSON `0` zurück, andernfalls die 1-basierte Zeichenposition des ersten Fehlers.

* * *

## Beispiele {#examples}

### Werte prüfen {#test-values}

Der zweite Wert hat einen Schlüssel ohne Anführungszeichen und ist daher kein gültiges JSON:

```sql
SELECT JSON_VALID('{"a": 1}') AS a, JSON_VALID('{a: 1}') AS b, JSON_VALID(NULL) AS c;
```

```
|---|---|------|
| a | b |  c   |
|---|---|------|
| 1 | 0 | null |
|---|---|------|
```

### Einen Syntaxfehler finden {#locate-a-syntax-error}

Im zweiten Wert fehlt ein Wert nach dem Doppelpunkt:

```sql
SELECT JSON_ERROR_POSITION('{"a": 1}') AS a, JSON_ERROR_POSITION('{"a": }') AS b;
```

```
|---|---|
| a | b |
|---|---|
| 0 | 6 |
|---|---|
```

Weitere Informationen finden Sie unter [https://www.sqlite.org/json1.html#jvalid](https://www.sqlite.org/json1.html#jvalid)
