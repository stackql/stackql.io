---
title: SOUNDEX
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 云资源清单
description: "StackQL 中的 SOUNDEX 函数：字符串的四字符 Soundex 编码，用于匹配发音相似的名称。"
image: "/img/stackql-featured-image.png"
---
返回字符串的四字符 Soundex 编码，以便匹配在英语中发音相似的名称，例如 `Robert` 和 `Rupert`。

另请参阅：  
[[` SELECT `]](/language-spec/select) [[` LOWER `]](/language-spec/functions/string/lower)

* * * 

## 语法 {#syntax}

```sql
SELECT SOUNDEX(string) FROM <multipartIdentifier>;
```

## 参数 {#arguments}

__*string*__  
字符串。

## 返回值 {#return-values}
返回一个四字符的字符串，由一个字母后跟三个数字组成。对于 `NULL` 或不含 ASCII 字母的字符串，结果为 `?000`。

* * *

## 示例 {#examples}

### 按发音比较名称 {#compare-names-by-sound}

`Robert` 和 `Rupert` 的编码相同：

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

有关更多信息，请参阅 [https://www.sqlite.org/lang_corefunc.html#soundex](https://www.sqlite.org/lang_corefunc.html#soundex)。
