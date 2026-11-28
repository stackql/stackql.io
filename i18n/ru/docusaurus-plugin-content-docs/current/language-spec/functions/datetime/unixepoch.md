---
title: UNIXEPOCH
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - инвентаризация облачных ресурсов
description: "Функция UNIXEPOCH в StackQL: преобразование значения времени с необязательными модификаторами в число секунд с 1970-01-01 00:00:00 UTC."
image: "/img/stackql-featured-image.png"
---
Возвращает значение времени в виде числа секунд, прошедших с 1970-01-01 00:00:00 UTC (метка времени Unix), после применения модификаторов, если они указаны.

См. также:  
[[` SELECT `]](/language-spec/select) [[` DATETIME `]](/language-spec/functions/datetime/datetime-fn) [[` TIMEDIFF `]](/language-spec/functions/datetime/timediff)

* * * 

## Синтаксис {#syntax}

```sql
SELECT UNIXEPOCH(time_value [, modifier ...]) FROM <multipartIdentifier>;
```

## Аргументы {#arguments}

__*time_value*__  
Значение времени в любом формате, который принимают функции даты и времени, например `2024-01-01 00:00:00`, метка времени ISO 8601 вида `2024-01-01T00:00:00Z` или `now`.

__*modifier*__  
Необязательные [модификаторы даты](/language-spec/functions/datetime/date_modifiers), например `+1 day` или `-365 days`.  Модификатор `subsec` сохраняет дробную часть секунд.

## Возвращаемое значение {#return-values}
Возвращает целое число, а с модификатором `subsec` - число с плавающей запятой.  Для недопустимого значения времени результат - `NULL`.

* * *

## Примеры {#examples}

### Преобразование значений времени {#convert-time-values}

Первые два значения - один и тот же момент времени в двух форматах; третье прибавляет один день:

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

### Фильтрация строк по возрасту {#filter-rows-by-age}

Следующий запрос возвращает репозитории организации GitHub, в которые за последний год отправлялись изменения:

```sql
SELECT name
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND UNIXEPOCH(pushed_at) > UNIXEPOCH('now', '-365 days');
```

Подробнее см. [https://www.sqlite.org/lang_datefunc.html](https://www.sqlite.org/lang_datefunc.html)
