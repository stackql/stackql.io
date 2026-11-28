---
title: JSON
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - جرد الموارد السحابية
description: "الدالة JSON في StackQL: التحقق من صحة قيمة JSON وإعادتها بالشكل المعياري المصغر، مع قبول إدخال JSON5."
image: "/img/stackql-featured-image.png"
---
تتحقق من أن وسيطتها JSON صالح وتعيدها بالشكل المعياري المصغر.  تقبل الدالة إدخال JSON5، مثل المفاتيح غير المحاطة بعلامات اقتباس، وتحوله إلى JSON القياسي.

راجع أيضًا:  
[[` SELECT `]](/language-spec/select) [[` JSON_VALID `]](/language-spec/functions/json/json_valid) [[` JSON_PRETTY `]](/language-spec/functions/json/json_pretty)

* * * 

## بناء الجملة {#syntax}

```sql
SELECT JSON(json_value) FROM <multipartIdentifier>;
```

## الوسيطات {#arguments}

__*json_value*__  
سلسلة نصية بتنسيق JSON أو JSON5.

## القيمة المرجعة {#return-values}
تعيد سلسلة نصية بتنسيق JSON.  إذا لم تكن الوسيطة JSON أو JSON5 صالحًا، فتطرح الدالة خطأ؛ استخدم [`JSON_VALID`](/language-spec/functions/json/json_valid) لاختبار القيمة أولًا.

* * *

## أمثلة {#examples}

### تصغير قيمة JSON {#minify-a-json-value}

تتم إزالة المسافات البيضاء:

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

### تحويل JSON5 إلى JSON {#convert-json5-to-json}

يظهر المفتاح غير المحاط بعلامات اقتباس محاطًا بها في النتيجة:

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

لمزيد من المعلومات، راجع [https://www.sqlite.org/json1.html#jmini](https://www.sqlite.org/json1.html#jmini)
