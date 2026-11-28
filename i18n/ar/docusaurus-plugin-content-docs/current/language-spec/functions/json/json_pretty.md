---
title: JSON_PRETTY
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - جرد الموارد السحابية
description: "الدالة JSON_PRETTY في StackQL: تنسيق قيمة JSON على عدة أسطر مع مسافات بادئة لتسهيل قراءتها."
image: "/img/stackql-featured-image.png"
---
تعيد قيمة JSON منسقة على عدة أسطر مع مسافات بادئة، لقراءة حقول الموفر المتداخلة.

راجع أيضًا:  
[[` SELECT `]](/language-spec/select) [[` JSON `]](/language-spec/functions/json/json-fn) [[` JSON_EXTRACT `]](/language-spec/functions/json/json_extract)

* * * 

## بناء الجملة {#syntax}

```sql
SELECT JSON_PRETTY(json_value [, indent]) FROM <multipartIdentifier>;
```

## الوسيطات {#arguments}

__*json_value*__  
سلسلة نصية بتنسيق JSON.

__*indent*__  
اختياري.  السلسلة النصية المستخدمة لكل مستوى من مستويات المسافة البادئة.  أربع مسافات عند حذفها.

## القيمة المرجعة {#return-values}
تعيد سلسلة نصية بتنسيق JSON.  إذا لم تكن الوسيطة JSON صالحًا، فتطرح الدالة خطأ.

* * *

## أمثلة {#examples}

### إضافة مسافة بادئة بمسافتين {#indent-with-two-spaces}

تحدد الوسيطة الثانية المسافة البادئة:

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

### قراءة حقل موفر متداخل {#read-a-nested-provider-field}

ينسق الاستعلام التالي الكائن `license` لمستودع في مؤسسة GitHub:

```sql
SELECT name, JSON_PRETTY(license) AS license
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND license IS NOT NULL
LIMIT 1;
```

لمزيد من المعلومات، راجع [https://www.sqlite.org/json1.html#jpretty](https://www.sqlite.org/json1.html#jpretty)
