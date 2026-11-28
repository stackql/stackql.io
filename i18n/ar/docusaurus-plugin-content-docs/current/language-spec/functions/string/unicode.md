---
title: UNICODE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - جرد الموارد السحابية
description: "الدالة UNICODE في StackQL: نقطة رمز Unicode للحرف الأول في سلسلة نصية."
image: "/img/stackql-featured-image.png"
---
تعيد نقطة رمز Unicode الرقمية للحرف الأول في سلسلة نصية.

راجع أيضًا:  
[[` SELECT `]](/language-spec/select) [[` CHAR `]](/language-spec/functions/string/char)

* * * 

## بناء الجملة {#syntax}

```sql
SELECT UNICODE(string) FROM <multipartIdentifier>;
```

## الوسيطات {#arguments}

__*string*__  
سلسلة نصية.

## القيمة المرجعة {#return-values}
تعيد عددًا صحيحًا.  تكون النتيجة `NULL` عند `NULL` أو سلسلة نصية فارغة.

* * *

## أمثلة {#examples}

### نقطة الرمز للحرف الأول {#code-point-of-the-first-character}

يعيد الاستعلام التالي نقطتي الرمز للحرفين `S` و`é`:

```sql
SELECT UNICODE('StackQL') AS a, UNICODE('é') AS b;
```

```
|----|-----|
| a  |  b  |
|----|-----|
| 83 | 233 |
|----|-----|
```

لمزيد من المعلومات، راجع [https://www.sqlite.org/lang_corefunc.html#unicode](https://www.sqlite.org/lang_corefunc.html#unicode)
