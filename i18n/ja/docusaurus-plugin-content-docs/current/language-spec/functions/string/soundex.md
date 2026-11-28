---
title: SOUNDEX
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - クラウドインベントリ
description: "StackQL の SOUNDEX 関数：発音が似た名前を照合するための、文字列の 4 文字の Soundex コード。"
image: "/img/stackql-featured-image.png"
---
文字列の 4 文字の Soundex コードを返します。これにより、`Robert` と `Rupert` のように英語で発音が似た名前を照合できます。

関連項目：  
[[` SELECT `]](/language-spec/select) [[` LOWER `]](/language-spec/functions/string/lower)

* * * 

## 構文 {#syntax}

```sql
SELECT SOUNDEX(string) FROM <multipartIdentifier>;
```

## 引数 {#arguments}

__*string*__  
文字列。

## 戻り値 {#return-values}
4 文字の文字列（英字 1 文字とそれに続く 3 桁の数字）を返します。`NULL`、または ASCII 英字を含まない文字列の場合、結果は `?000` です。

* * *

## 例 {#examples}

### 名前を発音で比較する {#compare-names-by-sound}

`Robert` と `Rupert` は同じコードになります：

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

詳細については、[https://www.sqlite.org/lang_corefunc.html#soundex](https://www.sqlite.org/lang_corefunc.html#soundex) を参照してください。
