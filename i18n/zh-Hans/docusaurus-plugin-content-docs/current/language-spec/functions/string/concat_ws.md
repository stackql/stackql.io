---
title: CONCAT_WS
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 云资源清单
description: "StackQL 中的 CONCAT_WS 函数：将值拼接为一个字符串并在值之间插入分隔符，跳过 NULL 值。"
image: "/img/stackql-featured-image.png"
---
将第一个参数之后的各参数拼接为一个字符串，并将第一个参数作为分隔符置于它们之间。`NULL` 值及其分隔符会被跳过。

另请参阅：  
[[` SELECT `]](/language-spec/select) [[` CONCAT `]](/language-spec/functions/string/concat) [[ 拼接 ]](/language-spec/functions/string/concatenation)

* * * 

## 语法 {#syntax}

```sql
SELECT CONCAT_WS(separator, value [, value ...]) FROM <multipartIdentifier>;
```

## 参数 {#arguments}

__*separator*__  
置于相邻值之间的字符串。

__*value*__  
一个或多个表达式。数字会转换为文本。

## 返回值 {#return-values}
返回一个字符串。如果 *separator* 为 `NULL`，则结果为 `NULL`。

* * *

## 示例 {#examples}

### 使用分隔符拼接值 {#join-values-with-a-separator}

`NULL` 值及其分隔符被省略：

```sql
SELECT CONCAT_WS('-', 'a', 'b', NULL, 'c') AS v;
```

```
|-------|
|   v   |
|-------|
| a-b-c |
|-------|
```

### 根据列构建路径 {#build-a-path-from-columns}

以下查询为 GitHub 组织中的每个仓库构建 `owner/repository/branch` 路径：

```sql
SELECT CONCAT_WS('/', 'stackql-labs', name, default_branch) AS repo_path
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

有关更多信息，请参阅 [https://www.sqlite.org/lang_corefunc.html#concat_ws](https://www.sqlite.org/lang_corefunc.html#concat_ws)。
