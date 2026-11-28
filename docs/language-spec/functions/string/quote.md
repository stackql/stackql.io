---
title: QUOTE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - cloud inventory
description: "QUOTE function in StackQL: the SQL literal text of a value, with strings single-quoted and embedded quotes doubled."
image: "/img/stackql-featured-image.png"
---
Returns the text of a value as a SQL literal: strings are enclosed in single quotes with embedded single quotes doubled, numbers are returned as they are, and `NULL` is returned as the word `NULL`.

See also:  
[[` SELECT `]](/language-spec/select) [[` JSON_QUOTE `]](/language-spec/functions/json/json_quote)

* * * 

## Syntax {#syntax}

```sql
SELECT QUOTE(value) FROM <multipartIdentifier>;
```

## Arguments {#arguments}

__*value*__  
Any value.

## Return Value(s) {#return-values}
Returns a string.

* * *

## Examples {#examples}

### Quote values as SQL literals {#quote-values-as-sql-literals}

The following query quotes a string containing an apostrophe, a number and `NULL`:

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

For more information, see [https://www.sqlite.org/lang_corefunc.html#quote](https://www.sqlite.org/lang_corefunc.html#quote)
