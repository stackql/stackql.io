---
title: SOUNDEX
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - инвентаризация облачных ресурсов
description: "Функция SOUNDEX в StackQL: четырехсимвольный код Soundex строки для сопоставления имен, которые звучат похоже."
image: "/img/stackql-featured-image.png"
---
Возвращает четырехсимвольный код Soundex строки, чтобы можно было сопоставлять имена, которые звучат похоже в английском языке, например `Robert` и `Rupert`.

См. также:  
[[` SELECT `]](/language-spec/select) [[` LOWER `]](/language-spec/functions/string/lower)

* * * 

## Синтаксис {#syntax}

```sql
SELECT SOUNDEX(string) FROM <multipartIdentifier>;
```

## Аргументы {#arguments}

__*string*__  
Строка.

## Возвращаемое значение {#return-values}
Возвращает четырехсимвольную строку: букву, за которой следуют три цифры.  Для `NULL` или строки без букв ASCII результат - `?000`.

* * *

## Примеры {#examples}

### Сравнение имен по звучанию {#compare-names-by-sound}

У `Robert` и `Rupert` одинаковый код:

```sql
SELECT SOUNDEX('Robert') AS a, SOUNDEX('Rupert') AS b, SOUNDEX('Tymczak') AS c;
```

```
|------|------|------|
|  a   |  b   |  c   |
|------|------|------|
| R163 | R163 | T522 |
|------|------|------|
```

Подробнее см. [https://www.sqlite.org/lang_corefunc.html#soundex](https://www.sqlite.org/lang_corefunc.html#soundex)
