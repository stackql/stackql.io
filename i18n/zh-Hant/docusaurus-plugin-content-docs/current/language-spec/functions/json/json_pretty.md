---
title: JSON_PRETTY
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 雲端資源清單
description: "StackQL 中的 JSON_PRETTY 函式：將 JSON 值格式化為多行並加上縮排，以便閱讀。"
image: "/img/stackql-featured-image.png"
---
傳回格式化為多行並加上縮排的 JSON 值，以便閱讀巢狀的 Provider 欄位。

另請參閱：  
[[` SELECT `]](/language-spec/select) [[` JSON `]](/language-spec/functions/json/json-fn) [[` JSON_EXTRACT `]](/language-spec/functions/json/json_extract)

* * * 

## 語法 {#syntax}

```sql
SELECT JSON_PRETTY(json_value [, indent]) FROM <multipartIdentifier>;
```

## 引數 {#arguments}

__*json_value*__  
JSON 字串。

__*indent*__  
選用。每一層縮排所使用的字串。省略時為四個空格。

## 傳回值 {#return-values}
傳回 JSON 字串。不是有效 JSON 的引數會擲回錯誤。

* * *

## 範例 {#examples}

### 以兩個空格縮排 {#indent-with-two-spaces}

第二個引數設定縮排：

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

### 讀取巢狀的 Provider 欄位 {#read-a-nested-provider-field}

下列查詢格式化 GitHub 組織中某個存放庫的 `license` 物件：

```sql
SELECT name, JSON_PRETTY(license) AS license
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND license IS NOT NULL
LIMIT 1;
```

如需詳細資訊，請參閱 [https://www.sqlite.org/json1.html#jpretty](https://www.sqlite.org/json1.html#jpretty)。
