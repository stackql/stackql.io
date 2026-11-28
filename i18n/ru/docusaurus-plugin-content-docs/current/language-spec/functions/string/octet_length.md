---
title: OCTET_LENGTH
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - инвентаризация облачных ресурсов
description: "Функция OCTET_LENGTH в StackQL: число байтов в кодировке UTF-8 строки."
image: "/img/stackql-featured-image.png"
---
Возвращает число байтов в закодированной строке, тогда как функция [`LENGTH`](/language-spec/functions/string/length) считает символы.

См. также:  
[[` SELECT `]](/language-spec/select) [[` LENGTH `]](/language-spec/functions/string/length)

* * * 

## Синтаксис {#syntax}

```sql
SELECT OCTET_LENGTH(string) FROM <multipartIdentifier>;
```

## Аргументы {#arguments}

__*string*__  
Строка или BLOB.  Для числа измеряется его текстовая форма.

## Возвращаемое значение {#return-values}
Возвращает целое число.  Если *string* имеет значение `NULL`, результат - `NULL`.

* * *

## Примеры {#examples}

### Символы и байты {#characters-and-bytes}

Символ с диакритическим знаком занимает в UTF-8 два байта:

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

Подробнее см. [https://www.sqlite.org/lang_corefunc.html#octet_length](https://www.sqlite.org/lang_corefunc.html#octet_length)
