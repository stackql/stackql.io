---
title: JSON
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - инвентаризация облачных ресурсов
description: "Функция JSON в StackQL: проверка допустимости JSON-значения и его возврат в каноническом минифицированном виде; принимает входные данные JSON5."
image: "/img/stackql-featured-image.png"
---
Проверяет, что аргумент - допустимый JSON, и возвращает его в каноническом минифицированном виде.  Входные данные JSON5, например ключи без кавычек, принимаются и преобразуются в стандартный JSON.

См. также:  
[[` SELECT `]](/language-spec/select) [[` JSON_VALID `]](/language-spec/functions/json/json_valid) [[` JSON_PRETTY `]](/language-spec/functions/json/json_pretty)

* * * 

## Синтаксис {#syntax}

```sql
SELECT JSON(json_value) FROM <multipartIdentifier>;
```

## Аргументы {#arguments}

__*json_value*__  
JSON-строка или строка JSON5.

## Возвращаемое значение {#return-values}
Возвращает JSON-строку.  Для аргумента, который не является допустимым JSON или JSON5, функция выдает ошибку; чтобы сначала проверить значение, используйте [`JSON_VALID`](/language-spec/functions/json/json_valid).

* * *

## Примеры {#examples}

### Минификация JSON-значения {#minify-a-json-value}

Пробельные символы удаляются:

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

### Преобразование JSON5 в JSON {#convert-json5-to-json}

В результате ключ без кавычек заключается в кавычки:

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

Подробнее см. [https://www.sqlite.org/json1.html#jmini](https://www.sqlite.org/json1.html#jmini)
