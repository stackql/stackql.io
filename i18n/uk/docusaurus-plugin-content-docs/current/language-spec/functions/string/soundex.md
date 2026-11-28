---
title: SOUNDEX
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - інвентаризація хмарних ресурсів
description: "Функція SOUNDEX у StackQL: чотирисимвольний код Soundex рядка для зіставлення імен, що звучать схоже."
image: "/img/stackql-featured-image.png"
---
Повертає чотирисимвольний код Soundex рядка, щоб можна було зіставляти імена, що звучать схоже англійською мовою, наприклад `Robert` і `Rupert`.

Див. також:  
[[` SELECT `]](/language-spec/select) [[` LOWER `]](/language-spec/functions/string/lower)

* * * 

## Синтаксис {#syntax}

```sql
SELECT SOUNDEX(string) FROM <multipartIdentifier>;
```

## Аргументи {#arguments}

__*string*__  
Рядок.

## Значення, що повертається {#return-values}
Повертає рядок із чотирьох символів: літеру, за якою йдуть три цифри.  Для `NULL` або для рядка без літер ASCII результатом є `?000`.

* * *

## Приклади {#examples}

### Порівняння імен за звучанням {#compare-names-by-sound}

`Robert` і `Rupert` мають однаковий код:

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

Докладніше див. [https://www.sqlite.org/lang_corefunc.html#soundex](https://www.sqlite.org/lang_corefunc.html#soundex)
