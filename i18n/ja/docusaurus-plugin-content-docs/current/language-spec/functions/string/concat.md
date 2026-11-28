---
title: CONCAT
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - クラウドインベントリ
description: "StackQL の CONCAT 関数：任意の数の値を 1 つの文字列に結合し、NULL の引数はスキップします。"
image: "/img/stackql-featured-image.png"
---
引数を連結して 1 つの文字列にします。`NULL` の引数はスキップされます。この点は、いずれかのオペランドが `NULL` の場合に `NULL` を返す [`||` 演算子](/language-spec/functions/string/concatenation)とは異なります。

関連項目：  
[[` SELECT `]](/language-spec/select) [[` CONCAT_WS `]](/language-spec/functions/string/concat_ws) [[ 連結演算子 ]](/language-spec/functions/string/concatenation)

* * * 

## 構文 {#syntax}

```sql
SELECT CONCAT(value [, value ...]) FROM <multipartIdentifier>;
```

## 引数 {#arguments}

__*value*__  
1 つ以上の式。数値はテキストに変換されます。

## 戻り値 {#return-values}
文字列を返します。すべての引数が `NULL` の場合、結果は空の文字列です。

* * *

## 例 {#examples}

### NULL 値をスキップする {#skip-null-values}

`NULL` の引数は、結果に何も追加しません：

```sql
SELECT CONCAT('stackql', '-', NULL, 'labs') AS v;
```

```
|--------------|
|      v       |
|--------------|
| stackql-labs |
|--------------|
```

### 列からラベルを作成する {#build-a-label-from-columns}

次のクエリは、GitHub 組織内の各リポジトリに、その主要言語を付けたラベルを作成します：

```sql
SELECT name, CONCAT(name, ' (', language, ')') AS label
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

詳細については、[https://www.sqlite.org/lang_corefunc.html#concat](https://www.sqlite.org/lang_corefunc.html#concat) を参照してください。
