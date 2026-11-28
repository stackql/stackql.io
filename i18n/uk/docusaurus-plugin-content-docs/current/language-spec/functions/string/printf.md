---
title: PRINTF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - інвентаризація хмарних ресурсів
description: "Функція PRINTF у StackQL: форматування значень у рядок за рядком формату в стилі printf мови C."
image: "/img/stackql-featured-image.png"
---
Форматує аргументи в рядок відповідно до рядка формату в стилі `printf` мови C.

Див. також:  
[[` SELECT `]](/language-spec/select) [[` CONCAT `]](/language-spec/functions/string/concat)

* * * 

## Синтаксис {#syntax}

```sql
SELECT PRINTF(format [, value ...]) FROM <multipartIdentifier>;
```

## Аргументи {#arguments}

__*format*__  
Рядок формату.  Перетворення включають `%d` (ціле число), `%f` (число з рухомою комою, наприклад `%.2f`), `%s` (рядок), `%x` (шістнадцяткове число), `%q` (рядок, узятий у лапки за правилами SQL) і `%%` (літеральний знак відсотка), з необов'язковими прапорцями, шириною й точністю, наприклад `%-30s` або `%08d`.

__*value*__  
Значення, що по черзі підставляються в перетворення.

> StackQL приймає лише `PRINTF`; псевдонім `FORMAT`, який також надає SQLite, синтаксичний аналізатор StackQL не приймає.

## Значення, що повертається {#return-values}
Повертає рядок.

* * *

## Приклади {#examples}

### Форматування чисел {#format-numbers}

Наведений нижче запит округлює число до двох десяткових знаків і додає літеральний знак відсотка, доповнює ціле число нулями й виводить число в шістнадцятковому вигляді:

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

### Вирівнювання стовпців у текстовому звіті {#align-columns-in-a-text-report}

Наведений нижче запит доповнює імена репозиторіїв до фіксованої ширини й вирівнює кількість їхніх зірок праворуч:

```sql
SELECT PRINTF('%-35s %5d stars', name, stargazers_count) AS line
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Докладніше див. [https://www.sqlite.org/printf.html](https://www.sqlite.org/printf.html)
