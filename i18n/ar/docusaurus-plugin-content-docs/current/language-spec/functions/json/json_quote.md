---
title: JSON_QUOTE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - جرد الموارد السحابية
description: "الدالة JSON_QUOTE في StackQL: تحويل قيمة SQL إلى تمثيلها في JSON، مع إحاطة السلاسل النصية بعلامات اقتباس وإلغاء أحرفها الخاصة."
image: "/img/stackql-featured-image.png"
---
تحول قيمة SQL إلى تمثيلها في JSON: تحاط السلسلة النصية بعلامات اقتباس مزدوجة مع إلغاء الأحرف الخاصة، ويعاد العدد كعدد JSON، و`NULL` كقيمة `null` في JSON.

راجع أيضًا:  
[[` SELECT `]](/language-spec/select) [[` QUOTE `]](/language-spec/functions/string/quote) [[` JSON_OBJECT `]](/language-spec/functions/json/json_object)

* * * 

## بناء الجملة {#syntax}

```sql
SELECT JSON_QUOTE(value) FROM <multipartIdentifier>;
```

## الوسيطات {#arguments}

__*value*__  
سلسلة نصية أو عدد أو `NULL`.

## القيمة المرجعة {#return-values}
تعيد قيمة JSON في صورة سلسلة نصية.

* * *

## أمثلة {#examples}

### إحاطة القيم بعلامات الاقتباس بتنسيق JSON {#quote-values-as-json}

يتم إلغاء علامات الاقتباس المزدوجة المضمنة:

```sql
SELECT JSON_QUOTE('say "hi"') AS a, JSON_QUOTE(3.5) AS b, JSON_QUOTE(NULL) AS c;
```

```
|--------------|-----|------|
|      a       |  b  |  c   |
|--------------|-----|------|
| "say \"hi\"" | 3.5 | null |
|--------------|-----|------|
```

لمزيد من المعلومات، راجع [https://www.sqlite.org/json1.html#jquote](https://www.sqlite.org/json1.html#jquote)
