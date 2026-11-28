---
title: JSON_ARRAY_INSERT
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - جرد الموارد السحابية
description: "الدالة JSON_ARRAY_INSERT في StackQL: إدراج قيم في مصفوفة JSON في مواضع محددة، مع إزاحة العناصر اللاحقة."
image: "/img/stackql-featured-image.png"
---
تدرج قيمة واحدة أو أكثر في مصفوفة JSON في المواضع المحددة.  تنتقل العناصر الموجودة في الموضع وبعده مكانًا واحدًا إلى اليمين؛ ويضيف المسار `$[#]` القيمة إلى النهاية.

راجع أيضًا:  
[[` SELECT `]](/language-spec/select) [[` JSON_INSERT `]](/language-spec/functions/json/json_insert) [[` JSON_ARRAY_LENGTH `]](/language-spec/functions/json/json_array_length)

* * * 

## بناء الجملة {#syntax}

```sql
SELECT JSON_ARRAY_INSERT(json_array, path, value [, path, value ...]) FROM <multipartIdentifier>;
```

## الوسيطات {#arguments}

__*json_array*__  
قيمة JSON تحتوي على المصفوفة.

__*path*__  
مسار JSON لموضع الإدراج، على سبيل المثال `$[0]` أو `$[1]` أو `$[#]` (بعد العنصر الأخير).

__*value*__  
القيمة التي يتم إدراجها في ذلك الموضع.

## القيمة المرجعة {#return-values}
تعيد سلسلة JSON النصية بعد تعديلها.

* * *

## أمثلة {#examples}

### الإدراج والإلحاق {#insert-and-append}

يدرج الاستدعاء الأول في الموضع الثاني، ويلحق الثاني بالنهاية:

```sql
SELECT JSON_ARRAY_INSERT('[1, 2, 3]', '$[1]', 'x') AS a,
JSON_ARRAY_INSERT('[1, 2, 3]', '$[#]', 'end') AS b;
```

```
|---------------|-----------------|
|       a       |        b        |
|---------------|-----------------|
| [1,"x",2,3]   | [1,2,3,"end"]   |
|---------------|-----------------|
```

### الإضافة إلى بداية حقل مصفوفة {#prepend-to-an-array-field}

يضيف الاستعلام التالي قيمة في بداية المصفوفة `topics` لكل مستودع في مؤسسة GitHub:

```sql
SELECT name, JSON_ARRAY_INSERT(topics, '$[0]', 'stackql') AS topics
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

لمزيد من المعلومات، راجع [https://www.sqlite.org/json1.html#jarrayins](https://www.sqlite.org/json1.html#jarrayins)
