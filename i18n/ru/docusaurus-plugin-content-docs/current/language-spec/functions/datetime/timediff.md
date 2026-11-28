---
title: TIMEDIFF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - инвентаризация облачных ресурсов
description: "Функция TIMEDIFF в StackQL: разница между двумя значениями времени в виде строки со знаком, содержащей годы, месяцы, дни и время."
image: "/img/stackql-featured-image.png"
---
Возвращает разницу между двумя значениями времени в виде строки формата `(+|-)YYYY-MM-DD HH:MM:SS.SSS` - промежуток времени, который нужно прибавить ко второму значению, чтобы получить первое.

См. также:  
[[` SELECT `]](/language-spec/select) [[` JULIANDAY `]](/language-spec/functions/datetime/julianday) [[` UNIXEPOCH `]](/language-spec/functions/datetime/unixepoch)

* * * 

## Синтаксис {#syntax}

```sql
SELECT TIMEDIFF(time_value1, time_value2) FROM <multipartIdentifier>;
```

## Аргументы {#arguments}

__*time_value1*__  
Более позднее значение времени в любом формате, который принимают функции даты и времени.

__*time_value2*__  
Более раннее значение времени.

## Возвращаемое значение {#return-values}
Возвращает строку; результат отрицательный, если *time_value1* раньше, чем *time_value2*.  Для недопустимого значения времени результат - `NULL`.

* * *

## Примеры {#examples}

### Разница между значениями времени {#differences-between-time-values}

Число месяцев зависит от календаря, поэтому разница, вычисленная в обратном порядке, отличается по абсолютной величине:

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

### Возраст ресурса {#age-of-a-resource}

Следующий запрос показывает, через какое время после создания в каждый репозиторий организации GitHub в последний раз были отправлены изменения:

```sql
SELECT name, TIMEDIFF(pushed_at, created_at) AS active_for
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Подробнее см. [https://www.sqlite.org/lang_datefunc.html](https://www.sqlite.org/lang_datefunc.html)
