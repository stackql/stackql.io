---
title: JSON_ARRAY
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - cloud inventory
description: "JSON_ARRAY function in StackQL: build a JSON array from a list of values."
image: "/img/stackql-featured-image.png"
---
Returns a JSON array whose elements are its arguments.  Strings become JSON strings, numbers JSON numbers and `NULL` JSON `null`; a JSON value produced by another JSON function is embedded as JSON rather than as a string.

See also:  
[[` SELECT `]](/language-spec/select) [[` JSON_OBJECT `]](/language-spec/functions/json/json_object) [[` JSON_GROUP_ARRAY `]](/language-spec/functions/json/json_group_array)

* * * 

## Syntax {#syntax}

```sql
SELECT JSON_ARRAY([value, ...]) FROM <multipartIdentifier>;
```

## Arguments {#arguments}

__*value*__  
Zero or more values.

## Return Value(s) {#return-values}
Returns a JSON array string.

* * *

## Examples {#examples}

### Build an array from literals {#build-an-array-from-literals}

The last element is embedded as an array because it comes from the `JSON` function:

```sql
SELECT JSON_ARRAY(1, 2.5, 'three', NULL, JSON('[4]')) AS v;
```

```
|----------------------------|
|             v              |
|----------------------------|
| [1,2.5,"three",null,[4]]   |
|----------------------------|
```

### Build an array from columns {#build-an-array-from-columns}

The following query returns the name, star count and fork count of each repository in a GitHub organization as one array:

```sql
SELECT name, JSON_ARRAY(name, stargazers_count, forks_count) AS stats
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

For more information, see [https://www.sqlite.org/json1.html#jarray](https://www.sqlite.org/json1.html#jarray)
