---
title: JSON_QUOTE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - инвентаризация облачных ресурсов
description: "Функция JSON_QUOTE в StackQL: преобразование SQL-значения в его JSON-представление с заключением строк в кавычки и экранированием."
image: "/img/stackql-featured-image.png"
---
Преобразует SQL-значение в его JSON-представление: строка заключается в двойные кавычки с экранированием специальных символов, число возвращается как JSON-число, а `NULL` - как JSON-значение `null`.

См. также:  
[[` SELECT `]](/language-spec/select) [[` QUOTE `]](/language-spec/functions/string/quote) [[` JSON_OBJECT `]](/language-spec/functions/json/json_object)

* * * 

## Синтаксис {#syntax}

```sql
SELECT JSON_QUOTE(value) FROM <multipartIdentifier>;
```

## Аргументы {#arguments}

__*value*__  
Строка, число или `NULL`.

## Возвращаемое значение {#return-values}
Возвращает JSON-значение в виде строки.

* * *

## Примеры {#examples}

### Представление значений в виде JSON {#quote-values-as-json}

Двойные кавычки внутри строки экранируются:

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

Подробнее см. [https://www.sqlite.org/json1.html#jquote](https://www.sqlite.org/json1.html#jquote)
