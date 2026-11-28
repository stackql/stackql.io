---
title: HEX
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - クラウドインベントリ
description: "StackQL の HEX 関数：値のバイト列を大文字の 16 進数で表した文字列。"
image: "/img/stackql-featured-image.png"
---
値のバイト列を、大文字の 16 進数の文字列として返します。数値は先にテキスト形式に変換されるため、`HEX(255)` は整数ではなく文字 `255` をエンコードします。

関連項目：  
[[` SELECT `]](/language-spec/select) [[` PRINTF `]](/language-spec/functions/string/printf) [[ MD5 ]](/language-spec/functions/hash/md5)

* * * 

## 構文 {#syntax}

```sql
SELECT HEX(value) FROM <multipartIdentifier>;
```

## 引数 {#arguments}

__*value*__  
文字列、数値、または BLOB。

## 戻り値 {#return-values}
文字列を返します。`HEX(NULL)` は空の文字列を返します。

* * *

## 例 {#examples}

### 値を 16 進数にエンコードする {#encode-values-as-hexadecimal}

次のクエリは、文字列と数値をエンコードします：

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

詳細については、[https://www.sqlite.org/lang_corefunc.html#hex](https://www.sqlite.org/lang_corefunc.html#hex) を参照してください。
