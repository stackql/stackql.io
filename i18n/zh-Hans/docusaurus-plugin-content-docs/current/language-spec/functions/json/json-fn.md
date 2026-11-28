---
title: JSON
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 云资源清单
description: "StackQL 中的 JSON 函数：验证 JSON 值并以规范的压缩形式返回，接受 JSON5 输入。"
image: "/img/stackql-featured-image.png"
---
检查参数是否为有效的 JSON，并以规范的压缩形式返回。JSON5 输入（例如不带引号的键）会被接受并转换为标准 JSON。

另请参阅：  
[[` SELECT `]](/language-spec/select) [[` JSON_VALID `]](/language-spec/functions/json/json_valid) [[` JSON_PRETTY `]](/language-spec/functions/json/json_pretty)

* * * 

## 语法 {#syntax}

```sql
SELECT JSON(json_value) FROM <multipartIdentifier>;
```

## 参数 {#arguments}

__*json_value*__  
JSON 或 JSON5 字符串。

## 返回值 {#return-values}
返回一个 JSON 字符串。参数不是有效的 JSON 或 JSON5 时会抛出错误；可先使用 [`JSON_VALID`](/language-spec/functions/json/json_valid) 测试值。

* * *

## 示例 {#examples}

### 压缩 JSON 值 {#minify-a-json-value}

空白字符被移除：

```sql
SELECT JSON(' { "a" : [1, 2] } ') AS v;
```

```
|-------------|
|      v      |
|-------------|
| {"a":[1,2]} |
|-------------|
```

### 将 JSON5 转换为 JSON {#convert-json5-to-json}

结果中不带引号的键加上了引号：

```sql
SELECT JSON('{a:1}') AS v;
```

```
|---------|
|    v    |
|---------|
| {"a":1} |
|---------|
```

有关更多信息，请参阅 [https://www.sqlite.org/json1.html#jmini](https://www.sqlite.org/json1.html#jmini)。
