---
title: OCTET_LENGTH
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - інвентаризація хмарних ресурсів
description: "Функція OCTET_LENGTH у StackQL: кількість байтів у кодуванні UTF-8 рядка."
image: "/img/stackql-featured-image.png"
---
Повертає кількість байтів у кодуванні рядка, тоді як [`LENGTH`](/language-spec/functions/string/length) рахує символи.

Див. також:  
[[` SELECT `]](/language-spec/select) [[` LENGTH `]](/language-spec/functions/string/length)

* * * 

## Синтаксис {#syntax}

```sql
SELECT OCTET_LENGTH(string) FROM <multipartIdentifier>;
```

## Аргументи {#arguments}

__*string*__  
Рядок або BLOB.  Для числа вимірюється його текстова форма.

## Значення, що повертається {#return-values}
Повертає ціле число.  Якщо *string* має значення `NULL`, результатом є `NULL`.

* * *

## Приклади {#examples}

### Символи й байти {#characters-and-bytes}

Символ із діакритичним знаком займає в UTF-8 два байти:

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

Докладніше див. [https://www.sqlite.org/lang_corefunc.html#octet_length](https://www.sqlite.org/lang_corefunc.html#octet_length)
