---
title: UNICODE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 雲端資源清單
description: "StackQL 中的 UNICODE 函式：字串第一個字元的 Unicode 字碼指標。"
image: "/img/stackql-featured-image.png"
---
傳回字串第一個字元的數值 Unicode 字碼指標。

另請參閱：  
[[` SELECT `]](/language-spec/select) [[` CHAR `]](/language-spec/functions/string/char)

* * * 

## 語法 {#syntax}

```sql
SELECT UNICODE(string) FROM <multipartIdentifier>;
```

## 引數 {#arguments}

__*string*__  
字串。

## 傳回值 {#return-values}
傳回整數。對於 `NULL` 或空字串，結果為 `NULL`。

* * *

## 範例 {#examples}

### 第一個字元的字碼指標 {#code-point-of-the-first-character}

下列查詢傳回 `S` 和 `é` 的字碼指標：

```sql
SELECT UNICODE('StackQL') AS a, UNICODE('é') AS b;
```

```
|----|-----|
| a  |  b  |
|----|-----|
| 83 | 233 |
|----|-----|
```

如需詳細資訊，請參閱 [https://www.sqlite.org/lang_corefunc.html#unicode](https://www.sqlite.org/lang_corefunc.html#unicode)。
