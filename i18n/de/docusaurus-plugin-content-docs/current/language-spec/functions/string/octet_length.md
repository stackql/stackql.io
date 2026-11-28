---
title: OCTET_LENGTH
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - Cloud-Inventar
description: "Die Funktion OCTET_LENGTH in StackQL: die Anzahl der Bytes in der UTF-8-Kodierung eines Strings."
image: "/img/stackql-featured-image.png"
---
Gibt die Anzahl der Bytes in der Kodierung eines Strings zurück, während [`LENGTH`](/language-spec/functions/string/length) Zeichen zählt.

Siehe auch:  
[[` SELECT `]](/language-spec/select) [[` LENGTH `]](/language-spec/functions/string/length)

* * * 

## Syntax {#syntax}

```sql
SELECT OCTET_LENGTH(string) FROM <multipartIdentifier>;
```

## Argumente {#arguments}

__*string*__  
Ein String oder BLOB.  Eine Zahl wird in ihrer Textform gemessen.

## Rückgabewert(e) {#return-values}
Gibt eine Ganzzahl zurück.  Das Ergebnis ist `NULL`, wenn *string* `NULL` ist.

* * *

## Beispiele {#examples}

### Zeichen und Bytes {#characters-and-bytes}

Das Zeichen mit Akzent belegt in UTF-8 zwei Bytes:

```sql
SELECT LENGTH('héllo') AS chars, OCTET_LENGTH('héllo') AS bytes;
```

```
|-------|-------|
| bytes | chars |
|-------|-------|
| 6     | 5     |
|-------|-------|
```

Weitere Informationen finden Sie unter [https://www.sqlite.org/lang_corefunc.html#octet_length](https://www.sqlite.org/lang_corefunc.html#octet_length)
