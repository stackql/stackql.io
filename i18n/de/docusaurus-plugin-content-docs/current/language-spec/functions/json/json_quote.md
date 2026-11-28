---
title: JSON_QUOTE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - Cloud-Inventar
description: "Die Funktion JSON_QUOTE in StackQL: einen SQL-Wert in seine JSON-Darstellung umwandeln, wobei Strings in Anführungszeichen gesetzt und maskiert werden."
image: "/img/stackql-featured-image.png"
---
Wandelt einen SQL-Wert in seine JSON-Darstellung um: Ein String wird in doppelte Anführungszeichen gesetzt und Sonderzeichen werden maskiert, eine Zahl wird als JSON-Zahl zurückgegeben und `NULL` als JSON-`null`.

Siehe auch:  
[[` SELECT `]](/language-spec/select) [[` QUOTE `]](/language-spec/functions/string/quote) [[` JSON_OBJECT `]](/language-spec/functions/json/json_object)

* * * 

## Syntax {#syntax}

```sql
SELECT JSON_QUOTE(value) FROM <multipartIdentifier>;
```

## Argumente {#arguments}

__*value*__  
Ein String, eine Zahl oder `NULL`.

## Rückgabewert(e) {#return-values}
Gibt einen JSON-Wert als String zurück.

* * *

## Beispiele {#examples}

### Werte als JSON in Anführungszeichen setzen {#quote-values-as-json}

Die eingebetteten doppelten Anführungszeichen werden maskiert:

```sql
SELECT JSON_QUOTE('say "hi"') AS a, JSON_QUOTE(3.5) AS b, JSON_QUOTE(NULL) AS c;
```

```
|--------------|-----|------|
|      a       |  b  |  c   |
|--------------|-----|------|
| "say \"hi\"" | 3.5 | null |
|--------------|-----|------|
```

Weitere Informationen finden Sie unter [https://www.sqlite.org/json1.html#jquote](https://www.sqlite.org/json1.html#jquote)
