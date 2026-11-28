---
title: JSON_ARRAY_INSERT
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - інвентаризація хмарних ресурсів
description: "Функція JSON_ARRAY_INSERT у StackQL: вставлення значень у масив JSON у задані позиції зі зсувом наступних елементів."
image: "/img/stackql-featured-image.png"
---
Вставляє одне або кілька значень у масив JSON у задані позиції.  Наявні елементи в позиції та після неї зсуваються на одне місце праворуч; `$[#]` додає значення в кінець.

Див. також:  
[[` SELECT `]](/language-spec/select) [[` JSON_INSERT `]](/language-spec/functions/json/json_insert) [[` JSON_ARRAY_LENGTH `]](/language-spec/functions/json/json_array_length)

* * * 

## Синтаксис {#syntax}

```sql
SELECT JSON_ARRAY_INSERT(json_array, path, value [, path, value ...]) FROM <multipartIdentifier>;
```

## Аргументи {#arguments}

__*json_array*__  
Значення JSON, що містить масив.

__*path*__  
Шлях JSON до позиції вставлення, наприклад `$[0]`, `$[1]` або `$[#]` (після останнього елемента).

__*value*__  
Значення, що вставляється в цю позицію.

## Значення, що повертається {#return-values}
Повертає змінений рядок JSON.

* * *

## Приклади {#examples}

### Вставлення й додавання в кінець {#insert-and-append}

Перший виклик вставляє значення в другу позицію, другий додає його в кінець:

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

### Додавання на початок поля з масивом {#prepend-to-an-array-field}

Наведений нижче запит додає значення на початок масиву `topics` кожного репозиторію в організації GitHub:

```sql
SELECT name, JSON_ARRAY_INSERT(topics, '$[0]', 'stackql') AS topics
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Докладніше див. [https://www.sqlite.org/json1.html#jarrayins](https://www.sqlite.org/json1.html#jarrayins)
