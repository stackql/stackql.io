---
title: GLOB
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 雲端資源清單
description: "StackQL 中的 GLOB 函式：以區分大小寫的 Unix 樣式萬用字元，將字串與模式比對。"
image: "/img/stackql-featured-image.png"
---
測試字串是否與使用 Unix 檔案名稱萬用字元的模式相符。比對會區分大小寫：`*` 比對任意字元序列，`?` 比對一個字元，`[...]` 比對集合中的一個字元。

另請參閱：  
[[` SELECT `]](/language-spec/select) [[` REGEXP_LIKE `]](/language-spec/functions/re/regexp_like) [[` INSTR `]](/language-spec/functions/string/instr)

* * * 

## 語法 {#syntax}

```sql
SELECT GLOB(pattern, string) FROM <multipartIdentifier>;
```

## 引數 {#arguments}

__*pattern*__  
萬用字元模式。

__*string*__  
要與模式比對的字串。

> StackQL 剖析器不接受運算子形式 `string GLOB pattern`；請使用函式形式。

## 傳回值 {#return-values}
當 *string* 與 *pattern* 相符時傳回真值，否則傳回假值：在沒有 Provider 關聯的查詢中為 `1` 或 `0`，在針對 Provider 資料列求值時為 `true` 或 `false`。請將它當作條件使用，而不要將結果與數字比較。

* * *

## 範例 {#examples}

### 區分大小寫的比對 {#case-sensitive-matching}

第二個模式不相符，因為 `GLOB` 會區分大小寫：

```sql
SELECT GLOB('*.io', 'stackql.io') AS a, GLOB('*.IO', 'stackql.io') AS b;
```

```
|---|---|
| a | b |
|---|---|
| 1 | 0 |
|---|---|
```

### 依名稱模式篩選資料列 {#filter-rows-by-a-name-pattern}

下列查詢傳回 GitHub 組織中名稱以 `docusaurus-plugin-` 開頭的存放庫：

```sql
SELECT name
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND GLOB('docusaurus-plugin-*', name);
```

如需詳細資訊，請參閱 [https://www.sqlite.org/lang_corefunc.html#glob](https://www.sqlite.org/lang_corefunc.html#glob)。
