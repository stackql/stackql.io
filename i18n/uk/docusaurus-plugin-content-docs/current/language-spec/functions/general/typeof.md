---
title: TYPEOF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - інвентаризація хмарних ресурсів
description: "Функція TYPEOF у StackQL: тип зберігання значення, одне з null, integer, real, text або blob."
image: "/img/stackql-featured-image.png"
---
Повертає тип зберігання значення: `null`, `integer`, `real`, `text` або `blob`.  Поля з об'єктами й масивами з відповідей провайдерів зберігаються як текст JSON, тому для них повертається `text`.

Див. також:  
[[` SELECT `]](/language-spec/select) [[ Типи даних ]](/language-spec/data-types) [[` JSON_TYPE `]](/language-spec/functions/json/json_type)

* * * 

## Синтаксис {#syntax}

```sql
SELECT TYPEOF(expression) FROM <multipartIdentifier>;
```

## Аргументи {#arguments}

__*expression*__  
Будь-який вираз.

## Значення, що повертається {#return-values}
Повертає рядок.

* * *

## Приклади {#examples}

### Типи літеральних значень {#types-of-literal-values}

Кожен літерал повертає власний тип:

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

### Типи полів провайдера {#types-of-provider-fields}

Наведений нижче запит показує типи цілочисельного поля, поля з масивом і поля з об'єктом, якого іноді немає в рядках репозиторіїв GitHub:

```sql
SELECT name,
TYPEOF(stargazers_count) AS stars_type,
TYPEOF(topics) AS topics_type,
TYPEOF(license) AS license_type
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Докладніше див. [https://www.sqlite.org/lang_corefunc.html#typeof](https://www.sqlite.org/lang_corefunc.html#typeof)
