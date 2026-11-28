---
title: JSON_PRETTY
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 云资源清单
description: "StackQL 中的 JSON_PRETTY 函数：将 JSON 值格式化为带缩进的多行形式，便于阅读。"
image: "/img/stackql-featured-image.png"
---
返回格式化为带缩进的多行形式的 JSON 值，用于阅读嵌套的 Provider 字段。

另请参阅：  
[[` SELECT `]](/language-spec/select) [[` JSON `]](/language-spec/functions/json/json-fn) [[` JSON_EXTRACT `]](/language-spec/functions/json/json_extract)

* * * 

## 语法 {#syntax}

```sql
SELECT JSON_PRETTY(json_value [, indent]) FROM <multipartIdentifier>;
```

## 参数 {#arguments}

__*json_value*__  
JSON 字符串。

__*indent*__  
可选。每一级缩进使用的字符串。省略时为四个空格。

## 返回值 {#return-values}
返回一个 JSON 字符串。参数不是有效的 JSON 时会抛出错误。

* * *

## 示例 {#examples}

### 使用两个空格缩进 {#indent-with-two-spaces}

第二个参数设置缩进：

```sql
SELECT JSON_PRETTY('{"a":[1,2]}', '  ') AS v;
```

```
{
  "a": [
    1,
    2
  ]
}
```

### 读取嵌套的 Provider 字段 {#read-a-nested-provider-field}

以下查询格式化 GitHub 组织中某个仓库的 `license` 对象：

```sql
SELECT name, JSON_PRETTY(license) AS license
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND license IS NOT NULL
LIMIT 1;
```

有关更多信息，请参阅 [https://www.sqlite.org/json1.html#jpretty](https://www.sqlite.org/json1.html#jpretty)。
