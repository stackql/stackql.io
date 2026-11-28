---
title: QUOTE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 云资源清单
description: "StackQL 中的 QUOTE 函数：值的 SQL 字面量文本，字符串加单引号，内嵌的引号双写。"
image: "/img/stackql-featured-image.png"
---
以 SQL 字面量形式返回值的文本：字符串用单引号括起，内嵌的单引号双写；数字原样返回；`NULL` 以单词 `NULL` 返回。

另请参阅：  
[[` SELECT `]](/language-spec/select) [[` JSON_QUOTE `]](/language-spec/functions/json/json_quote)

* * * 

## 语法 {#syntax}

```sql
SELECT QUOTE(value) FROM <multipartIdentifier>;
```

## 参数 {#arguments}

__*value*__  
任意值。

## 返回值 {#return-values}
返回一个字符串。

* * *

## 示例 {#examples}

### 将值引用为 SQL 字面量 {#quote-values-as-sql-literals}

以下查询对一个包含撇号的字符串、一个数字和 `NULL` 加引号：

```sql
SELECT QUOTE('it''s') AS s, QUOTE(42) AS n, QUOTE(NULL) AS z;
```

```
|---------|----|------|
|    s    | n  |  z   |
|---------|----|------|
| 'it''s' | 42 | NULL |
|---------|----|------|
```

有关更多信息，请参阅 [https://www.sqlite.org/lang_corefunc.html#quote](https://www.sqlite.org/lang_corefunc.html#quote)。
