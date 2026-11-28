---
title: TYPEOF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - クラウドインベントリ
description: "StackQL の TYPEOF 関数：値のストレージ型（null、integer、real、text、blob のいずれか）。"
image: "/img/stackql-featured-image.png"
---
値のストレージ型（`null`、`integer`、`real`、`text`、`blob`）を返します。プロバイダーのレスポンスに含まれるオブジェクトと配列のフィールドは JSON テキストとして格納されるため、`text` を返します。

関連項目：  
[[` SELECT `]](/language-spec/select) [[ データ型 ]](/language-spec/data-types) [[` JSON_TYPE `]](/language-spec/functions/json/json_type)

* * * 

## 構文 {#syntax}

```sql
SELECT TYPEOF(expression) FROM <multipartIdentifier>;
```

## 引数 {#arguments}

__*expression*__  
任意の式。

## 戻り値 {#return-values}
文字列を返します。

* * *

## 例 {#examples}

### リテラル値の型 {#types-of-literal-values}

各リテラルは、それぞれの型を返します：

```sql
SELECT TYPEOF(42) AS i, TYPEOF(4.2) AS r, TYPEOF('42') AS t, TYPEOF(NULL) AS n, TYPEOF(x'00') AS b;
```

```
|------|---------|------|------|------|
|  b   |    i    |  n   |  r   |  t   |
|------|---------|------|------|------|
| blob | integer | null | real | text |
|------|---------|------|------|------|
```

### プロバイダーのフィールドの型 {#types-of-provider-fields}

次のクエリは、GitHub リポジトリの行に含まれる整数フィールド、配列フィールド、および欠落する場合があるオブジェクトフィールドの型を表示します：

```sql
SELECT name,
TYPEOF(stargazers_count) AS stars_type,
TYPEOF(topics) AS topics_type,
TYPEOF(license) AS license_type
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

詳細については、[https://www.sqlite.org/lang_corefunc.html#typeof](https://www.sqlite.org/lang_corefunc.html#typeof) を参照してください。
