---
title: UNICODE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - інвентаризація хмарних ресурсів
description: "Функція UNICODE у StackQL: кодова точка Unicode першого символу рядка."
image: "/img/stackql-featured-image.png"
---
Повертає числову кодову точку Unicode першого символу рядка.

Див. також:  
[[` SELECT `]](/language-spec/select) [[` CHAR `]](/language-spec/functions/string/char)

* * * 

## Синтаксис {#syntax}

```sql
SELECT UNICODE(string) FROM <multipartIdentifier>;
```

## Аргументи {#arguments}

__*string*__  
Рядок.

## Значення, що повертається {#return-values}
Повертає ціле число.  Для `NULL` або порожнього рядка результатом є `NULL`.

* * *

## Приклади {#examples}

### Кодова точка першого символу {#code-point-of-the-first-character}

Наведений нижче запит повертає кодові точки `S` і `é`:

```sql
SELECT UNICODE('StackQL') AS a, UNICODE('é') AS b;
```

```
|----|-----|
| a  |  b  |
|----|-----|
| 83 | 233 |
|----|-----|
```

Докладніше див. [https://www.sqlite.org/lang_corefunc.html#unicode](https://www.sqlite.org/lang_corefunc.html#unicode)
