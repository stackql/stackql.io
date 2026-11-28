---
title: OCTET_LENGTH
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - クラウドインベントリ
description: "StackQL の OCTET_LENGTH 関数：文字列を UTF-8 でエンコードしたときのバイト数。"
image: "/img/stackql-featured-image.png"
---
文字列をエンコードしたときのバイト数を返します。これに対し、[`LENGTH`](/language-spec/functions/string/length) は文字数を数えます。

関連項目：  
[[` SELECT `]](/language-spec/select) [[` LENGTH `]](/language-spec/functions/string/length)

* * * 

## 構文 {#syntax}

```sql
SELECT OCTET_LENGTH(string) FROM <multipartIdentifier>;
```

## 引数 {#arguments}

__*string*__  
文字列または BLOB。数値はテキスト形式で測定されます。

## 戻り値 {#return-values}
整数を返します。*string* が `NULL` の場合、結果は `NULL` です。

* * *

## 例 {#examples}

### 文字数とバイト数 {#characters-and-bytes}

アクセント付きの文字は、UTF-8 で 2 バイトを使用します：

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

詳細については、[https://www.sqlite.org/lang_corefunc.html#octet_length](https://www.sqlite.org/lang_corefunc.html#octet_length) を参照してください。
