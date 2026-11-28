---
title: UNICODE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 云资源清单
description: "StackQL 中的 UNICODE 函数：字符串第一个字符的 Unicode 码位。"
image: "/img/stackql-featured-image.png"
---
返回字符串第一个字符的 Unicode 码位数值。

另请参阅：  
[[` SELECT `]](/language-spec/select) [[` CHAR `]](/language-spec/functions/string/char)

* * * 

## 语法 {#syntax}

```sql
SELECT UNICODE(string) FROM <multipartIdentifier>;
```

## 参数 {#arguments}

__*string*__  
字符串。

## 返回值 {#return-values}
返回一个整数。对于 `NULL` 或空字符串，结果为 `NULL`。

* * *

## 示例 {#examples}

### 第一个字符的码位 {#code-point-of-the-first-character}

以下查询返回 `S` 和 `é` 的码位：

```sql
SELECT UNICODE('StackQL') AS a, UNICODE('é') AS b;
```

```
|----|-----|
| a  |  b  |
|----|-----|
| 83 | 233 |
|----|-----|
```

有关更多信息，请参阅 [https://www.sqlite.org/lang_corefunc.html#unicode](https://www.sqlite.org/lang_corefunc.html#unicode)。
