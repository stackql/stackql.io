---
title: JSON_ARRAY
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - جرد الموارد السحابية
description: "الدالة JSON_ARRAY في StackQL: إنشاء مصفوفة JSON من قائمة قيم."
image: "/img/stackql-featured-image.png"
---
تعيد مصفوفة JSON عناصرها هي وسيطاتها.  تصبح السلاسل النصية سلاسل نصية في JSON، والأعداد أعدادًا في JSON، و`NULL` القيمة `null` في JSON؛ وتضمن قيمة JSON الناتجة عن دالة JSON أخرى كـ JSON وليس كسلسلة نصية.

راجع أيضًا:  
[[` SELECT `]](/language-spec/select) [[` JSON_OBJECT `]](/language-spec/functions/json/json_object) [[` JSON_GROUP_ARRAY `]](/language-spec/functions/json/json_group_array)

* * * 

## بناء الجملة {#syntax}

```sql
SELECT JSON_ARRAY([value, ...]) FROM <multipartIdentifier>;
```

## الوسيطات {#arguments}

__*value*__  
صفر أو أكثر من القيم.

## القيمة المرجعة {#return-values}
تعيد سلسلة نصية تمثل مصفوفة JSON.

* * *

## أمثلة {#examples}

### إنشاء مصفوفة من قيم حرفية {#build-an-array-from-literals}

يضمن العنصر الأخير كمصفوفة لأنه ناتج عن الدالة `JSON`:

```sql
SELECT JSON_ARRAY(1, 2.5, 'three', NULL, JSON('[4]')) AS v;
```

```
|----------------------------|
|             v              |
|----------------------------|
| [1,2.5,"three",null,[4]]   |
|----------------------------|
```

### إنشاء مصفوفة من أعمدة {#build-an-array-from-columns}

يعيد الاستعلام التالي اسم كل مستودع في مؤسسة GitHub وعدد نجومه وعدد نسخه المتفرعة في مصفوفة واحدة:

```sql
SELECT name, JSON_ARRAY(name, stargazers_count, forks_count) AS stats
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

لمزيد من المعلومات، راجع [https://www.sqlite.org/json1.html#jarray](https://www.sqlite.org/json1.html#jarray)
