---
title: CONCAT_WS
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - クラウドインベントリ
description: "StackQL の CONCAT_WS 関数：値の間に区切り文字を挟んで 1 つの文字列に結合し、NULL 値はスキップします。"
image: "/img/stackql-featured-image.png"
---
2 番目以降の引数を 1 つの文字列に連結し、その間に最初の引数を区切り文字として挿入します。`NULL` 値は、その区切り文字とともにスキップされます。

関連項目：  
[[` SELECT `]](/language-spec/select) [[` CONCAT `]](/language-spec/functions/string/concat) [[ 連結演算子 ]](/language-spec/functions/string/concatenation)

* * * 

## 構文 {#syntax}

```sql
SELECT CONCAT_WS(separator, value [, value ...]) FROM <multipartIdentifier>;
```

## 引数 {#arguments}

__*separator*__  
連続する値の間に挿入する文字列。

__*value*__  
1 つ以上の式。数値はテキストに変換されます。

## 戻り値 {#return-values}
文字列を返します。*separator* が `NULL` の場合、結果は `NULL` です。

* * *

## 例 {#examples}

### 区切り文字で値を結合する {#join-values-with-a-separator}

`NULL` 値とその区切り文字は省かれます：

```sql
SELECT CONCAT_WS('-', 'a', 'b', NULL, 'c') AS v;
```

```
|-------|
|   v   |
|-------|
| a-b-c |
|-------|
```

### 列からパスを作成する {#build-a-path-from-columns}

次のクエリは、GitHub 組織内の各リポジトリについて `owner/repository/branch` 形式のパスを作成します：

```sql
SELECT CONCAT_WS('/', 'stackql-labs', name, default_branch) AS repo_path
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

詳細については、[https://www.sqlite.org/lang_corefunc.html#concat_ws](https://www.sqlite.org/lang_corefunc.html#concat_ws) を参照してください。
