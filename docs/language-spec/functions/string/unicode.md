---
title: UNICODE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - cloud inventory
description: "UNICODE function in StackQL: the Unicode code point of the first character of a string."
image: "/img/stackql-featured-image.png"
---
Returns the numeric Unicode code point of the first character of a string.

See also:  
[[` SELECT `]](/language-spec/select) [[` CHAR `]](/language-spec/functions/string/char)

* * * 

## Syntax {#syntax}

```sql
SELECT UNICODE(string) FROM <multipartIdentifier>;
```

## Arguments {#arguments}

__*string*__  
A string.

## Return Value(s) {#return-values}
Returns an integer.  The result is `NULL` for `NULL` or an empty string.

* * *

## Examples {#examples}

### Code point of the first character {#code-point-of-the-first-character}

The following query returns the code points of `S` and `é`:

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

For more information, see [https://www.sqlite.org/lang_corefunc.html#unicode](https://www.sqlite.org/lang_corefunc.html#unicode)
