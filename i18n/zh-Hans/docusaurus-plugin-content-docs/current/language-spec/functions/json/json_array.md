---
title: JSON_ARRAY
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 云资源清单
description: "StackQL 中的 JSON_ARRAY 函数：根据值列表构建 JSON 数组。"
image: "/img/stackql-featured-image.png"
---
返回以各参数为元素的 JSON 数组。字符串变为 JSON 字符串，数字变为 JSON 数字，`NULL` 变为 JSON `null`；由其他 JSON 函数生成的 JSON 值作为 JSON 而非字符串嵌入。

另请参阅：  
[[` SELECT `]](/language-spec/select) [[` JSON_OBJECT `]](/language-spec/functions/json/json_object) [[` JSON_GROUP_ARRAY `]](/language-spec/functions/json/json_group_array)

* * * 

## 语法 {#syntax}

```sql
SELECT JSON_ARRAY([value, ...]) FROM <multipartIdentifier>;
```

## 参数 {#arguments}

__*value*__  
零个或多个值。

## 返回值 {#return-values}
返回一个 JSON 数组字符串。

* * *

## 示例 {#examples}

### 根据字面量构建数组 {#build-an-array-from-literals}

最后一个元素作为数组嵌入，因为它来自 `JSON` 函数：

```sql
SELECT JSON_ARRAY(1, 2.5, 'three', NULL, JSON('[4]')) AS v;
```

```
|----------------------------|
|             v              |
|----------------------------|
| [1,2.5,"three",null,[4]]   |
|----------------------------|
```

### 根据列构建数组 {#build-an-array-from-columns}

以下查询将 GitHub 组织中每个仓库的名称、星标数和 fork 数作为一个数组返回：

```sql
SELECT name, JSON_ARRAY(name, stargazers_count, forks_count) AS stats
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

有关更多信息，请参阅 [https://www.sqlite.org/json1.html#jarray](https://www.sqlite.org/json1.html#jarray)。
