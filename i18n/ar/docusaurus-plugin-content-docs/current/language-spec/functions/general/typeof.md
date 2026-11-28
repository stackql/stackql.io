---
title: TYPEOF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - جرد الموارد السحابية
description: "الدالة TYPEOF في StackQL: نوع التخزين لقيمة، وهو أحد الأنواع null أو integer أو real أو text أو blob."
image: "/img/stackql-featured-image.png"
---
تعيد نوع التخزين لقيمة: `null` أو `integer` أو `real` أو `text` أو `blob`.  تخزن حقول الكائنات والمصفوفات الواردة في استجابات الموفرين في صورة سلاسل نصية بتنسيق JSON، لذلك تعيد الدالة لها `text`.

راجع أيضًا:  
[[` SELECT `]](/language-spec/select) [[ أنواع البيانات ]](/language-spec/data-types) [[` JSON_TYPE `]](/language-spec/functions/json/json_type)

* * * 

## بناء الجملة {#syntax}

```sql
SELECT TYPEOF(expression) FROM <multipartIdentifier>;
```

## الوسيطات {#arguments}

__*expression*__  
أي تعبير.

## القيمة المرجعة {#return-values}
تعيد سلسلة نصية.

* * *

## أمثلة {#examples}

### أنواع القيم الحرفية {#types-of-literal-values}

تعيد كل قيمة حرفية نوعها:

```sql
SELECT TYPEOF(42) AS i, TYPEOF(4.2) AS r, TYPEOF('42') AS t, TYPEOF(NULL) AS n, TYPEOF(x'00') AS b;
```

```
|------|---------|------|------|------|
|  b   |    i    |  n   |  r   |  t   |
|------|---------|------|------|------|
| blob | integer | null | real | text |
|------|---------|------|------|------|
```

### أنواع حقول الموفر {#types-of-provider-fields}

يعرض الاستعلام التالي أنواع حقل عدد صحيح وحقل مصفوفة وحقل كائن يكون مفقودًا أحيانًا في صفوف مستودعات GitHub:

```sql
SELECT name,
TYPEOF(stargazers_count) AS stars_type,
TYPEOF(topics) AS topics_type,
TYPEOF(license) AS license_type
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

لمزيد من المعلومات، راجع [https://www.sqlite.org/lang_corefunc.html#typeof](https://www.sqlite.org/lang_corefunc.html#typeof)
