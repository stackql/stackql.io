---
title: JSON_ARRAY
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - инвентаризация облачных ресурсов
description: "Функция JSON_ARRAY в StackQL: построение JSON-массива из списка значений."
image: "/img/stackql-featured-image.png"
---
Возвращает JSON-массив, элементами которого являются аргументы функции.  Строки становятся JSON-строками, числа - JSON-числами, а `NULL` - JSON-значением `null`; JSON-значение, полученное от другой JSON-функции, встраивается как JSON, а не как строка.

См. также:  
[[` SELECT `]](/language-spec/select) [[` JSON_OBJECT `]](/language-spec/functions/json/json_object) [[` JSON_GROUP_ARRAY `]](/language-spec/functions/json/json_group_array)

* * * 

## Синтаксис {#syntax}

```sql
SELECT JSON_ARRAY([value, ...]) FROM <multipartIdentifier>;
```

## Аргументы {#arguments}

__*value*__  
Ноль или более значений.

## Возвращаемое значение {#return-values}
Возвращает строку с JSON-массивом.

* * *

## Примеры {#examples}

### Построение массива из литералов {#build-an-array-from-literals}

Последний элемент встраивается как массив, так как он получен от функции `JSON`:

```sql
SELECT JSON_ARRAY(1, 2.5, 'three', NULL, JSON('[4]')) AS v;
```

```
|----------------------------|
|             v              |
|----------------------------|
| [1,2.5,"three",null,[4]]   |
|----------------------------|
```

### Построение массива из столбцов {#build-an-array-from-columns}

Следующий запрос возвращает имя, число звезд и число форков каждого репозитория организации GitHub в виде одного массива:

```sql
SELECT name, JSON_ARRAY(name, stargazers_count, forks_count) AS stats
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Подробнее см. [https://www.sqlite.org/json1.html#jarray](https://www.sqlite.org/json1.html#jarray)
