---
title: JSON_VALID
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 云资源清单
description: "StackQL 中的 JSON_VALID 和 JSON_ERROR_POSITION 函数：测试值是否为有效的 JSON，并定位第一个语法错误。"
image: "/img/stackql-featured-image.png"
---
测试字符串是否为格式正确的 JSON。`JSON_ERROR_POSITION` 则返回第一个语法错误的位置。

另请参阅：  
[[` SELECT `]](/language-spec/select) [[` JSON `]](/language-spec/functions/json/json-fn) [[` JSON_TYPE `]](/language-spec/functions/json/json_type)

* * * 

## 语法 {#syntax}

```sql
SELECT JSON_VALID(value) FROM <multipartIdentifier>;
SELECT JSON_ERROR_POSITION(value) FROM <multipartIdentifier>;
```

## 参数 {#arguments}

__*value*__  
要测试的字符串。

## 返回值 {#return-values}
对于格式正确的 JSON（RFC 8259），`JSON_VALID` 返回 `1`，否则返回 `0`，包括不带引号的键等 JSON5；对于 `NULL`，结果为 `NULL`。对于有效的 JSON，`JSON_ERROR_POSITION` 返回 `0`，否则返回第一个错误的字符位置（从 1 开始计数）。

* * *

## 示例 {#examples}

### 测试值 {#test-values}

第二个值包含不带引号的键，因此不是有效的 JSON：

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

### 定位语法错误 {#locate-a-syntax-error}

第二个值在冒号后缺少值：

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

有关更多信息，请参阅 [https://www.sqlite.org/json1.html#jvalid](https://www.sqlite.org/json1.html#jvalid)。
