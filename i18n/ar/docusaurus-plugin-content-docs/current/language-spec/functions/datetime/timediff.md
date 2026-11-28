---
title: TIMEDIFF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - جرد الموارد السحابية
description: "الدالة TIMEDIFF في StackQL: الفرق بين قيمتين زمنيتين في صورة سلسلة نصية بإشارة تتضمن السنوات والأشهر والأيام والوقت."
image: "/img/stackql-featured-image.png"
---
تعيد الفرق بين قيمتين زمنيتين في صورة سلسلة نصية بالشكل `(+|-)YYYY-MM-DD HH:MM:SS.SSS`، وهو مقدار الوقت الذي يجب إضافته إلى القيمة الثانية للوصول إلى القيمة الأولى.

راجع أيضًا:  
[[` SELECT `]](/language-spec/select) [[` JULIANDAY `]](/language-spec/functions/datetime/julianday) [[` UNIXEPOCH `]](/language-spec/functions/datetime/unixepoch)

* * * 

## بناء الجملة {#syntax}

```sql
SELECT TIMEDIFF(time_value1, time_value2) FROM <multipartIdentifier>;
```

## الوسيطات {#arguments}

__*time_value1*__  
القيمة الزمنية الأحدث، بأي تنسيق تقبله دوال التاريخ والوقت.

__*time_value2*__  
القيمة الزمنية الأقدم.

## القيمة المرجعة {#return-values}
تعيد سلسلة نصية، تكون سالبة عندما تكون *time_value1* أقدم من *time_value2*.  تكون النتيجة `NULL` لقيمة زمنية غير صالحة.

* * *

## أمثلة {#examples}

### الفروق بين القيم الزمنية {#differences-between-time-values}

يعتمد جزء الأشهر على التقويم، لذلك لا يكون للفرق المعكوس المقدار نفسه:

```sql
SELECT TIMEDIFF('2024-03-01', '2024-01-15') AS a,
TIMEDIFF('2024-01-15', '2024-03-01') AS b,
TIMEDIFF('2024-01-01 12:00:00', '2024-01-01 09:30:15') AS c;
```

```
|--------------------------|--------------------------|--------------------------|
|            a             |            b             |            c             |
|--------------------------|--------------------------|--------------------------|
| +0000-01-15 00:00:00.000 | -0000-01-17 00:00:00.000 | +0000-00-00 02:29:45.000 |
|--------------------------|--------------------------|--------------------------|
```

### عمر مورد {#age-of-a-resource}

يعرض الاستعلام التالي المدة التي مرت بعد إنشاء كل مستودع في مؤسسة GitHub حتى آخر عملية دفع تلقاها:

```sql
SELECT name, TIMEDIFF(pushed_at, created_at) AS active_for
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

لمزيد من المعلومات، راجع [https://www.sqlite.org/lang_datefunc.html](https://www.sqlite.org/lang_datefunc.html)
