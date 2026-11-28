---
title: SOUNDEX
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 雲端資源清單
description: "StackQL 中的 SOUNDEX 函式：字串的四字元 Soundex 代碼，用於比對發音相似的名稱。"
image: "/img/stackql-featured-image.png"
---
傳回字串的四字元 Soundex 代碼，讓英文中發音相似的名稱（例如 `Robert` 和 `Rupert`）可以相互比對。

另請參閱：  
[[` SELECT `]](/language-spec/select) [[` LOWER `]](/language-spec/functions/string/lower)

* * * 

## 語法 {#syntax}

```sql
SELECT SOUNDEX(string) FROM <multipartIdentifier>;
```

## 引數 {#arguments}

__*string*__  
字串。

## 傳回值 {#return-values}
傳回四字元字串，由一個字母加上三個數字組成。對於 `NULL` 或不含 ASCII 字母的字串，結果為 `?000`。

* * *

## 範例 {#examples}

### 依發音比較名稱 {#compare-names-by-sound}

`Robert` 和 `Rupert` 的代碼相同：

```sql
SELECT SOUNDEX('Robert') AS a, SOUNDEX('Rupert') AS b, SOUNDEX('Tymczak') AS c;
```

```
|------|------|------|
|  a   |  b   |  c   |
|------|------|------|
| R163 | R163 | T522 |
|------|------|------|
```

如需詳細資訊，請參閱 [https://www.sqlite.org/lang_corefunc.html#soundex](https://www.sqlite.org/lang_corefunc.html#soundex)。
