---
title: JSON_ARRAY
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - інвентаризація хмарних ресурсів
description: "Функція JSON_ARRAY у StackQL: побудова масиву JSON зі списку значень."
image: "/img/stackql-featured-image.png"
---
Повертає масив JSON, елементами якого є передані аргументи.  Рядки стають рядками JSON, числа - числами JSON, а `NULL` - значенням JSON `null`; значення JSON, створене іншою функцією JSON, вбудовується як JSON, а не як рядок.

Див. також:  
[[` SELECT `]](/language-spec/select) [[` JSON_OBJECT `]](/language-spec/functions/json/json_object) [[` JSON_GROUP_ARRAY `]](/language-spec/functions/json/json_group_array)

* * * 

## Синтаксис {#syntax}

```sql
SELECT JSON_ARRAY([value, ...]) FROM <multipartIdentifier>;
```

## Аргументи {#arguments}

__*value*__  
Нуль або більше значень.

## Значення, що повертається {#return-values}
Повертає рядок із масивом JSON.

* * *

## Приклади {#examples}

### Побудова масиву з літералів {#build-an-array-from-literals}

Останній елемент вбудовано як масив, оскільки його повертає функція `JSON`:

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

### Побудова масиву зі стовпців {#build-an-array-from-columns}

Наведений нижче запит повертає ім'я, кількість зірок і кількість форків кожного репозиторію в організації GitHub як один масив:

```sql
SELECT name, JSON_ARRAY(name, stargazers_count, forks_count) AS stats
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Докладніше див. [https://www.sqlite.org/json1.html#jarray](https://www.sqlite.org/json1.html#jarray)
