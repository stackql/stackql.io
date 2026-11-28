---
title: JSON_VALID
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - інвентаризація хмарних ресурсів
description: "Функції JSON_VALID і JSON_ERROR_POSITION у StackQL: перевірка, чи є значення допустимим JSON, і визначення позиції першої синтаксичної помилки."
image: "/img/stackql-featured-image.png"
---
Перевіряє, чи є рядок правильно сформованим JSON.  Натомість `JSON_ERROR_POSITION` повертає позицію першої синтаксичної помилки.

Див. також:  
[[` SELECT `]](/language-spec/select) [[` JSON `]](/language-spec/functions/json/json-fn) [[` JSON_TYPE `]](/language-spec/functions/json/json_type)

* * * 

## Синтаксис {#syntax}

```sql
SELECT JSON_VALID(value) FROM <multipartIdentifier>;
SELECT JSON_ERROR_POSITION(value) FROM <multipartIdentifier>;
```

## Аргументи {#arguments}

__*value*__  
Рядок, який потрібно перевірити.

## Значення, що повертається {#return-values}
`JSON_VALID` повертає `1` для правильно сформованого JSON (RFC 8259) і `0` в іншому разі, зокрема для JSON5, наприклад із ключами без лапок; для `NULL` результатом є `NULL`.  `JSON_ERROR_POSITION` повертає `0` для допустимого JSON, а інакше - позицію символу першої помилки, відлічувану від одиниці.

* * *

## Приклади {#examples}

### Перевірка значень {#test-values}

Друге значення має ключ без лапок, тому воно не є допустимим JSON:

```sql
SELECT JSON_VALID('{"a": 1}') AS a, JSON_VALID('{a: 1}') AS b, JSON_VALID(NULL) AS c;
```

```
|---|---|------|
| a | b |  c   |
|---|---|------|
| 1 | 0 | null |
|---|---|------|
```

### Визначення позиції синтаксичної помилки {#locate-a-syntax-error}

У другому значенні бракує значення після двокрапки:

```sql
SELECT JSON_ERROR_POSITION('{"a": 1}') AS a, JSON_ERROR_POSITION('{"a": }') AS b;
```

```
|---|---|
| a | b |
|---|---|
| 0 | 6 |
|---|---|
```

Докладніше див. [https://www.sqlite.org/json1.html#jvalid](https://www.sqlite.org/json1.html#jvalid)
