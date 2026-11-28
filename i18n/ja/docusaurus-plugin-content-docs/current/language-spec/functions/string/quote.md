---
title: QUOTE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - クラウドインベントリ
description: "StackQL の QUOTE 関数：値を SQL リテラルのテキストで返し、文字列は単一引用符で囲んで内部の引用符を 2 つ重ねます。"
image: "/img/stackql-featured-image.png"
---
値のテキストを SQL リテラルとして返します。文字列は単一引用符で囲まれ、文字列内の単一引用符は 2 つ重ねられます。数値はそのまま返され、`NULL` は `NULL` という語として返されます。

関連項目：  
[[` SELECT `]](/language-spec/select) [[` JSON_QUOTE `]](/language-spec/functions/json/json_quote)

* * * 

## 構文 {#syntax}

```sql
SELECT QUOTE(value) FROM <multipartIdentifier>;
```

## 引数 {#arguments}

__*value*__  
任意の値。

## 戻り値 {#return-values}
文字列を返します。

* * *

## 例 {#examples}

### 値を SQL リテラルとして引用符で囲む {#quote-values-as-sql-literals}

次のクエリは、アポストロフィを含む文字列、数値、および `NULL` を引用符で囲みます：

```sql
SELECT QUOTE('it''s') AS s, QUOTE(42) AS n, QUOTE(NULL) AS z;
```

```
|---------|----|------|
|    s    | n  |  z   |
|---------|----|------|
| 'it''s' | 42 | NULL |
|---------|----|------|
```

詳細については、[https://www.sqlite.org/lang_corefunc.html#quote](https://www.sqlite.org/lang_corefunc.html#quote) を参照してください。
