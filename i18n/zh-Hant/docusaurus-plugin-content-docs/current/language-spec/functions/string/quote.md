---
title: QUOTE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 雲端資源清單
description: "StackQL 中的 QUOTE 函式：值的 SQL 常值文字，字串以單引號括住，內嵌的引號會加倍。"
image: "/img/stackql-featured-image.png"
---
以 SQL 常值傳回值的文字：字串會以單引號括住，內嵌的單引號會加倍，數字會原樣傳回，`NULL` 則以單字 `NULL` 傳回。

另請參閱：  
[[` SELECT `]](/language-spec/select) [[` JSON_QUOTE `]](/language-spec/functions/json/json_quote)

* * * 

## 語法 {#syntax}

```sql
SELECT QUOTE(value) FROM <multipartIdentifier>;
```

## 引數 {#arguments}

__*value*__  
任何值。

## 傳回值 {#return-values}
傳回字串。

* * *

## 範例 {#examples}

### 將值轉為 SQL 常值 {#quote-values-as-sql-literals}

下列查詢為包含撇號的字串、數字和 `NULL` 加上引號：

```sql
SELECT QUOTE('it''s') AS s, QUOTE(42) AS n, QUOTE(NULL) AS z;
```

```
|---------|----|------|
|    s    | n  |  z   |
|---------|----|------|
| 'it''s' | 42 | NULL |
|---------|----|------|
```

如需詳細資訊，請參閱 [https://www.sqlite.org/lang_corefunc.html#quote](https://www.sqlite.org/lang_corefunc.html#quote)。
