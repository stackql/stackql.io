---
title: PRINTF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - جرد الموارد السحابية
description: "الدالة PRINTF في StackQL: تنسيق القيم في سلسلة نصية باستخدام سلسلة تنسيق على طريقة printf في لغة C."
image: "/img/stackql-featured-image.png"
---
تنسق وسيطاتها في سلسلة نصية وفقًا لسلسلة تنسيق على طريقة `printf` في لغة C.

راجع أيضًا:  
[[` SELECT `]](/language-spec/select) [[` CONCAT `]](/language-spec/functions/string/concat)

* * * 

## بناء الجملة {#syntax}

```sql
SELECT PRINTF(format [, value ...]) FROM <multipartIdentifier>;
```

## الوسيطات {#arguments}

__*format*__  
سلسلة تنسيق.  تشمل التحويلات `%d` (عدد صحيح) و`%f` (فاصلة عائمة، على سبيل المثال `%.2f`) و`%s` (سلسلة نصية) و`%x` (ست عشري) و`%q` (سلسلة نصية مقتبسة بأسلوب SQL) و`%%` (علامة نسبة مئوية حرفية)، مع علامات وعرض ودقة اختيارية مثل `%-30s` أو `%08d`.

__*value*__  
القيم التي تحل محل التحويلات، بالترتيب.

> يقبل StackQL الدالة `PRINTF` فقط؛ ولا يقبل محلل StackQL الاسم المستعار `FORMAT` الذي يوفره SQLite أيضًا.

## القيمة المرجعة {#return-values}
تعيد سلسلة نصية.

* * *

## أمثلة {#examples}

### تنسيق الأعداد {#format-numbers}

يقرب الاستعلام التالي عددًا إلى منزلتين عشريتين مع علامة نسبة مئوية حرفية، ويملأ عددًا صحيحًا بأصفار بادئة، ويطبع عددًا بالنظام الست عشري:

```sql
SELECT PRINTF('%.2f%%', 12.3456) AS pct, PRINTF('%08d', 42) AS padded, PRINTF('%x', 255) AS hex;
```

```
|-----|----------|--------|
| hex |  padded  |  pct   |
|-----|----------|--------|
| ff  | 00000042 | 12.35% |
|-----|----------|--------|
```

### محاذاة الأعمدة في تقرير نصي {#align-columns-in-a-text-report}

يملأ الاستعلام التالي أسماء المستودعات بمسافات حتى عرض ثابت، ويحاذي أعداد نجومها إلى اليمين:

```sql
SELECT PRINTF('%-35s %5d stars', name, stargazers_count) AS line
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

لمزيد من المعلومات، راجع [https://www.sqlite.org/printf.html](https://www.sqlite.org/printf.html)
