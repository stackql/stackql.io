---
title: JSON_PRETTY
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - інвентаризація хмарних ресурсів
description: "Функція JSON_PRETTY у StackQL: форматування значення JSON у кілька рядків із відступами для зручності читання."
image: "/img/stackql-featured-image.png"
---
Повертає значення JSON, відформатоване в кілька рядків із відступами, для читання вкладених полів провайдера.

Див. також:  
[[` SELECT `]](/language-spec/select) [[` JSON `]](/language-spec/functions/json/json-fn) [[` JSON_EXTRACT `]](/language-spec/functions/json/json_extract)

* * * 

## Синтаксис {#syntax}

```sql
SELECT JSON_PRETTY(json_value [, indent]) FROM <multipartIdentifier>;
```

## Аргументи {#arguments}

__*json_value*__  
Рядок JSON.

__*indent*__  
Необов'язковий.  Рядок, що використовується для кожного рівня відступу.  Якщо його не вказано, використовуються чотири пробіли.

## Значення, що повертається {#return-values}
Повертає рядок JSON.  Для аргументу, що не є допустимим JSON, функція видає помилку.

* * *

## Приклади {#examples}

### Відступ у два пробіли {#indent-with-two-spaces}

Другий аргумент задає відступ:

```sql
SELECT JSON_PRETTY('{"a":[1,2]}', '  ') AS v;
```

```
{
  "a": [
    1,
    2
  ]
}
```

### Читання вкладеного поля провайдера {#read-a-nested-provider-field}

Наведений нижче запит форматує об'єкт `license` репозиторію в організації GitHub:

```sql
SELECT name, JSON_PRETTY(license) AS license
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND license IS NOT NULL
LIMIT 1;
```

Докладніше див. [https://www.sqlite.org/json1.html#jpretty](https://www.sqlite.org/json1.html#jpretty)
