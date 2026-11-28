---
title: JSON_QUOTE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - інвентаризація хмарних ресурсів
description: "Функція JSON_QUOTE у StackQL: перетворення значення SQL на значення JSON, рядки беруться в лапки й екрануються."
image: "/img/stackql-featured-image.png"
---
Перетворює значення SQL на значення JSON: рядок береться в подвійні лапки з екрануванням спеціальних символів, число повертається як число JSON, а `NULL` - як JSON `null`.

Див. також:  
[[` SELECT `]](/language-spec/select) [[` QUOTE `]](/language-spec/functions/string/quote) [[` JSON_OBJECT `]](/language-spec/functions/json/json_object)

* * * 

## Синтаксис {#syntax}

```sql
SELECT JSON_QUOTE(value) FROM <multipartIdentifier>;
```

## Аргументи {#arguments}

__*value*__  
Рядок, число або `NULL`.

## Значення, що повертається {#return-values}
Повертає значення JSON як рядок.

* * *

## Приклади {#examples}

### Перетворення значень на JSON {#quote-values-as-json}

Вкладені подвійні лапки екрануються:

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

Докладніше див. [https://www.sqlite.org/json1.html#jquote](https://www.sqlite.org/json1.html#jquote)
