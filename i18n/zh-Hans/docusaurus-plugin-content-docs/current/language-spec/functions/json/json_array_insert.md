---
title: JSON_ARRAY_INSERT
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 云资源清单
description: "StackQL 中的 JSON_ARRAY_INSERT 函数：在 JSON 数组的指定位置插入值，后续元素依次后移。"
image: "/img/stackql-featured-image.png"
---
在 JSON 数组的指定位置插入一个或多个值。位于该位置及其后的现有元素向右移动一位；`$[#]` 追加到末尾。

另请参阅：  
[[` SELECT `]](/language-spec/select) [[` JSON_INSERT `]](/language-spec/functions/json/json_insert) [[` JSON_ARRAY_LENGTH `]](/language-spec/functions/json/json_array_length)

* * * 

## 语法 {#syntax}

```sql
SELECT JSON_ARRAY_INSERT(json_array, path, value [, path, value ...]) FROM <multipartIdentifier>;
```

## 参数 {#arguments}

__*json_array*__  
包含该数组的 JSON 值。

__*path*__  
插入位置的 JSON 路径，例如 `$[0]`、`$[1]` 或 `$[#]`（最后一个元素之后）。

__*value*__  
在该位置插入的值。

## 返回值 {#return-values}
返回修改后的 JSON 字符串。

* * *

## 示例 {#examples}

### 插入和追加 {#insert-and-append}

第一次调用在第二个位置插入，第二次调用追加到末尾：

```sql
SELECT JSON_ARRAY_INSERT('[1, 2, 3]', '$[1]', 'x') AS a,
JSON_ARRAY_INSERT('[1, 2, 3]', '$[#]', 'end') AS b;
```

```
|---------------|-----------------|
|       a       |        b        |
|---------------|-----------------|
| [1,"x",2,3]   | [1,2,3,"end"]   |
|---------------|-----------------|
```

### 在数组字段开头添加值 {#prepend-to-an-array-field}

以下查询在 GitHub 组织中每个仓库的 `topics` 数组开头添加一个值：

```sql
SELECT name, JSON_ARRAY_INSERT(topics, '$[0]', 'stackql') AS topics
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

有关更多信息，请参阅 [https://www.sqlite.org/json1.html#jarrayins](https://www.sqlite.org/json1.html#jarrayins)。
