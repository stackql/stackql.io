---
title: GLOB
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - جرد الموارد السحابية
description: "الدالة GLOB في StackQL: مطابقة حساسة لحالة الأحرف لسلسلة نصية مع نمط بأحرف البدل على طريقة Unix."
image: "/img/stackql-featured-image.png"
---
تختبر ما إذا كانت سلسلة نصية تطابق نمطًا بأحرف البدل الخاصة بأسماء الملفات في Unix.  المطابقة حساسة لحالة الأحرف: يطابق `*` أي تسلسل من الأحرف، ويطابق `?` حرفًا واحدًا، ويطابق `[...]` حرفًا واحدًا من مجموعة.

راجع أيضًا:  
[[` SELECT `]](/language-spec/select) [[` REGEXP_LIKE `]](/language-spec/functions/re/regexp_like) [[` INSTR `]](/language-spec/functions/string/instr)

* * * 

## بناء الجملة {#syntax}

```sql
SELECT GLOB(pattern, string) FROM <multipartIdentifier>;
```

## الوسيطات {#arguments}

__*pattern*__  
نمط أحرف البدل.

__*string*__  
السلسلة النصية التي يتم اختبارها مقابل النمط.

> لا يقبل محلل StackQL شكل العامل `string GLOB pattern`؛ استخدم شكل الدالة.

## القيمة المرجعة {#return-values}
تعيد قيمة صواب عندما تطابق *string* النمط *pattern*، وإلا فتعيد قيمة خطأ: `1` أو `0` في استعلام لا يتضمن علاقة موفر، و`true` أو `false` عند تقييمها على صفوف الموفر.  استخدمها كشرط بدلًا من مقارنة النتيجة بعدد.

* * *

## أمثلة {#examples}

### المطابقة الحساسة لحالة الأحرف {#case-sensitive-matching}

لا يتطابق النمط الثاني لأن الدالة `GLOB` تميز بين حالة الأحرف:

```sql
SELECT GLOB('*.io', 'stackql.io') AS a, GLOB('*.IO', 'stackql.io') AS b;
```

```
|---|---|
| a | b |
|---|---|
| 1 | 0 |
|---|---|
```

### تصفية الصفوف حسب نمط الاسم {#filter-rows-by-a-name-pattern}

يعيد الاستعلام التالي المستودعات في مؤسسة GitHub التي تبدأ أسماؤها بـ `docusaurus-plugin-`:

```sql
SELECT name
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND GLOB('docusaurus-plugin-*', name);
```

لمزيد من المعلومات، راجع [https://www.sqlite.org/lang_corefunc.html#glob](https://www.sqlite.org/lang_corefunc.html#glob)
