---
title: SOUNDEX
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - Cloud-Inventar
description: "Die Funktion SOUNDEX in StackQL: der vierstellige Soundex-Code eines Strings, um ähnlich klingende Namen abzugleichen."
image: "/img/stackql-featured-image.png"
---
Gibt den vierstelligen Soundex-Code eines Strings zurück, sodass Namen, die im Englischen ähnlich klingen, wie `Robert` und `Rupert`, abgeglichen werden können.

Siehe auch:  
[[` SELECT `]](/language-spec/select) [[` LOWER `]](/language-spec/functions/string/lower)

* * * 

## Syntax {#syntax}

```sql
SELECT SOUNDEX(string) FROM <multipartIdentifier>;
```

## Argumente {#arguments}

__*string*__  
Ein String.

## Rückgabewert(e) {#return-values}
Gibt einen vierstelligen String zurück, einen Buchstaben gefolgt von drei Ziffern.  Für `NULL` oder einen String ohne ASCII-Buchstaben ist das Ergebnis `?000`.

* * *

## Beispiele {#examples}

### Namen nach Klang vergleichen {#compare-names-by-sound}

`Robert` und `Rupert` haben denselben Code:

```sql
SELECT SOUNDEX('Robert') AS a, SOUNDEX('Rupert') AS b, SOUNDEX('Tymczak') AS c;
```

```
|------|------|------|
|  a   |  b   |  c   |
|------|------|------|
| R163 | R163 | T522 |
|------|------|------|
```

Weitere Informationen finden Sie unter [https://www.sqlite.org/lang_corefunc.html#soundex](https://www.sqlite.org/lang_corefunc.html#soundex)
