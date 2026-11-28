---
title: QUOTE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - Cloud-Inventar
description: "Die Funktion QUOTE in StackQL: der Text eines Werts als SQL-Literal, mit Strings in einfachen Anführungszeichen und verdoppelten eingebetteten Anführungszeichen."
image: "/img/stackql-featured-image.png"
---
Gibt den Text eines Werts als SQL-Literal zurück: Strings werden in einfache Anführungszeichen gesetzt, wobei eingebettete einfache Anführungszeichen verdoppelt werden, Zahlen werden unverändert zurückgegeben und `NULL` als das Wort `NULL`.

Siehe auch:  
[[` SELECT `]](/language-spec/select) [[` JSON_QUOTE `]](/language-spec/functions/json/json_quote)

* * * 

## Syntax {#syntax}

```sql
SELECT QUOTE(value) FROM <multipartIdentifier>;
```

## Argumente {#arguments}

__*value*__  
Ein beliebiger Wert.

## Rückgabewert(e) {#return-values}
Gibt einen String zurück.

* * *

## Beispiele {#examples}

### Werte als SQL-Literale in Anführungszeichen setzen {#quote-values-as-sql-literals}

Die folgende Abfrage setzt einen String mit einem Apostroph, eine Zahl und `NULL` in Anführungszeichen:

```sql
SELECT QUOTE('it''s') AS s, QUOTE(42) AS n, QUOTE(NULL) AS z;
```

```
|---------|----|------|
|    s    | n  |  z   |
|---------|----|------|
| 'it''s' | 42 | NULL |
|---------|----|------|
```

Weitere Informationen finden Sie unter [https://www.sqlite.org/lang_corefunc.html#quote](https://www.sqlite.org/lang_corefunc.html#quote)
