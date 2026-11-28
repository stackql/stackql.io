---
title: EXP
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - جرد الموارد السحابية
description: "الدالة EXP في StackQL: العدد e (عدد أويلر) مرفوعًا إلى قوة وسيطة رقمية."
image: "/img/stackql-featured-image.png"
---
تعيد *e* (عدد أويلر، ويساوي 2.71828 تقريبًا) مرفوعًا إلى قوة وسيطة رقمية.

راجع أيضًا:  
[[` SELECT `]](/language-spec/select) [[` LN `]](/language-spec/functions/math/logarithmic/ln) [[` POW `]](/language-spec/functions/math/pow)

* * * 

## بناء الجملة {#syntax}

```sql
SELECT EXP(numeric_expression) FROM <multipartIdentifier>;
```

## الوسيطات {#arguments}

__*numeric_expression*__  
تعبير من فئة أنواع البيانات الرقمية الدقيقة أو الرقمية التقريبية.

## القيمة المرجعة {#return-values}
تعيد عددًا بفاصلة عائمة.  تكون النتيجة `NULL` إذا كانت قيمة *numeric_expression* هي `NULL`.

* * *

## أمثلة {#examples}

### القيم الأسية {#exponential-values}

يعيد الاستعلام التالي *e*، و*e* مرفوعًا إلى القوة 0، و*e* مرفوعًا إلى القوة -1:

```sql
SELECT EXP(1) AS e, EXP(0) AS one, EXP(-1) AS inverse_e;
```

```
|-------------------|---------------------|-----|
|         e         |      inverse_e      | one |
|-------------------|---------------------|-----|
| 2.718281828459045 | 0.36787944117144233 | 1   |
|-------------------|---------------------|-----|
```

لمزيد من المعلومات، راجع [https://www.sqlite.org/lang_mathfunc.html#exp](https://www.sqlite.org/lang_mathfunc.html#exp)
