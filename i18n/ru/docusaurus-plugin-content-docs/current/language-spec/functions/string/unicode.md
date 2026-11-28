---
title: UNICODE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - инвентаризация облачных ресурсов
description: "Функция UNICODE в StackQL: кодовая точка Юникода первого символа строки."
image: "/img/stackql-featured-image.png"
---
Возвращает числовую кодовую точку Юникода первого символа строки.

См. также:  
[[` SELECT `]](/language-spec/select) [[` CHAR `]](/language-spec/functions/string/char)

* * * 

## Синтаксис {#syntax}

```sql
SELECT UNICODE(string) FROM <multipartIdentifier>;
```

## Аргументы {#arguments}

__*string*__  
Строка.

## Возвращаемое значение {#return-values}
Возвращает целое число.  Для `NULL` или пустой строки результат - `NULL`.

* * *

## Примеры {#examples}

### Кодовая точка первого символа {#code-point-of-the-first-character}

Следующий запрос возвращает кодовые точки символов `S` и `é`:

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

Подробнее см. [https://www.sqlite.org/lang_corefunc.html#unicode](https://www.sqlite.org/lang_corefunc.html#unicode)
