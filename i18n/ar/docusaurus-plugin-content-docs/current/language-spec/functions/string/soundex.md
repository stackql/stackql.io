---
title: SOUNDEX
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - جرد الموارد السحابية
description: "الدالة SOUNDEX في StackQL: رمز Soundex المكون من أربعة أحرف لسلسلة نصية، لمطابقة الأسماء المتشابهة في النطق."
image: "/img/stackql-featured-image.png"
---
تعيد رمز Soundex المكون من أربعة أحرف لسلسلة نصية، بحيث يمكن مطابقة الأسماء المتشابهة في النطق بالإنجليزية، مثل `Robert` و`Rupert`.

راجع أيضًا:  
[[` SELECT `]](/language-spec/select) [[` LOWER `]](/language-spec/functions/string/lower)

* * * 

## بناء الجملة {#syntax}

```sql
SELECT SOUNDEX(string) FROM <multipartIdentifier>;
```

## الوسيطات {#arguments}

__*string*__  
سلسلة نصية.

## القيمة المرجعة {#return-values}
تعيد سلسلة نصية من أربعة أحرف، حرف يليه ثلاثة أرقام.  تكون النتيجة `?000` عند `NULL` أو عند سلسلة نصية لا تحتوي على أي حرف أبجدي من ASCII.

* * *

## أمثلة {#examples}

### مقارنة الأسماء حسب النطق {#compare-names-by-sound}

يشترك الاسمان `Robert` و`Rupert` في الرمز نفسه:

```sql
SELECT SOUNDEX('Robert') AS a, SOUNDEX('Rupert') AS b, SOUNDEX('Tymczak') AS c;
```

```
|------|------|------|
|  a   |  b   |  c   |
|------|------|------|
| R163 | R163 | T522 |
|------|------|------|
```

لمزيد من المعلومات، راجع [https://www.sqlite.org/lang_corefunc.html#soundex](https://www.sqlite.org/lang_corefunc.html#soundex)
