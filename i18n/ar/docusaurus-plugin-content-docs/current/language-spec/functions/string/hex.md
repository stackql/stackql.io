---
title: HEX
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - جرد الموارد السحابية
description: "الدالة HEX في StackQL: تمثيل بايتات قيمة بالنظام الست عشري بأحرف كبيرة."
image: "/img/stackql-featured-image.png"
---
تعيد بايتات قيمة في صورة سلسلة نصية بالنظام الست عشري بأحرف كبيرة.  يحول العدد إلى شكله النصي أولًا، لذلك ترمز `HEX(255)` الأحرف `255` وليس العدد الصحيح.

راجع أيضًا:  
[[` SELECT `]](/language-spec/select) [[` PRINTF `]](/language-spec/functions/string/printf) [[ MD5 ]](/language-spec/functions/hash/md5)

* * * 

## بناء الجملة {#syntax}

```sql
SELECT HEX(value) FROM <multipartIdentifier>;
```

## الوسيطات {#arguments}

__*value*__  
سلسلة نصية أو عدد أو BLOB.

## القيمة المرجعة {#return-values}
تعيد سلسلة نصية.  تعيد `HEX(NULL)` سلسلة نصية فارغة.

* * *

## أمثلة {#examples}

### ترميز القيم بالنظام الست عشري {#encode-values-as-hexadecimal}

يرمز الاستعلام التالي سلسلة نصية وعددًا:

```sql
SELECT HEX('stackql') AS h, HEX(255) AS n;
```

```
|----------------|--------|
|       h        |   n    |
|----------------|--------|
| 737461636B716C | 323535 |
|----------------|--------|
```

لمزيد من المعلومات، راجع [https://www.sqlite.org/lang_corefunc.html#hex](https://www.sqlite.org/lang_corefunc.html#hex)
