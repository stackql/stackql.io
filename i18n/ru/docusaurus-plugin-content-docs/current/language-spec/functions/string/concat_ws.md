---
title: CONCAT_WS
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - инвентаризация облачных ресурсов
description: "Функция CONCAT_WS в StackQL: объединение значений в одну строку с разделителем между ними и пропуском значений NULL."
image: "/img/stackql-featured-image.png"
---
Конкатенирует все аргументы, кроме первого, в одну строку и вставляет между ними первый аргумент в качестве разделителя.  Значения `NULL` пропускаются вместе со своим разделителем.

См. также:  
[[` SELECT `]](/language-spec/select) [[` CONCAT `]](/language-spec/functions/string/concat) [[ Конкатенация ]](/language-spec/functions/string/concatenation)

* * * 

## Синтаксис {#syntax}

```sql
SELECT CONCAT_WS(separator, value [, value ...]) FROM <multipartIdentifier>;
```

## Аргументы {#arguments}

__*separator*__  
Строка, вставляемая между соседними значениями.

__*value*__  
Одно или несколько выражений.  Числа преобразуются в текст.

## Возвращаемое значение {#return-values}
Возвращает строку.  Если *separator* имеет значение `NULL`, результат - `NULL`.

* * *

## Примеры {#examples}

### Объединение значений с разделителем {#join-values-with-a-separator}

Значение `NULL` и его разделитель не включаются в результат:

```sql
SELECT CONCAT_WS('-', 'a', 'b', NULL, 'c') AS v;
```

```
|-------|
|   v   |
|-------|
| a-b-c |
|-------|
```

### Построение пути из столбцов {#build-a-path-from-columns}

Следующий запрос строит путь `owner/repository/branch` для каждого репозитория организации GitHub:

```sql
SELECT CONCAT_WS('/', 'stackql-labs', name, default_branch) AS repo_path
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Подробнее см. [https://www.sqlite.org/lang_corefunc.html#concat_ws](https://www.sqlite.org/lang_corefunc.html#concat_ws)
