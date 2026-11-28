---
title: PRINTF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - инвентаризация облачных ресурсов
description: "Функция PRINTF в StackQL: форматирование значений в строку по строке формата в стиле printf языка C."
image: "/img/stackql-featured-image.png"
---
Форматирует аргументы в строку в соответствии со строкой формата в стиле `printf` языка C.

См. также:  
[[` SELECT `]](/language-spec/select) [[` CONCAT `]](/language-spec/functions/string/concat)

* * * 

## Синтаксис {#syntax}

```sql
SELECT PRINTF(format [, value ...]) FROM <multipartIdentifier>;
```

## Аргументы {#arguments}

__*format*__  
Строка формата.  Поддерживаются преобразования `%d` (целое число), `%f` (число с плавающей запятой, например `%.2f`), `%s` (строка), `%x` (шестнадцатеричное число), `%q` (строка, заключенная в кавычки по правилам SQL) и `%%` (литеральный знак процента) с необязательными флагами, шириной и точностью, например `%-30s` или `%08d`.

__*value*__  
Значения, подставляемые в преобразования по порядку.

> StackQL принимает только `PRINTF`; псевдоним `FORMAT`, который также есть в SQLite, синтаксический анализатор StackQL не принимает.

## Возвращаемое значение {#return-values}
Возвращает строку.

* * *

## Примеры {#examples}

### Форматирование чисел {#format-numbers}

Следующий запрос округляет число до двух знаков после запятой и добавляет литеральный знак процента, дополняет целое число нулями и выводит число в шестнадцатеричном виде:

```sql
SELECT PRINTF('%.2f%%', 12.3456) AS pct, PRINTF('%08d', 42) AS padded, PRINTF('%x', 255) AS hex;
```

```
|-----|----------|--------|
| hex |  padded  |  pct   |
|-----|----------|--------|
| ff  | 00000042 | 12.35% |
|-----|----------|--------|
```

### Выравнивание столбцов в текстовом отчете {#align-columns-in-a-text-report}

Следующий запрос дополняет имена репозиториев до фиксированной ширины и выравнивает число звезд по правому краю:

```sql
SELECT PRINTF('%-35s %5d stars', name, stargazers_count) AS line
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Подробнее см. [https://www.sqlite.org/printf.html](https://www.sqlite.org/printf.html)
