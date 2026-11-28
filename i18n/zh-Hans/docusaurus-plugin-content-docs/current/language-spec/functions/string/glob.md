---
title: GLOB
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 云资源清单
description: "StackQL 中的 GLOB 函数：使用区分大小写的 Unix 风格通配符将字符串与模式进行匹配。"
image: "/img/stackql-featured-image.png"
---
测试字符串是否与使用 Unix 文件名通配符的模式匹配。匹配区分大小写：`*` 匹配任意字符序列，`?` 匹配一个字符，`[...]` 匹配集合中的一个字符。

另请参阅：  
[[` SELECT `]](/language-spec/select) [[` REGEXP_LIKE `]](/language-spec/functions/re/regexp_like) [[` INSTR `]](/language-spec/functions/string/instr)

* * * 

## 语法 {#syntax}

```sql
SELECT GLOB(pattern, string) FROM <multipartIdentifier>;
```

## 参数 {#arguments}

__*pattern*__  
通配符模式。

__*string*__  
要与模式进行匹配测试的字符串。

> StackQL 解析器不接受运算符形式 `string GLOB pattern`；请使用函数形式。

## 返回值 {#return-values}
当 *string* 与 *pattern* 匹配时返回真值，否则返回假值：在没有 Provider 关系的查询中为 `1` 或 `0`，针对 Provider 行求值时为 `true` 或 `false`。应将其用作条件，而不是将结果与数字进行比较。

* * *

## 示例 {#examples}

### 区分大小写的匹配 {#case-sensitive-matching}

第二个模式不匹配，因为 `GLOB` 比较时区分大小写：

```sql
SELECT GLOB('*.io', 'stackql.io') AS a, GLOB('*.IO', 'stackql.io') AS b;
```

```
|---|---|
| a | b |
|---|---|
| 1 | 0 |
|---|---|
```

### 按名称模式过滤行 {#filter-rows-by-a-name-pattern}

以下查询返回 GitHub 组织中名称以 `docusaurus-plugin-` 开头的仓库：

```sql
SELECT name
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND GLOB('docusaurus-plugin-*', name);
```

有关更多信息，请参阅 [https://www.sqlite.org/lang_corefunc.html#glob](https://www.sqlite.org/lang_corefunc.html#glob)。
