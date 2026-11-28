---
title: JSON_ARRAY_INSERT
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - инвентаризация облачных ресурсов
description: "Функция JSON_ARRAY_INSERT в StackQL: вставка значений в JSON-массив в заданные позиции со сдвигом последующих элементов."
image: "/img/stackql-featured-image.png"
---
Вставляет одно или несколько значений в JSON-массив в заданные позиции.  Существующие элементы в этой позиции и после нее сдвигаются на одну позицию вправо; `$[#]` добавляет значение в конец.

См. также:  
[[` SELECT `]](/language-spec/select) [[` JSON_INSERT `]](/language-spec/functions/json/json_insert) [[` JSON_ARRAY_LENGTH `]](/language-spec/functions/json/json_array_length)

* * * 

## Синтаксис {#syntax}

```sql
SELECT JSON_ARRAY_INSERT(json_array, path, value [, path, value ...]) FROM <multipartIdentifier>;
```

## Аргументы {#arguments}

__*json_array*__  
JSON-значение, содержащее массив.

__*path*__  
Путь JSON к позиции вставки, например `$[0]`, `$[1]` или `$[#]` (после последнего элемента).

__*value*__  
Значение, вставляемое в эту позицию.

## Возвращаемое значение {#return-values}
Возвращает измененную JSON-строку.

* * *

## Примеры {#examples}

### Вставка и добавление в конец {#insert-and-append}

Первый вызов вставляет значение во вторую позицию, второй добавляет его в конец:

```sql
SELECT JSON_ARRAY_INSERT('[1, 2, 3]', '$[1]', 'x') AS a,
JSON_ARRAY_INSERT('[1, 2, 3]', '$[#]', 'end') AS b;
```

```
|---------------|-----------------|
|       a       |        b        |
|---------------|-----------------|
| [1,"x",2,3]   | [1,2,3,"end"]   |
|---------------|-----------------|
```

### Добавление в начало поля с массивом {#prepend-to-an-array-field}

Следующий запрос добавляет значение в начало массива `topics` каждого репозитория организации GitHub:

```sql
SELECT name, JSON_ARRAY_INSERT(topics, '$[0]', 'stackql') AS topics
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Подробнее см. [https://www.sqlite.org/json1.html#jarrayins](https://www.sqlite.org/json1.html#jarrayins)
