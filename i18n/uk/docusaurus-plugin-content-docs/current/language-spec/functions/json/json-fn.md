---
title: JSON
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - інвентаризація хмарних ресурсів
description: "Функція JSON у StackQL: перевірка значення JSON і повернення його в канонічній мінімізованій формі; приймає вхідні дані JSON5."
image: "/img/stackql-featured-image.png"
---
Перевіряє, чи є аргумент допустимим JSON, і повертає його в канонічній мінімізованій формі.  Вхідні дані JSON5, наприклад ключі без лапок, приймаються й перетворюються на стандартний JSON.

Див. також:  
[[` SELECT `]](/language-spec/select) [[` JSON_VALID `]](/language-spec/functions/json/json_valid) [[` JSON_PRETTY `]](/language-spec/functions/json/json_pretty)

* * * 

## Синтаксис {#syntax}

```sql
SELECT JSON(json_value) FROM <multipartIdentifier>;
```

## Аргументи {#arguments}

__*json_value*__  
Рядок JSON або JSON5.

## Значення, що повертається {#return-values}
Повертає рядок JSON.  Для аргументу, що не є допустимим JSON або JSON5, функція видає помилку; щоб спершу перевірити значення, скористайтеся [`JSON_VALID`](/language-spec/functions/json/json_valid).

* * *

## Приклади {#examples}

### Мінімізація значення JSON {#minify-a-json-value}

Пробільні символи видаляються:

```sql
SELECT JSON(' { "a" : [1, 2] } ') AS v;
```

```
|-------------|
|      v      |
|-------------|
| {"a":[1,2]} |
|-------------|
```

### Перетворення JSON5 на JSON {#convert-json5-to-json}

У результаті ключ без лапок береться в лапки:

```sql
SELECT JSON('{a:1}') AS v;
```

```
|---------|
|    v    |
|---------|
| {"a":1} |
|---------|
```

Докладніше див. [https://www.sqlite.org/json1.html#jmini](https://www.sqlite.org/json1.html#jmini)
