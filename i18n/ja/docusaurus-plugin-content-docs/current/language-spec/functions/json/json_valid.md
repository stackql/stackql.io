---
title: JSON_VALID
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - クラウドインベントリ
description: "StackQL の JSON_VALID 関数と JSON_ERROR_POSITION 関数：値が有効な JSON かどうかをテストし、最初の構文エラーの位置を特定します。"
image: "/img/stackql-featured-image.png"
---
文字列が整形式の JSON かどうかをテストします。`JSON_ERROR_POSITION` は、代わりに最初の構文エラーの位置を返します。

関連項目：  
[[` SELECT `]](/language-spec/select) [[` JSON `]](/language-spec/functions/json/json-fn) [[` JSON_TYPE `]](/language-spec/functions/json/json_type)

* * * 

## 構文 {#syntax}

```sql
SELECT JSON_VALID(value) FROM <multipartIdentifier>;
SELECT JSON_ERROR_POSITION(value) FROM <multipartIdentifier>;
```

## 引数 {#arguments}

__*value*__  
テストする文字列。

## 戻り値 {#return-values}
`JSON_VALID` は、整形式の JSON（RFC 8259）の場合は `1` を返し、それ以外の場合は、引用符で囲まれていないキーなどの JSON5 も含めて `0` を返します。`NULL` の場合、結果は `NULL` です。`JSON_ERROR_POSITION` は、有効な JSON の場合は `0` を、それ以外の場合は最初のエラーの文字位置（1 から始まる）を返します。

* * *

## 例 {#examples}

### 値をテストする {#test-values}

2 番目の値には引用符で囲まれていないキーがあるため、有効な JSON ではありません：

```sql
SELECT JSON_VALID('{"a": 1}') AS a, JSON_VALID('{a: 1}') AS b, JSON_VALID(NULL) AS c;
```

```
|---|---|------|
| a | b |  c   |
|---|---|------|
| 1 | 0 | null |
|---|---|------|
```

### 構文エラーの位置を特定する {#locate-a-syntax-error}

2 番目の値には、コロンの後の値がありません：

```sql
SELECT JSON_ERROR_POSITION('{"a": 1}') AS a, JSON_ERROR_POSITION('{"a": }') AS b;
```

```
|---|---|
| a | b |
|---|---|
| 0 | 6 |
|---|---|
```

詳細については、[https://www.sqlite.org/json1.html#jvalid](https://www.sqlite.org/json1.html#jvalid) を参照してください。
