---
title: UNICODE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - クラウドインベントリ
description: "StackQL の UNICODE 関数：文字列の最初の文字の Unicode コードポイント。"
image: "/img/stackql-featured-image.png"
---
文字列の最初の文字の Unicode コードポイントを数値で返します。

関連項目：  
[[` SELECT `]](/language-spec/select) [[` CHAR `]](/language-spec/functions/string/char)

* * * 

## 構文 {#syntax}

```sql
SELECT UNICODE(string) FROM <multipartIdentifier>;
```

## 引数 {#arguments}

__*string*__  
文字列。

## 戻り値 {#return-values}
整数を返します。`NULL` または空の文字列の場合、結果は `NULL` です。

* * *

## 例 {#examples}

### 最初の文字のコードポイント {#code-point-of-the-first-character}

次のクエリは、`S` と `é` のコードポイントを返します：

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

詳細については、[https://www.sqlite.org/lang_corefunc.html#unicode](https://www.sqlite.org/lang_corefunc.html#unicode) を参照してください。
