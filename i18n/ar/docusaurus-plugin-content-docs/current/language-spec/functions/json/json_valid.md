---
title: JSON_VALID
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - جرد الموارد السحابية
description: "الدالتان JSON_VALID وJSON_ERROR_POSITION في StackQL: اختبار ما إذا كانت قيمة ما JSON صالحًا وتحديد موقع أول خطأ في بناء الجملة."
image: "/img/stackql-featured-image.png"
---
تختبر ما إذا كانت سلسلة نصية JSON جيد التكوين.  تعيد الدالة `JSON_ERROR_POSITION` بدلًا من ذلك موضع أول خطأ في بناء الجملة.

راجع أيضًا:  
[[` SELECT `]](/language-spec/select) [[` JSON `]](/language-spec/functions/json/json-fn) [[` JSON_TYPE `]](/language-spec/functions/json/json_type)

* * * 

## بناء الجملة {#syntax}

```sql
SELECT JSON_VALID(value) FROM <multipartIdentifier>;
SELECT JSON_ERROR_POSITION(value) FROM <multipartIdentifier>;
```

## الوسيطات {#arguments}

__*value*__  
السلسلة النصية المراد اختبارها.

## القيمة المرجعة {#return-values}
تعيد الدالة `JSON_VALID` القيمة `1` لـ JSON جيد التكوين (RFC 8259) و`0` في غير ذلك، بما في ذلك JSON5 مثل المفاتيح غير المحاطة بعلامات اقتباس؛ وتكون النتيجة `NULL` عند `NULL`.  تعيد الدالة `JSON_ERROR_POSITION` القيمة `0` لـ JSON الصالح، وإلا فتعيد موضع الحرف الذي يقع فيه الخطأ الأول بترقيم يبدأ من 1.

* * *

## أمثلة {#examples}

### اختبار القيم {#test-values}

تحتوي القيمة الثانية على مفتاح غير محاط بعلامات اقتباس، لذلك فهي ليست JSON صالحًا:

```sql
SELECT JSON_VALID('{"a": 1}') AS a, JSON_VALID('{a: 1}') AS b, JSON_VALID(NULL) AS c;
```

```
|---|---|------|
| a | b |  c   |
|---|---|------|
| 1 | 0 | null |
|---|---|------|
```

### تحديد موقع خطأ في بناء الجملة {#locate-a-syntax-error}

تفتقر القيمة الثانية إلى قيمة بعد النقطتين:

```sql
SELECT JSON_ERROR_POSITION('{"a": 1}') AS a, JSON_ERROR_POSITION('{"a": }') AS b;
```

```
|---|---|
| a | b |
|---|---|
| 0 | 6 |
|---|---|
```

لمزيد من المعلومات، راجع [https://www.sqlite.org/json1.html#jvalid](https://www.sqlite.org/json1.html#jvalid)
