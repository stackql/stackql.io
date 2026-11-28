---
title: TYPEOF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - инвентаризация облачных ресурсов
description: "Функция TYPEOF в StackQL: тип хранения значения - null, integer, real, text или blob."
image: "/img/stackql-featured-image.png"
---
Возвращает тип хранения значения: `null`, `integer`, `real`, `text` или `blob`.  Поля с объектами и массивами из ответов провайдеров хранятся как JSON-текст, поэтому для них функция возвращает `text`.

См. также:  
[[` SELECT `]](/language-spec/select) [[ Типы данных ]](/language-spec/data-types) [[` JSON_TYPE `]](/language-spec/functions/json/json_type)

* * * 

## Синтаксис {#syntax}

```sql
SELECT TYPEOF(expression) FROM <multipartIdentifier>;
```

## Аргументы {#arguments}

__*expression*__  
Любое выражение.

## Возвращаемое значение {#return-values}
Возвращает строку.

* * *

## Примеры {#examples}

### Типы литеральных значений {#types-of-literal-values}

Для каждого литерала возвращается его собственный тип:

```sql
SELECT TYPEOF(42) AS i, TYPEOF(4.2) AS r, TYPEOF('42') AS t, TYPEOF(NULL) AS n, TYPEOF(x'00') AS b;
```

```
|------|---------|------|------|------|
|  b   |    i    |  n   |  r   |  t   |
|------|---------|------|------|------|
| blob | integer | null | real | text |
|------|---------|------|------|------|
```

### Типы полей провайдера {#types-of-provider-fields}

Следующий запрос показывает типы целочисленного поля, поля с массивом и поля с объектом, которое в строках репозиториев GitHub иногда отсутствует:

```sql
SELECT name,
TYPEOF(stargazers_count) AS stars_type,
TYPEOF(topics) AS topics_type,
TYPEOF(license) AS license_type
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Подробнее см. [https://www.sqlite.org/lang_corefunc.html#typeof](https://www.sqlite.org/lang_corefunc.html#typeof)
