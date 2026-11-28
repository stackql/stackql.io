---
title: CONCAT
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - інвентаризація хмарних ресурсів
description: "Функція CONCAT у StackQL: об'єднання будь-якої кількості значень в один рядок із пропуском аргументів NULL."
image: "/img/stackql-featured-image.png"
---
Конкатенує аргументи в один рядок.  Аргументи `NULL` пропускаються, на відміну від [оператора `||`](/language-spec/functions/string/concatenation), який повертає `NULL`, якщо будь-який з операндів має значення `NULL`.

Див. також:  
[[` SELECT `]](/language-spec/select) [[` CONCAT_WS `]](/language-spec/functions/string/concat_ws) [[ Конкатенація ]](/language-spec/functions/string/concatenation)

* * * 

## Синтаксис {#syntax}

```sql
SELECT CONCAT(value [, value ...]) FROM <multipartIdentifier>;
```

## Аргументи {#arguments}

__*value*__  
Один або кілька виразів.  Числа перетворюються на текст.

## Значення, що повертається {#return-values}
Повертає рядок.  Якщо всі аргументи мають значення `NULL`, результатом є порожній рядок.

* * *

## Приклади {#examples}

### Пропуск значень NULL {#skip-null-values}

Аргумент `NULL` нічого не додає до результату:

```sql
SELECT CONCAT('stackql', '-', NULL, 'labs') AS v;
```

```
|--------------|
|      v       |
|--------------|
| stackql-labs |
|--------------|
```

### Побудова мітки зі стовпців {#build-a-label-from-columns}

Наведений нижче запит позначає кожен репозиторій в організації GitHub міткою з його основною мовою:

```sql
SELECT name, CONCAT(name, ' (', language, ')') AS label
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Докладніше див. [https://www.sqlite.org/lang_corefunc.html#concat](https://www.sqlite.org/lang_corefunc.html#concat)
