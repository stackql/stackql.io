---
title: JSON_QUOTE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 云资源清单
description: "StackQL 中的 JSON_QUOTE 函数：将 SQL 值转换为其 JSON 表示形式，为字符串加引号并转义。"
image: "/img/stackql-featured-image.png"
---
将 SQL 值转换为其 JSON 表示形式：字符串用双引号括起并转义特殊字符，数字作为 JSON 数字返回，`NULL` 作为 JSON `null` 返回。

另请参阅：  
[[` SELECT `]](/language-spec/select) [[` QUOTE `]](/language-spec/functions/string/quote) [[` JSON_OBJECT `]](/language-spec/functions/json/json_object)

* * * 

## 语法 {#syntax}

```sql
SELECT JSON_QUOTE(value) FROM <multipartIdentifier>;
```

## 参数 {#arguments}

__*value*__  
字符串、数字或 `NULL`。

## 返回值 {#return-values}
以字符串形式返回 JSON 值。

* * *

## 示例 {#examples}

### 将值引用为 JSON {#quote-values-as-json}

嵌入的双引号被转义：

```sql
SELECT JSON_QUOTE('say "hi"') AS a, JSON_QUOTE(3.5) AS b, JSON_QUOTE(NULL) AS c;
```

```
|--------------|-----|------|
|      a       |  b  |  c   |
|--------------|-----|------|
| "say \"hi\"" | 3.5 | null |
|--------------|-----|------|
```

有关更多信息，请参阅 [https://www.sqlite.org/json1.html#jquote](https://www.sqlite.org/json1.html#jquote)。
