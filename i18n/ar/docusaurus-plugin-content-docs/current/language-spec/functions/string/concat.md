---
title: CONCAT
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - جرد الموارد السحابية
description: "الدالة CONCAT في StackQL: دمج أي عدد من القيم في سلسلة نصية واحدة، مع تخطي وسيطات NULL."
image: "/img/stackql-featured-image.png"
---
تدمج وسيطاتها في سلسلة نصية واحدة.  يتم تخطي وسيطات `NULL`، على عكس [العامل `||`](/language-spec/functions/string/concatenation)، الذي يعيد `NULL` عندما يكون أحد طرفيه `NULL`.

راجع أيضًا:  
[[` SELECT `]](/language-spec/select) [[` CONCAT_WS `]](/language-spec/functions/string/concat_ws) [[ الدمج ]](/language-spec/functions/string/concatenation)

* * * 

## بناء الجملة {#syntax}

```sql
SELECT CONCAT(value [, value ...]) FROM <multipartIdentifier>;
```

## الوسيطات {#arguments}

__*value*__  
تعبير واحد أو أكثر.  تحول الأعداد إلى سلاسل نصية.

## القيمة المرجعة {#return-values}
تعيد سلسلة نصية.  إذا كانت جميع الوسيطات `NULL`، فالنتيجة سلسلة نصية فارغة.

* * *

## أمثلة {#examples}

### تخطي قيم NULL {#skip-null-values}

لا تضيف الوسيطة `NULL` شيئًا إلى النتيجة:

```sql
SELECT CONCAT('stackql', '-', NULL, 'labs') AS v;
```

```
|--------------|
|      v       |
|--------------|
| stackql-labs |
|--------------|
```

### إنشاء تسمية من أعمدة {#build-a-label-from-columns}

يضيف الاستعلام التالي إلى كل مستودع في مؤسسة GitHub تسمية تتضمن لغته الأساسية:

```sql
SELECT name, CONCAT(name, ' (', language, ')') AS label
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

لمزيد من المعلومات، راجع [https://www.sqlite.org/lang_corefunc.html#concat](https://www.sqlite.org/lang_corefunc.html#concat)
