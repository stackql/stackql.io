---
title: QUOTE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - جرد الموارد السحابية
description: "الدالة QUOTE في StackQL: نص قيمة كقيمة SQL حرفية، مع إحاطة السلاسل النصية بعلامات اقتباس مفردة ومضاعفة علامات الاقتباس المضمنة."
image: "/img/stackql-featured-image.png"
---
تعيد نص قيمة كقيمة SQL حرفية: تحاط السلاسل النصية بعلامات اقتباس مفردة مع مضاعفة علامات الاقتباس المفردة المضمنة، وتعاد الأعداد كما هي، ويعاد `NULL` في صورة الكلمة `NULL`.

راجع أيضًا:  
[[` SELECT `]](/language-spec/select) [[` JSON_QUOTE `]](/language-spec/functions/json/json_quote)

* * * 

## بناء الجملة {#syntax}

```sql
SELECT QUOTE(value) FROM <multipartIdentifier>;
```

## الوسيطات {#arguments}

__*value*__  
أي قيمة.

## القيمة المرجعة {#return-values}
تعيد سلسلة نصية.

* * *

## أمثلة {#examples}

### تحويل القيم إلى قيم SQL حرفية {#quote-values-as-sql-literals}

يحول الاستعلام التالي سلسلة نصية تحتوي على فاصلة عليا وعددًا و`NULL` إلى قيم SQL حرفية:

```sql
SELECT QUOTE('it''s') AS s, QUOTE(42) AS n, QUOTE(NULL) AS z;
```

```
|---------|----|------|
|    s    | n  |  z   |
|---------|----|------|
| 'it''s' | 42 | NULL |
|---------|----|------|
```

لمزيد من المعلومات، راجع [https://www.sqlite.org/lang_corefunc.html#quote](https://www.sqlite.org/lang_corefunc.html#quote)
