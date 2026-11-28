---
title: JSON_QUOTE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 雲端資源清單
description: "StackQL 中的 JSON_QUOTE 函式：將 SQL 值轉換為其 JSON 表示法，並為字串加上引號和逸出。"
image: "/img/stackql-featured-image.png"
---
將 SQL 值轉換為其 JSON 表示法：字串會以雙引號括住並逸出特殊字元，數字會以 JSON 數字傳回，`NULL` 則以 JSON `null` 傳回。

另請參閱：  
[[` SELECT `]](/language-spec/select) [[` QUOTE `]](/language-spec/functions/string/quote) [[` JSON_OBJECT `]](/language-spec/functions/json/json_object)

* * * 

## 語法 {#syntax}

```sql
SELECT JSON_QUOTE(value) FROM <multipartIdentifier>;
```

## 引數 {#arguments}

__*value*__  
字串、數字或 `NULL`。

## 傳回值 {#return-values}
以字串形式傳回 JSON 值。

* * *

## 範例 {#examples}

### 將值加上 JSON 引號 {#quote-values-as-json}

內嵌的雙引號會經過逸出：

```sql
SELECT JSON_QUOTE('say "hi"') AS a, JSON_QUOTE(3.5) AS b, JSON_QUOTE(NULL) AS c;
```

```
|--------------|-----|------|
|      a       |  b  |  c   |
|--------------|-----|------|
| "say \"hi\"" | 3.5 | null |
|--------------|-----|------|
```

如需詳細資訊，請參閱 [https://www.sqlite.org/json1.html#jquote](https://www.sqlite.org/json1.html#jquote)。
