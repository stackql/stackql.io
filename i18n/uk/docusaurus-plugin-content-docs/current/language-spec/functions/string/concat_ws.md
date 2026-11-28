---
title: CONCAT_WS
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - інвентаризація хмарних ресурсів
description: "Функція CONCAT_WS у StackQL: об'єднання значень в один рядок із роздільником між ними та пропуском значень NULL."
image: "/img/stackql-featured-image.png"
---
Конкатенує аргументи, починаючи з другого, в один рядок, розміщуючи між ними перший аргумент як роздільник.  Значення `NULL` пропускаються разом зі своїм роздільником.

Див. також:  
[[` SELECT `]](/language-spec/select) [[` CONCAT `]](/language-spec/functions/string/concat) [[ Конкатенація ]](/language-spec/functions/string/concatenation)

* * * 

## Синтаксис {#syntax}

```sql
SELECT CONCAT_WS(separator, value [, value ...]) FROM <multipartIdentifier>;
```

## Аргументи {#arguments}

__*separator*__  
Рядок, що розміщується між сусідніми значеннями.

__*value*__  
Один або кілька виразів.  Числа перетворюються на текст.

## Значення, що повертається {#return-values}
Повертає рядок.  Якщо *separator* має значення `NULL`, результатом є `NULL`.

* * *

## Приклади {#examples}

### Об'єднання значень із роздільником {#join-values-with-a-separator}

Значення `NULL` і його роздільник пропускаються:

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

### Побудова шляху зі стовпців {#build-a-path-from-columns}

Наведений нижче запит будує шлях `owner/repository/branch` для кожного репозиторію в організації GitHub:

```sql
SELECT CONCAT_WS('/', 'stackql-labs', name, default_branch) AS repo_path
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Докладніше див. [https://www.sqlite.org/lang_corefunc.html#concat_ws](https://www.sqlite.org/lang_corefunc.html#concat_ws)
