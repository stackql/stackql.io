---
title: EXP
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - Cloud-Inventar
description: "Die Funktion EXP in StackQL: e (die Eulersche Zahl) hoch ein numerisches Argument."
image: "/img/stackql-featured-image.png"
---
Gibt *e* (die Eulersche Zahl, ungefähr 2.71828) hoch ein numerisches Argument zurück.

Siehe auch:  
[[` SELECT `]](/language-spec/select) [[` LN `]](/language-spec/functions/math/logarithmic/ln) [[` POW `]](/language-spec/functions/math/pow)

* * * 

## Syntax {#syntax}

```sql
SELECT EXP(numeric_expression) FROM <multipartIdentifier>;
```

## Argumente {#arguments}

__*numeric_expression*__  
Ein Ausdruck aus der Kategorie der exakten oder näherungsweisen numerischen Datentypen.

## Rückgabewert(e) {#return-values}
Gibt eine Gleitkommazahl zurück.  Das Ergebnis ist `NULL`, wenn *numeric_expression* `NULL` ist.

* * *

## Beispiele {#examples}

### Exponentialwerte {#exponential-values}

Die folgende Abfrage gibt *e*, *e* hoch 0 und *e* hoch -1 zurück:

```sql
SELECT EXP(1) AS e, EXP(0) AS one, EXP(-1) AS inverse_e;
```

```
|-------------------|---------------------|-----|
|         e         |      inverse_e      | one |
|-------------------|---------------------|-----|
| 2.718281828459045 | 0.36787944117144233 | 1   |
|-------------------|---------------------|-----|
```

Weitere Informationen finden Sie unter [https://www.sqlite.org/lang_mathfunc.html#exp](https://www.sqlite.org/lang_mathfunc.html#exp)
