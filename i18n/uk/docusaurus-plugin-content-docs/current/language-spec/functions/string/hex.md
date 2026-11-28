---
title: HEX
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - інвентаризація хмарних ресурсів
description: "Функція HEX у StackQL: байти значення у вигляді шістнадцяткового рядка у верхньому регістрі."
image: "/img/stackql-featured-image.png"
---
Повертає байти значення як шістнадцятковий рядок у верхньому регістрі.  Число спершу перетворюється на текстову форму, тому `HEX(255)` кодує символи `255`, а не ціле число.

Див. також:  
[[` SELECT `]](/language-spec/select) [[` PRINTF `]](/language-spec/functions/string/printf) [[ MD5 ]](/language-spec/functions/hash/md5)

* * * 

## Синтаксис {#syntax}

```sql
SELECT HEX(value) FROM <multipartIdentifier>;
```

## Аргументи {#arguments}

__*value*__  
Рядок, число або BLOB.

## Значення, що повертається {#return-values}
Повертає рядок.  `HEX(NULL)` повертає порожній рядок.

* * *

## Приклади {#examples}

### Кодування значень у шістнадцятковому вигляді {#encode-values-as-hexadecimal}

Наведений нижче запит кодує рядок і число:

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

Докладніше див. [https://www.sqlite.org/lang_corefunc.html#hex](https://www.sqlite.org/lang_corefunc.html#hex)
