---
title: OCTET_LENGTH
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 云资源清单
description: "StackQL 中的 OCTET_LENGTH 函数：字符串 UTF-8 编码的字节数。"
image: "/img/stackql-featured-image.png"
---
返回字符串编码后的字节数，而 [`LENGTH`](/language-spec/functions/string/length) 计算的是字符数。

另请参阅：  
[[` SELECT `]](/language-spec/select) [[` LENGTH `]](/language-spec/functions/string/length)

* * * 

## 语法 {#syntax}

```sql
SELECT OCTET_LENGTH(string) FROM <multipartIdentifier>;
```

## 参数 {#arguments}

__*string*__  
字符串或 BLOB。数字按其文本形式计算。

## 返回值 {#return-values}
返回一个整数。如果 *string* 为 `NULL`，则结果为 `NULL`。

* * *

## 示例 {#examples}

### 字符与字节 {#characters-and-bytes}

带重音符号的字符在 UTF-8 中占两个字节：

```sql
SELECT LENGTH('héllo') AS chars, OCTET_LENGTH('héllo') AS bytes;
```

```
|-------|-------|
| bytes | chars |
|-------|-------|
| 6     | 5     |
|-------|-------|
```

有关更多信息，请参阅 [https://www.sqlite.org/lang_corefunc.html#octet_length](https://www.sqlite.org/lang_corefunc.html#octet_length)。
