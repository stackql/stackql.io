---
title: JSON_PRETTY
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - инвентаризация облачных ресурсов
description: "Функция JSON_PRETTY в StackQL: форматирование JSON-значения в несколько строк с отступами для удобства чтения."
image: "/img/stackql-featured-image.png"
---
Возвращает JSON-значение, отформатированное в несколько строк с отступами, чтобы было удобно читать вложенные поля провайдеров.

См. также:  
[[` SELECT `]](/language-spec/select) [[` JSON `]](/language-spec/functions/json/json-fn) [[` JSON_EXTRACT `]](/language-spec/functions/json/json_extract)

* * * 

## Синтаксис {#syntax}

```sql
SELECT JSON_PRETTY(json_value [, indent]) FROM <multipartIdentifier>;
```

## Аргументы {#arguments}

__*json_value*__  
JSON-строка.

__*indent*__  
Необязательный.  Строка, используемая для каждого уровня отступа.  Если аргумент не указан, используются четыре пробела.

## Возвращаемое значение {#return-values}
Возвращает JSON-строку.  Для аргумента, который не является допустимым JSON, функция выдает ошибку.

* * *

## Примеры {#examples}

### Отступ в два пробела {#indent-with-two-spaces}

Второй аргумент задает отступ:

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

### Чтение вложенного поля провайдера {#read-a-nested-provider-field}

Следующий запрос форматирует объект `license` репозитория организации GitHub:

```sql
SELECT name, JSON_PRETTY(license) AS license
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND license IS NOT NULL
LIMIT 1;
```

Подробнее см. [https://www.sqlite.org/json1.html#jpretty](https://www.sqlite.org/json1.html#jpretty)
