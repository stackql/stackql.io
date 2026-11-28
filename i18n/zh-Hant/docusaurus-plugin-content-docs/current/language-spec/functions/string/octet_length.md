---
title: OCTET_LENGTH
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 雲端資源清單
description: "StackQL 中的 OCTET_LENGTH 函式：字串以 UTF-8 編碼後的位元組數。"
image: "/img/stackql-featured-image.png"
---
傳回字串編碼後的位元組數，而 [`LENGTH`](/language-spec/functions/string/length) 計算的是字元數。

另請參閱：  
[[` SELECT `]](/language-spec/select) [[` LENGTH `]](/language-spec/functions/string/length)

* * * 

## 語法 {#syntax}

```sql
SELECT OCTET_LENGTH(string) FROM <multipartIdentifier>;
```

## 引數 {#arguments}

__*string*__  
字串或 BLOB。數字會以其文字形式計算。

## 傳回值 {#return-values}
傳回整數。如果 *string* 為 `NULL`，結果為 `NULL`。

* * *

## 範例 {#examples}

### 字元與位元組 {#characters-and-bytes}

帶重音符號的字元在 UTF-8 中佔兩個位元組：

```sql
SELECT LENGTH('héllo') AS chars, OCTET_LENGTH('héllo') AS bytes;
```

```
|-------|-------|
| bytes | chars |
|-------|-------|
| 6     | 5     |
|-------|-------|
```

如需詳細資訊，請參閱 [https://www.sqlite.org/lang_corefunc.html#octet_length](https://www.sqlite.org/lang_corefunc.html#octet_length)。
