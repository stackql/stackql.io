---
title: PRINTF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 云资源清单
description: "StackQL 中的 PRINTF 函数：使用 C printf 风格的格式字符串将值格式化为字符串。"
image: "/img/stackql-featured-image.png"
---
按照 C `printf` 风格的格式字符串将参数格式化为字符串。

另请参阅：  
[[` SELECT `]](/language-spec/select) [[` CONCAT `]](/language-spec/functions/string/concat)

* * * 

## 语法 {#syntax}

```sql
SELECT PRINTF(format [, value ...]) FROM <multipartIdentifier>;
```

## 参数 {#arguments}

__*format*__  
格式字符串。转换包括 `%d`（整数）、`%f`（浮点数，例如 `%.2f`）、`%s`（字符串）、`%x`（十六进制）、`%q`（加 SQL 引号的字符串）和 `%%`（字面百分号），可带可选的标志、宽度和精度，例如 `%-30s` 或 `%08d`。

__*value*__  
按顺序代入各转换的值。

> StackQL 只接受 `PRINTF`；StackQL 解析器不接受 SQLite 同样提供的 `FORMAT` 别名。

## 返回值 {#return-values}
返回一个字符串。

* * *

## 示例 {#examples}

### 格式化数字 {#format-numbers}

以下查询将数字舍入到两位小数并附加字面百分号，用零填充整数，并以十六进制输出一个数字：

```sql
SELECT PRINTF('%.2f%%', 12.3456) AS pct, PRINTF('%08d', 42) AS padded, PRINTF('%x', 255) AS hex;
```

```
|-----|----------|--------|
| hex |  padded  |  pct   |
|-----|----------|--------|
| ff  | 00000042 | 12.35% |
|-----|----------|--------|
```

### 在文本报告中对齐列 {#align-columns-in-a-text-report}

以下查询将仓库名称填充到固定宽度，并将其星标数右对齐：

```sql
SELECT PRINTF('%-35s %5d stars', name, stargazers_count) AS line
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

有关更多信息，请参阅 [https://www.sqlite.org/printf.html](https://www.sqlite.org/printf.html)。
