---
title: JSON_ARRAY_INSERT
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 雲端資源清單
description: "StackQL 中的 JSON_ARRAY_INSERT 函式：在指定位置將值插入 JSON 陣列，並將後續元素往後移。"
image: "/img/stackql-featured-image.png"
---
在指定位置將一或多個值插入 JSON 陣列。位於該位置及其後的現有元素會向右移一個位置；`$[#]` 會附加至結尾。

另請參閱：  
[[` SELECT `]](/language-spec/select) [[` JSON_INSERT `]](/language-spec/functions/json/json_insert) [[` JSON_ARRAY_LENGTH `]](/language-spec/functions/json/json_array_length)

* * * 

## 語法 {#syntax}

```sql
SELECT JSON_ARRAY_INSERT(json_array, path, value [, path, value ...]) FROM <multipartIdentifier>;
```

## 引數 {#arguments}

__*json_array*__  
包含該陣列的 JSON 值。

__*path*__  
插入位置的 JSON 路徑，例如 `$[0]`、`$[1]` 或 `$[#]`（最後一個元素之後）。

__*value*__  
插入該位置的值。

## 傳回值 {#return-values}
傳回修改後的 JSON 字串。

* * *

## 範例 {#examples}

### 插入和附加 {#insert-and-append}

第一個呼叫在第二個位置插入，第二個呼叫則附加至結尾：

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

### 在陣列欄位開頭加入值 {#prepend-to-an-array-field}

下列查詢在 GitHub 組織中每個存放庫的 `topics` 陣列開頭加入一個值：

```sql
SELECT name, JSON_ARRAY_INSERT(topics, '$[0]', 'stackql') AS topics
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

如需詳細資訊，請參閱 [https://www.sqlite.org/json1.html#jarrayins](https://www.sqlite.org/json1.html#jarrayins)。
