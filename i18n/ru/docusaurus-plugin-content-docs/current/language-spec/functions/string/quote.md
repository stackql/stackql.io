---
title: QUOTE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - инвентаризация облачных ресурсов
description: "Функция QUOTE в StackQL: текст значения в виде SQL-литерала; строки заключаются в одинарные кавычки, а кавычки внутри них удваиваются."
image: "/img/stackql-featured-image.png"
---
Возвращает текст значения в виде SQL-литерала: строки заключаются в одинарные кавычки, а одинарные кавычки внутри них удваиваются, числа возвращаются как есть, а `NULL` возвращается в виде слова `NULL`.

См. также:  
[[` SELECT `]](/language-spec/select) [[` JSON_QUOTE `]](/language-spec/functions/json/json_quote)

* * * 

## Синтаксис {#syntax}

```sql
SELECT QUOTE(value) FROM <multipartIdentifier>;
```

## Аргументы {#arguments}

__*value*__  
Любое значение.

## Возвращаемое значение {#return-values}
Возвращает строку.

* * *

## Примеры {#examples}

### Представление значений в виде SQL-литералов {#quote-values-as-sql-literals}

Следующий запрос получает SQL-литералы для строки с апострофом, числа и `NULL`:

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

Подробнее см. [https://www.sqlite.org/lang_corefunc.html#quote](https://www.sqlite.org/lang_corefunc.html#quote)
