---
title: CONCAT
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 雲端資源清單
description: "StackQL 中的 CONCAT 函式：將任意數量的值串連成一個字串，並略過 NULL 引數。"
image: "/img/stackql-featured-image.png"
---
將其引數串連成一個字串。`NULL` 引數會被略過，這點與 [`||` 運算子](/language-spec/functions/string/concatenation)不同，後者在任一運算元為 `NULL` 時會傳回 `NULL`。

另請參閱：  
[[` SELECT `]](/language-spec/select) [[` CONCAT_WS `]](/language-spec/functions/string/concat_ws) [[ 串連 ]](/language-spec/functions/string/concatenation)

* * * 

## 語法 {#syntax}

```sql
SELECT CONCAT(value [, value ...]) FROM <multipartIdentifier>;
```

## 引數 {#arguments}

__*value*__  
一或多個運算式。數字會轉換為文字。

## 傳回值 {#return-values}
傳回字串。如果每個引數都是 `NULL`，結果為空字串。

* * *

## 範例 {#examples}

### 略過 NULL 值 {#skip-null-values}

`NULL` 引數不會在結果中加入任何內容：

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

### 從資料行建立標籤 {#build-a-label-from-columns}

下列查詢以 GitHub 組織中每個存放庫的主要語言為其加上標籤：

```sql
SELECT name, CONCAT(name, ' (', language, ')') AS label
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

如需詳細資訊，請參閱 [https://www.sqlite.org/lang_corefunc.html#concat](https://www.sqlite.org/lang_corefunc.html#concat)。
