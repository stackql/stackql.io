---
title: TIMEDIFF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - cloud inventory
description: "TIMEDIFF function in StackQL: the difference between two time values as a signed years, months, days and time string."
image: "/img/stackql-featured-image.png"
---
Returns the difference between two time values as a string of the form `(+|-)YYYY-MM-DD HH:MM:SS.SSS`, the amount of time that must be added to the second value to reach the first.

See also:  
[[` SELECT `]](/language-spec/select) [[` JULIANDAY `]](/language-spec/functions/datetime/julianday) [[` UNIXEPOCH `]](/language-spec/functions/datetime/unixepoch)

* * * 

## Syntax {#syntax}

```sql
SELECT TIMEDIFF(time_value1, time_value2) FROM <multipartIdentifier>;
```

## Arguments {#arguments}

__*time_value1*__  
The later time value, in any format the date and time functions accept.

__*time_value2*__  
The earlier time value.

## Return Value(s) {#return-values}
Returns a string, negative when *time_value1* is earlier than *time_value2*.  The result is `NULL` for an invalid time value.

* * *

## Examples {#examples}

### Differences between time values {#differences-between-time-values}

The month part depends on the calendar, so the reversed difference is not the same magnitude:

```sql
SELECT TIMEDIFF('2024-03-01', '2024-01-15') AS a,
TIMEDIFF('2024-01-15', '2024-03-01') AS b,
TIMEDIFF('2024-01-01 12:00:00', '2024-01-01 09:30:15') AS c;
```

```
|--------------------------|--------------------------|--------------------------|
|            a             |            b             |            c             |
|--------------------------|--------------------------|--------------------------|
| +0000-01-15 00:00:00.000 | -0000-01-17 00:00:00.000 | +0000-00-00 02:29:45.000 |
|--------------------------|--------------------------|--------------------------|
```

### Age of a resource {#age-of-a-resource}

The following query shows how long after creation each repository in a GitHub organization last received a push:

```sql
SELECT name, TIMEDIFF(pushed_at, created_at) AS active_for
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

For more information, see [https://www.sqlite.org/lang_datefunc.html](https://www.sqlite.org/lang_datefunc.html)
