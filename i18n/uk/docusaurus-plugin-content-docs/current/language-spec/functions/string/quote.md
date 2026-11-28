---
title: QUOTE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - інвентаризація хмарних ресурсів
description: "Функція QUOTE у StackQL: текст значення як літерал SQL, де рядки взято в одинарні лапки, а вкладені лапки подвоєно."
image: "/img/stackql-featured-image.png"
---
Повертає текст значення як літерал SQL: рядки беруться в одинарні лапки з подвоєнням вкладених одинарних лапок, числа повертаються без змін, а `NULL` повертається як слово `NULL`.

Див. також:  
[[` SELECT `]](/language-spec/select) [[` JSON_QUOTE `]](/language-spec/functions/json/json_quote)

* * * 

## Синтаксис {#syntax}

```sql
SELECT QUOTE(value) FROM <multipartIdentifier>;
```

## Аргументи {#arguments}

__*value*__  
Будь-яке значення.

## Значення, що повертається {#return-values}
Повертає рядок.

* * *

## Приклади {#examples}

### Перетворення значень на літерали SQL {#quote-values-as-sql-literals}

Наведений нижче запит перетворює на літерали SQL рядок з апострофом, число й `NULL`:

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

Докладніше див. [https://www.sqlite.org/lang_corefunc.html#quote](https://www.sqlite.org/lang_corefunc.html#quote)
