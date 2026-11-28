---
title: CONCAT
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - инвентаризация облачных ресурсов
description: "Функция CONCAT в StackQL: объединение любого числа значений в одну строку с пропуском аргументов NULL."
image: "/img/stackql-featured-image.png"
---
Конкатенирует аргументы в одну строку.  Аргументы `NULL` пропускаются, в отличие от [оператора `||`](/language-spec/functions/string/concatenation), который возвращает `NULL`, если любой из операндов равен `NULL`.

См. также:  
[[` SELECT `]](/language-spec/select) [[` CONCAT_WS `]](/language-spec/functions/string/concat_ws) [[ Конкатенация ]](/language-spec/functions/string/concatenation)

* * * 

## Синтаксис {#syntax}

```sql
SELECT CONCAT(value [, value ...]) FROM <multipartIdentifier>;
```

## Аргументы {#arguments}

__*value*__  
Одно или несколько выражений.  Числа преобразуются в текст.

## Возвращаемое значение {#return-values}
Возвращает строку.  Если все аргументы равны `NULL`, результат - пустая строка.

* * *

## Примеры {#examples}

### Пропуск значений NULL {#skip-null-values}

Аргумент `NULL` ничего не добавляет к результату:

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

### Построение метки из столбцов {#build-a-label-from-columns}

Следующий запрос формирует для каждого репозитория организации GitHub метку с его основным языком:

```sql
SELECT name, CONCAT(name, ' (', language, ')') AS label
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Подробнее см. [https://www.sqlite.org/lang_corefunc.html#concat](https://www.sqlite.org/lang_corefunc.html#concat)
