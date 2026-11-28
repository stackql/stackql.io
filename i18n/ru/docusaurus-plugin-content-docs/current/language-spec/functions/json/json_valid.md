---
title: JSON_VALID
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - инвентаризация облачных ресурсов
description: "Функции JSON_VALID и JSON_ERROR_POSITION в StackQL: проверка того, является ли значение допустимым JSON, и поиск первой синтаксической ошибки."
image: "/img/stackql-featured-image.png"
---
Проверяет, является ли строка правильно сформированным JSON.  Функция `JSON_ERROR_POSITION` вместо этого возвращает позицию первой синтаксической ошибки.

См. также:  
[[` SELECT `]](/language-spec/select) [[` JSON `]](/language-spec/functions/json/json-fn) [[` JSON_TYPE `]](/language-spec/functions/json/json_type)

* * * 

## Синтаксис {#syntax}

```sql
SELECT JSON_VALID(value) FROM <multipartIdentifier>;
SELECT JSON_ERROR_POSITION(value) FROM <multipartIdentifier>;
```

## Аргументы {#arguments}

__*value*__  
Проверяемая строка.

## Возвращаемое значение {#return-values}
Функция `JSON_VALID` возвращает `1` для правильно сформированного JSON (RFC 8259) и `0` в остальных случаях, в том числе для JSON5, например с ключами без кавычек; для `NULL` результат - `NULL`.  Функция `JSON_ERROR_POSITION` возвращает `0` для допустимого JSON, а в противном случае - позицию первой ошибки (символы нумеруются с единицы).

* * *

## Примеры {#examples}

### Проверка значений {#test-values}

Во втором значении ключ не заключен в кавычки, поэтому оно не является допустимым JSON:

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

### Поиск синтаксической ошибки {#locate-a-syntax-error}

Во втором значении после двоеточия отсутствует значение:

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

Подробнее см. [https://www.sqlite.org/json1.html#jvalid](https://www.sqlite.org/json1.html#jvalid)
