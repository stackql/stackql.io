---
title: HEX
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 雲端資源清單
description: "StackQL 中的 HEX 函式：以大寫十六進位表示值的位元組。"
image: "/img/stackql-featured-image.png"
---
以大寫十六進位字串傳回值的位元組。數字會先轉換為其文字形式，因此 `HEX(255)` 編碼的是字元 `255`，而不是整數。

另請參閱：  
[[` SELECT `]](/language-spec/select) [[` PRINTF `]](/language-spec/functions/string/printf) [[ MD5 ]](/language-spec/functions/hash/md5)

* * * 

## 語法 {#syntax}

```sql
SELECT HEX(value) FROM <multipartIdentifier>;
```

## 引數 {#arguments}

__*value*__  
字串、數字或 BLOB。

## 傳回值 {#return-values}
傳回字串。`HEX(NULL)` 傳回空字串。

* * *

## 範例 {#examples}

### 將值編碼為十六進位 {#encode-values-as-hexadecimal}

下列查詢將一個字串和一個數字編碼：

```sql
SELECT HEX('stackql') AS h, HEX(255) AS n;
```

```
|----------------|--------|
|       h        |   n    |
|----------------|--------|
| 737461636B716C | 323535 |
|----------------|--------|
```

如需詳細資訊，請參閱 [https://www.sqlite.org/lang_corefunc.html#hex](https://www.sqlite.org/lang_corefunc.html#hex)。
