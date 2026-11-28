---
title: JSON
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 雲端資源清單
description: "StackQL 中的 JSON 函式：驗證 JSON 值並以標準的精簡形式傳回，接受 JSON5 輸入。"
image: "/img/stackql-featured-image.png"
---
檢查引數是否為有效的 JSON，並以標準的精簡形式傳回。接受 JSON5 輸入（例如未加引號的鍵），並將其轉換為標準 JSON。

另請參閱：  
[[` SELECT `]](/language-spec/select) [[` JSON_VALID `]](/language-spec/functions/json/json_valid) [[` JSON_PRETTY `]](/language-spec/functions/json/json_pretty)

* * * 

## 語法 {#syntax}

```sql
SELECT JSON(json_value) FROM <multipartIdentifier>;
```

## 引數 {#arguments}

__*json_value*__  
JSON 或 JSON5 字串。

## 傳回值 {#return-values}
傳回 JSON 字串。不是有效 JSON 或 JSON5 的引數會擲回錯誤；請先使用 [`JSON_VALID`](/language-spec/functions/json/json_valid) 測試值。

* * *

## 範例 {#examples}

### 精簡 JSON 值 {#minify-a-json-value}

空白字元會被移除：

```sql
SELECT JSON(' { "a" : [1, 2] } ') AS v;
```

```
|-------------|
|      v      |
|-------------|
| {"a":[1,2]} |
|-------------|
```

### 將 JSON5 轉換為 JSON {#convert-json5-to-json}

結果中未加引號的鍵會加上引號：

```sql
SELECT JSON('{a:1}') AS v;
```

```
|---------|
|    v    |
|---------|
| {"a":1} |
|---------|
```

如需詳細資訊，請參閱 [https://www.sqlite.org/json1.html#jmini](https://www.sqlite.org/json1.html#jmini)。
