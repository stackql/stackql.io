---
title: GLOB
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - クラウドインベントリ
description: "StackQL の GLOB 関数：Unix スタイルのワイルドカードを使い、大文字と小文字を区別して文字列をパターンと照合します。"
image: "/img/stackql-featured-image.png"
---
文字列が、Unix のファイル名ワイルドカードを使ったパターンに一致するかどうかをテストします。照合では大文字と小文字が区別されます：`*` は任意の文字の並びに、`?` は 1 文字に、`[...]` はセット内の 1 文字に一致します。

関連項目：  
[[` SELECT `]](/language-spec/select) [[` REGEXP_LIKE `]](/language-spec/functions/re/regexp_like) [[` INSTR `]](/language-spec/functions/string/instr)

* * * 

## 構文 {#syntax}

```sql
SELECT GLOB(pattern, string) FROM <multipartIdentifier>;
```

## 引数 {#arguments}

__*pattern*__  
ワイルドカードパターン。

__*string*__  
パターンと照合する文字列。

> 演算子形式の `string GLOB pattern` は StackQL パーサーでは受け付けられません。関数形式を使用してください。

## 戻り値 {#return-values}
*string* が *pattern* に一致する場合は真の値を、それ以外の場合は偽の値を返します。プロバイダーのリレーションを含まないクエリでは `1` または `0`、プロバイダーの行に対して評価される場合は `true` または `false` です。結果を数値と比較するのではなく、条件として使用してください。

* * *

## 例 {#examples}

### 大文字と小文字を区別した照合 {#case-sensitive-matching}

`GLOB` は大文字と小文字を区別して比較するため、2 番目のパターンは一致しません：

```sql
SELECT GLOB('*.io', 'stackql.io') AS a, GLOB('*.IO', 'stackql.io') AS b;
```

```
|---|---|
| a | b |
|---|---|
| 1 | 0 |
|---|---|
```

### 名前のパターンで行をフィルタリングする {#filter-rows-by-a-name-pattern}

次のクエリは、GitHub 組織内のリポジトリのうち、名前が `docusaurus-plugin-` で始まるものを返します：

```sql
SELECT name
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND GLOB('docusaurus-plugin-*', name);
```

詳細については、[https://www.sqlite.org/lang_corefunc.html#glob](https://www.sqlite.org/lang_corefunc.html#glob) を参照してください。
