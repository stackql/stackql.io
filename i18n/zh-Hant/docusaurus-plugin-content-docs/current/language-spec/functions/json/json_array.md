---
title: JSON_ARRAY
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 雲端資源清單
description: "StackQL 中的 JSON_ARRAY 函式：從一連串的值建立 JSON 陣列。"
image: "/img/stackql-featured-image.png"
---
傳回以其引數為元素的 JSON 陣列。字串會成為 JSON 字串，數字成為 JSON 數字，`NULL` 成為 JSON `null`；由其他 JSON 函式產生的 JSON 值會以 JSON 內嵌，而不是以字串內嵌。

另請參閱：  
[[` SELECT `]](/language-spec/select) [[` JSON_OBJECT `]](/language-spec/functions/json/json_object) [[` JSON_GROUP_ARRAY `]](/language-spec/functions/json/json_group_array)

* * * 

## 語法 {#syntax}

```sql
SELECT JSON_ARRAY([value, ...]) FROM <multipartIdentifier>;
```

## 引數 {#arguments}

__*value*__  
零個或多個值。

## 傳回值 {#return-values}
傳回 JSON 陣列字串。

* * *

## 範例 {#examples}

### 從常值建立陣列 {#build-an-array-from-literals}

最後一個元素來自 `JSON` 函式，因此會以陣列形式內嵌：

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

### 從資料行建立陣列 {#build-an-array-from-columns}

下列查詢以一個陣列傳回 GitHub 組織中每個存放庫的名稱、星號數和 fork 數：

```sql
SELECT name, JSON_ARRAY(name, stargazers_count, forks_count) AS stats
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

如需詳細資訊，請參閱 [https://www.sqlite.org/json1.html#jarray](https://www.sqlite.org/json1.html#jarray)。
