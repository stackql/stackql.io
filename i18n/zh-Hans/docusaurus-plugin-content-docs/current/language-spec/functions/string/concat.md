---
title: CONCAT
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 云资源清单
description: "StackQL 中的 CONCAT 函数：将任意数量的值拼接为一个字符串，跳过 NULL 参数。"
image: "/img/stackql-featured-image.png"
---
将参数拼接为一个字符串。`NULL` 参数会被跳过，这与 [`||` 运算符](/language-spec/functions/string/concatenation)不同，后者在任一操作数为 `NULL` 时返回 `NULL`。

另请参阅：  
[[` SELECT `]](/language-spec/select) [[` CONCAT_WS `]](/language-spec/functions/string/concat_ws) [[ 拼接 ]](/language-spec/functions/string/concatenation)

* * * 

## 语法 {#syntax}

```sql
SELECT CONCAT(value [, value ...]) FROM <multipartIdentifier>;
```

## 参数 {#arguments}

__*value*__  
一个或多个表达式。数字会转换为文本。

## 返回值 {#return-values}
返回一个字符串。如果所有参数均为 `NULL`，则结果为空字符串。

* * *

## 示例 {#examples}

### 跳过 NULL 值 {#skip-null-values}

`NULL` 参数不会给结果增加任何内容：

```sql
SELECT CONCAT('stackql', '-', NULL, 'labs') AS v;
```

```
|--------------|
|      v       |
|--------------|
| stackql-labs |
|--------------|
```

### 根据列构建标签 {#build-a-label-from-columns}

以下查询用主要语言为 GitHub 组织中的每个仓库加上标签：

```sql
SELECT name, CONCAT(name, ' (', language, ')') AS label
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

有关更多信息，请参阅 [https://www.sqlite.org/lang_corefunc.html#concat](https://www.sqlite.org/lang_corefunc.html#concat)。
