---
title: CONCAT_WS
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 雲端資源清單
description: "StackQL 中的 CONCAT_WS 函式：以分隔符號將值串連成一個字串，並略過 NULL 值。"
image: "/img/stackql-featured-image.png"
---
將第一個引數之後的引數串連成一個字串，並將第一個引數作為分隔符號放在它們之間。`NULL` 值及其分隔符號會被略過。

另請參閱：  
[[` SELECT `]](/language-spec/select) [[` CONCAT `]](/language-spec/functions/string/concat) [[ 串連 ]](/language-spec/functions/string/concatenation)

* * * 

## 語法 {#syntax}

```sql
SELECT CONCAT_WS(separator, value [, value ...]) FROM <multipartIdentifier>;
```

## 引數 {#arguments}

__*separator*__  
放在相鄰值之間的字串。

__*value*__  
一或多個運算式。數字會轉換為文字。

## 傳回值 {#return-values}
傳回字串。如果 *separator* 為 `NULL`，結果為 `NULL`。

* * *

## 範例 {#examples}

### 以分隔符號串連值 {#join-values-with-a-separator}

`NULL` 值及其分隔符號會被省略：

```sql
SELECT CONCAT_WS('-', 'a', 'b', NULL, 'c') AS v;
```

```
|-------|
|   v   |
|-------|
| a-b-c |
|-------|
```

### 從資料行建立路徑 {#build-a-path-from-columns}

下列查詢為 GitHub 組織中的每個存放庫建立 `owner/repository/branch` 路徑：

```sql
SELECT CONCAT_WS('/', 'stackql-labs', name, default_branch) AS repo_path
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

如需詳細資訊，請參閱 [https://www.sqlite.org/lang_corefunc.html#concat_ws](https://www.sqlite.org/lang_corefunc.html#concat_ws)。
