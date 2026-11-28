---
title: HEX
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - инвентаризация облачных ресурсов
description: "Функция HEX в StackQL: шестнадцатеричное представление байтов значения в верхнем регистре."
image: "/img/stackql-featured-image.png"
---
Возвращает байты значения в виде шестнадцатеричной строки в верхнем регистре.  Число сначала преобразуется в текстовую форму, поэтому `HEX(255)` кодирует символы `255`, а не целое число.

См. также:  
[[` SELECT `]](/language-spec/select) [[` PRINTF `]](/language-spec/functions/string/printf) [[ MD5 ]](/language-spec/functions/hash/md5)

* * * 

## Синтаксис {#syntax}

```sql
SELECT HEX(value) FROM <multipartIdentifier>;
```

## Аргументы {#arguments}

__*value*__  
Строка, число или BLOB.

## Возвращаемое значение {#return-values}
Возвращает строку.  Вызов `HEX(NULL)` возвращает пустую строку.

* * *

## Примеры {#examples}

### Кодирование значений в шестнадцатеричном виде {#encode-values-as-hexadecimal}

Следующий запрос кодирует строку и число:

```sql
SELECT HEX('stackql') AS h, HEX(255) AS n;
```

```
|----------------|--------|
|       h        |   n    |
|----------------|--------|
| 737461636B716C | 323535 |
|----------------|--------|
```

Подробнее см. [https://www.sqlite.org/lang_corefunc.html#hex](https://www.sqlite.org/lang_corefunc.html#hex)
