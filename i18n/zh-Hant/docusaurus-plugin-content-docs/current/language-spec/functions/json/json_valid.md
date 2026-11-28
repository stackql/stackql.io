---
title: JSON_VALID
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 雲端資源清單
description: "StackQL 中的 JSON_VALID 和 JSON_ERROR_POSITION 函式：測試值是否為有效的 JSON，並找出第一個語法錯誤的位置。"
image: "/img/stackql-featured-image.png"
---
測試字串是否為格式正確的 JSON。`JSON_ERROR_POSITION` 則改為傳回第一個語法錯誤的位置。

另請參閱：  
[[` SELECT `]](/language-spec/select) [[` JSON `]](/language-spec/functions/json/json-fn) [[` JSON_TYPE `]](/language-spec/functions/json/json_type)

* * * 

## 語法 {#syntax}

```sql
SELECT JSON_VALID(value) FROM <multipartIdentifier>;
SELECT JSON_ERROR_POSITION(value) FROM <multipartIdentifier>;
```

## 引數 {#arguments}

__*value*__  
要測試的字串。

## 傳回值 {#return-values}
`JSON_VALID` 對格式正確的 JSON（RFC 8259）傳回 `1`，否則傳回 `0`，包括未加引號的鍵這類 JSON5；對 `NULL` 的結果為 `NULL`。`JSON_ERROR_POSITION` 對有效的 JSON 傳回 `0`，否則傳回第一個錯誤從 1 起算的字元位置。

* * *

## 範例 {#examples}

### 測試值 {#test-values}

第二個值有未加引號的鍵，因此不是有效的 JSON：

```sql
SELECT JSON_VALID('{"a": 1}') AS a, JSON_VALID('{a: 1}') AS b, JSON_VALID(NULL) AS c;
```

```
|---|---|------|
| a | b |  c   |
|---|---|------|
| 1 | 0 | null |
|---|---|------|
```

### 找出語法錯誤 {#locate-a-syntax-error}

第二個值在冒號後缺少值：

```sql
SELECT JSON_ERROR_POSITION('{"a": 1}') AS a, JSON_ERROR_POSITION('{"a": }') AS b;
```

```
|---|---|
| a | b |
|---|---|
| 0 | 6 |
|---|---|
```

如需詳細資訊，請參閱 [https://www.sqlite.org/json1.html#jvalid](https://www.sqlite.org/json1.html#jvalid)。
