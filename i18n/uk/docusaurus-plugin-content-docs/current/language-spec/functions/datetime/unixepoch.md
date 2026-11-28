---
title: UNIXEPOCH
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - інвентаризація хмарних ресурсів
description: "Функція UNIXEPOCH у StackQL: перетворення значення часу з необов'язковими модифікаторами на кількість секунд від 1970-01-01 00:00:00 UTC."
image: "/img/stackql-featured-image.png"
---
Повертає значення часу як кількість секунд від 1970-01-01 00:00:00 UTC (позначку часу Unix) після застосування модифікаторів, якщо їх задано.

Див. також:  
[[` SELECT `]](/language-spec/select) [[` DATETIME `]](/language-spec/functions/datetime/datetime-fn) [[` TIMEDIFF `]](/language-spec/functions/datetime/timediff)

* * * 

## Синтаксис {#syntax}

```sql
SELECT UNIXEPOCH(time_value [, modifier ...]) FROM <multipartIdentifier>;
```

## Аргументи {#arguments}

__*time_value*__  
Значення часу в будь-якому форматі, який приймають функції дати й часу, наприклад `2024-01-01 00:00:00`, позначка часу ISO 8601 на зразок `2024-01-01T00:00:00Z` або `now`.

__*modifier*__  
Необов'язкові [модифікатори дати](/language-spec/functions/datetime/date_modifiers), наприклад `+1 day` або `-365 days`.  Модифікатор `subsec` зберігає дробову частину секунд.

## Значення, що повертається {#return-values}
Повертає ціле число або, з `subsec`, число з рухомою комою.  Для недопустимого значення часу результатом є `NULL`.

* * *

## Приклади {#examples}

### Перетворення значень часу {#convert-time-values}

Перші два значення - той самий момент часу у двох форматах; третє додає один день:

```sql
SELECT UNIXEPOCH('2024-01-01 00:00:00') AS a,
UNIXEPOCH('2024-01-01T00:00:00Z') AS b,
UNIXEPOCH('2024-01-01', '+1 day') AS c;
```

```
|------------|------------|------------|
|     a      |     b      |     c      |
|------------|------------|------------|
| 1704067200 | 1704067200 | 1704153600 |
|------------|------------|------------|
```

### Фільтрування рядків за віком {#filter-rows-by-age}

Наведений нижче запит повертає репозиторії в організації GitHub, у які надсилали зміни (push) протягом останнього року:

```sql
SELECT name
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND UNIXEPOCH(pushed_at) > UNIXEPOCH('now', '-365 days');
```

Докладніше див. [https://www.sqlite.org/lang_datefunc.html](https://www.sqlite.org/lang_datefunc.html)
