---
title: OCTET_LENGTH
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - جرد الموارد السحابية
description: "الدالة OCTET_LENGTH في StackQL: عدد البايتات في ترميز UTF-8 لسلسلة نصية."
image: "/img/stackql-featured-image.png"
---
تعيد عدد البايتات في ترميز سلسلة نصية، بينما تحسب الدالة [`LENGTH`](/language-spec/functions/string/length) الأحرف.

راجع أيضًا:  
[[` SELECT `]](/language-spec/select) [[` LENGTH `]](/language-spec/functions/string/length)

* * * 

## بناء الجملة {#syntax}

```sql
SELECT OCTET_LENGTH(string) FROM <multipartIdentifier>;
```

## الوسيطات {#arguments}

__*string*__  
سلسلة نصية أو BLOB.  يقاس العدد في شكله النصي.

## القيمة المرجعة {#return-values}
تعيد عددًا صحيحًا.  تكون النتيجة `NULL` إذا كانت قيمة *string* هي `NULL`.

* * *

## أمثلة {#examples}

### الأحرف والبايتات {#characters-and-bytes}

يشغل الحرف الذي يحمل علامة تشكيل بايتين في UTF-8:

```sql
SELECT LENGTH('héllo') AS chars, OCTET_LENGTH('héllo') AS bytes;
```

```
|-------|-------|
| bytes | chars |
|-------|-------|
| 6     | 5     |
|-------|-------|
```

لمزيد من المعلومات، راجع [https://www.sqlite.org/lang_corefunc.html#octet_length](https://www.sqlite.org/lang_corefunc.html#octet_length)
