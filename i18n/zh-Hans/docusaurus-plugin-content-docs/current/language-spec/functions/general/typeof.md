---
title: TYPEOF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 云资源清单
description: "StackQL 中的 TYPEOF 函数：值的存储类型，为 null、integer、real、text 或 blob 之一。"
image: "/img/stackql-featured-image.png"
---
返回值的存储类型：`null`、`integer`、`real`、`text` 或 `blob`。Provider 响应中的对象和数组字段以 JSON 文本形式存储，因此报告为 `text`。

另请参阅：  
[[` SELECT `]](/language-spec/select) [[ 数据类型 ]](/language-spec/data-types) [[` JSON_TYPE `]](/language-spec/functions/json/json_type)

* * * 

## 语法 {#syntax}

```sql
SELECT TYPEOF(expression) FROM <multipartIdentifier>;
```

## 参数 {#arguments}

__*expression*__  
任意表达式。

## 返回值 {#return-values}
返回一个字符串。

* * *

## 示例 {#examples}

### 字面量值的类型 {#types-of-literal-values}

每个字面量报告其自身的类型：

```sql
SELECT TYPEOF(42) AS i, TYPEOF(4.2) AS r, TYPEOF('42') AS t, TYPEOF(NULL) AS n, TYPEOF(x'00') AS b;
```

```
|------|---------|------|------|------|
|  b   |    i    |  n   |  r   |  t   |
|------|---------|------|------|------|
| blob | integer | null | real | text |
|------|---------|------|------|------|
```

### Provider 字段的类型 {#types-of-provider-fields}

以下查询显示 GitHub 仓库行中一个整数字段、一个数组字段和一个有时缺失的对象字段的类型：

```sql
SELECT name,
TYPEOF(stargazers_count) AS stars_type,
TYPEOF(topics) AS topics_type,
TYPEOF(license) AS license_type
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

有关更多信息，请参阅 [https://www.sqlite.org/lang_corefunc.html#typeof](https://www.sqlite.org/lang_corefunc.html#typeof)。
