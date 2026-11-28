---
title: TIMEDIFF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - інвентаризація хмарних ресурсів
description: "Функція TIMEDIFF у StackQL: різниця між двома значеннями часу як рядок зі знаком, що містить роки, місяці, дні й час."
image: "/img/stackql-featured-image.png"
---
Повертає різницю між двома значеннями часу як рядок у формі `(+|-)YYYY-MM-DD HH:MM:SS.SSS` - проміжок часу, який потрібно додати до другого значення, щоб отримати перше.

Див. також:  
[[` SELECT `]](/language-spec/select) [[` JULIANDAY `]](/language-spec/functions/datetime/julianday) [[` UNIXEPOCH `]](/language-spec/functions/datetime/unixepoch)

* * * 

## Синтаксис {#syntax}

```sql
SELECT TIMEDIFF(time_value1, time_value2) FROM <multipartIdentifier>;
```

## Аргументи {#arguments}

__*time_value1*__  
Пізніше значення часу в будь-якому форматі, який приймають функції дати й часу.

__*time_value2*__  
Раніше значення часу.

## Значення, що повертається {#return-values}
Повертає рядок, від'ємний, якщо *time_value1* раніше за *time_value2*.  Для недопустимого значення часу результатом є `NULL`.

* * *

## Приклади {#examples}

### Різниця між значеннями часу {#differences-between-time-values}

Частина з місяцями залежить від календаря, тому різниця у зворотному порядку має іншу величину:

```sql
SELECT TIMEDIFF('2024-03-01', '2024-01-15') AS a,
TIMEDIFF('2024-01-15', '2024-03-01') AS b,
TIMEDIFF('2024-01-01 12:00:00', '2024-01-01 09:30:15') AS c;
```

```
|--------------------------|--------------------------|--------------------------|
|            a             |            b             |            c             |
|--------------------------|--------------------------|--------------------------|
| +0000-01-15 00:00:00.000 | -0000-01-17 00:00:00.000 | +0000-00-00 02:29:45.000 |
|--------------------------|--------------------------|--------------------------|
```

### Вік ресурсу {#age-of-a-resource}

Наведений нижче запит показує, скільки часу минуло від створення кожного репозиторію в організації GitHub до останнього надсилання змін (push) у нього:

```sql
SELECT name, TIMEDIFF(pushed_at, created_at) AS active_for
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Докладніше див. [https://www.sqlite.org/lang_datefunc.html](https://www.sqlite.org/lang_datefunc.html)
