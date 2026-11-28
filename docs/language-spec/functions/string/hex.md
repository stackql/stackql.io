---
title: HEX
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - cloud inventory
description: "HEX function in StackQL: the upper-case hexadecimal rendering of the bytes of a value."
image: "/img/stackql-featured-image.png"
---
Returns the bytes of a value as an upper-case hexadecimal string.  A number is converted to its text form first, so `HEX(255)` encodes the characters `255`, not the integer.

See also:  
[[` SELECT `]](/language-spec/select) [[` PRINTF `]](/language-spec/functions/string/printf) [[ MD5 ]](/language-spec/functions/hash/md5)

* * * 

## Syntax {#syntax}

```sql
SELECT HEX(value) FROM <multipartIdentifier>;
```

## Arguments {#arguments}

__*value*__  
A string, number or BLOB.

## Return Value(s) {#return-values}
Returns a string.  `HEX(NULL)` returns an empty string.

* * *

## Examples {#examples}

### Encode values as hexadecimal {#encode-values-as-hexadecimal}

The following query encodes a string and a number:

```sql
SELECT HEX('stackql') AS h, HEX(255) AS n;
```

```
|----------------|--------|
|       h        |   n    |
|----------------|--------|
| 737461636B716C | 323535 |
|----------------|--------|
```

For more information, see [https://www.sqlite.org/lang_corefunc.html#hex](https://www.sqlite.org/lang_corefunc.html#hex)
