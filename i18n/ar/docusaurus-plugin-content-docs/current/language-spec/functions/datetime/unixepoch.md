---
title: UNIXEPOCH
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - جرد الموارد السحابية
description: "الدالة UNIXEPOCH في StackQL: تحويل قيمة زمنية، مع معدّلات اختيارية، إلى عدد الثواني منذ 1970-01-01 00:00:00 UTC."
image: "/img/stackql-featured-image.png"
---
تعيد قيمة زمنية في صورة عدد الثواني منذ 1970-01-01 00:00:00 UTC (الطابع الزمني لـ Unix)، بعد تطبيق أي معدّلات.

راجع أيضًا:  
[[` SELECT `]](/language-spec/select) [[` DATETIME `]](/language-spec/functions/datetime/datetime-fn) [[` TIMEDIFF `]](/language-spec/functions/datetime/timediff)

* * * 

## بناء الجملة {#syntax}

```sql
SELECT UNIXEPOCH(time_value [, modifier ...]) FROM <multipartIdentifier>;
```

## الوسيطات {#arguments}

__*time_value*__  
قيمة زمنية بأي تنسيق تقبله دوال التاريخ والوقت، مثل `2024-01-01 00:00:00`، أو طابع زمني بتنسيق ISO 8601 مثل `2024-01-01T00:00:00Z`، أو `now`.

__*modifier*__  
[معدّلات التاريخ](/language-spec/functions/datetime/date_modifiers) الاختيارية، مثل `+1 day` أو `-365 days`.  يحتفظ المعدّل `subsec` بكسور الثواني.

## القيمة المرجعة {#return-values}
تعيد عددًا صحيحًا، أو عددًا بفاصلة عائمة مع `subsec`.  تكون النتيجة `NULL` لقيمة زمنية غير صالحة.

* * *

## أمثلة {#examples}

### تحويل القيم الزمنية {#convert-time-values}

القيمتان الأوليان هما اللحظة نفسها بتنسيقين مختلفين؛ وتضيف الثالثة يومًا:

```sql
SELECT UNIXEPOCH('2024-01-01 00:00:00') AS a,
UNIXEPOCH('2024-01-01T00:00:00Z') AS b,
UNIXEPOCH('2024-01-01', '+1 day') AS c;
```

```
|------------|------------|------------|
|     a      |     b      |     c      |
|------------|------------|------------|
| 1704067200 | 1704067200 | 1704153600 |
|------------|------------|------------|
```

### تصفية الصفوف حسب العمر {#filter-rows-by-age}

يعيد الاستعلام التالي المستودعات في مؤسسة GitHub التي تلقت عملية دفع خلال العام الماضي:

```sql
SELECT name
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND UNIXEPOCH(pushed_at) > UNIXEPOCH('now', '-365 days');
```

لمزيد من المعلومات، راجع [https://www.sqlite.org/lang_datefunc.html](https://www.sqlite.org/lang_datefunc.html)
