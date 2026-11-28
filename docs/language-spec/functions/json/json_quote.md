---
title: JSON_QUOTE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - cloud inventory
description: "JSON_QUOTE function in StackQL: convert a SQL value to its JSON representation, quoting and escaping strings."
image: "/img/stackql-featured-image.png"
---
Converts a SQL value to its JSON representation: a string is enclosed in double quotes with special characters escaped, a number is returned as a JSON number, and `NULL` as JSON `null`.

See also:  
[[` SELECT `]](/language-spec/select) [[` QUOTE `]](/language-spec/functions/string/quote) [[` JSON_OBJECT `]](/language-spec/functions/json/json_object)

* * * 

## Syntax {#syntax}

```sql
SELECT JSON_QUOTE(value) FROM <multipartIdentifier>;
```

## Arguments {#arguments}

__*value*__  
A string, number or `NULL`.

## Return Value(s) {#return-values}
Returns a JSON value as a string.

* * *

## Examples {#examples}

### Quote values as JSON {#quote-values-as-json}

The embedded double quotes are escaped:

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

For more information, see [https://www.sqlite.org/json1.html#jquote](https://www.sqlite.org/json1.html#jquote)
