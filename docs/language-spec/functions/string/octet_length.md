---
title: OCTET_LENGTH
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - cloud inventory
description: "OCTET_LENGTH function in StackQL: the number of bytes in the UTF-8 encoding of a string."
image: "/img/stackql-featured-image.png"
---
Returns the number of bytes in the encoding of a string, where [`LENGTH`](/language-spec/functions/string/length) counts characters.

See also:  
[[` SELECT `]](/language-spec/select) [[` LENGTH `]](/language-spec/functions/string/length)

* * * 

## Syntax {#syntax}

```sql
SELECT OCTET_LENGTH(string) FROM <multipartIdentifier>;
```

## Arguments {#arguments}

__*string*__  
A string or BLOB.  A number is measured in its text form.

## Return Value(s) {#return-values}
Returns an integer.  The result is `NULL` if *string* is `NULL`.

* * *

## Examples {#examples}

### Characters and bytes {#characters-and-bytes}

The accented character takes two bytes in UTF-8:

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

For more information, see [https://www.sqlite.org/lang_corefunc.html#octet_length](https://www.sqlite.org/lang_corefunc.html#octet_length)
