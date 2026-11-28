---
title: CONCAT_WS
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - جرد الموارد السحابية
description: "الدالة CONCAT_WS في StackQL: دمج القيم في سلسلة نصية واحدة مع فاصل بينها، مع تخطي قيم NULL."
image: "/img/stackql-featured-image.png"
---
تدمج وسيطاتها التي تلي الوسيطة الأولى في سلسلة نصية واحدة، مع وضع الوسيطة الأولى بينها كفاصل.  يتم تخطي قيم `NULL` مع الفاصل الخاص بها.

راجع أيضًا:  
[[` SELECT `]](/language-spec/select) [[` CONCAT `]](/language-spec/functions/string/concat) [[ الدمج ]](/language-spec/functions/string/concatenation)

* * * 

## بناء الجملة {#syntax}

```sql
SELECT CONCAT_WS(separator, value [, value ...]) FROM <multipartIdentifier>;
```

## الوسيطات {#arguments}

__*separator*__  
السلسلة النصية التي توضع بين القيم المتتالية.

__*value*__  
تعبير واحد أو أكثر.  تحول الأعداد إلى سلاسل نصية.

## القيمة المرجعة {#return-values}
تعيد سلسلة نصية.  تكون النتيجة `NULL` إذا كانت قيمة *separator* هي `NULL`.

* * *

## أمثلة {#examples}

### دمج القيم مع فاصل {#join-values-with-a-separator}

يتم استبعاد القيمة `NULL` والفاصل الخاص بها:

```sql
SELECT CONCAT_WS('-', 'a', 'b', NULL, 'c') AS v;
```

```
|-------|
|   v   |
|-------|
| a-b-c |
|-------|
```

### إنشاء مسار من أعمدة {#build-a-path-from-columns}

ينشئ الاستعلام التالي مسارًا بالشكل `owner/repository/branch` لكل مستودع في مؤسسة GitHub:

```sql
SELECT CONCAT_WS('/', 'stackql-labs', name, default_branch) AS repo_path
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

لمزيد من المعلومات، راجع [https://www.sqlite.org/lang_corefunc.html#concat_ws](https://www.sqlite.org/lang_corefunc.html#concat_ws)
