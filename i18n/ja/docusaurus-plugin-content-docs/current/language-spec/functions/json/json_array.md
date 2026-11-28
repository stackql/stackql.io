---
title: JSON_ARRAY
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - クラウドインベントリ
description: "StackQL の JSON_ARRAY 関数：値のリストから JSON 配列を作成します。"
image: "/img/stackql-featured-image.png"
---
引数を要素とする JSON 配列を返します。文字列は JSON 文字列に、数値は JSON 数値に、`NULL` は JSON の `null` になります。別の JSON 関数が生成した JSON 値は、文字列としてではなく JSON として含まれます。

関連項目：  
[[` SELECT `]](/language-spec/select) [[` JSON_OBJECT `]](/language-spec/functions/json/json_object) [[` JSON_GROUP_ARRAY `]](/language-spec/functions/json/json_group_array)

* * * 

## 構文 {#syntax}

```sql
SELECT JSON_ARRAY([value, ...]) FROM <multipartIdentifier>;
```

## 引数 {#arguments}

__*value*__  
0 個以上の値。

## 戻り値 {#return-values}
JSON 配列の文字列を返します。

* * *

## 例 {#examples}

### リテラルから配列を作成する {#build-an-array-from-literals}

最後の要素は `JSON` 関数から得られた値のため、配列として含まれます：

```sql
SELECT JSON_ARRAY(1, 2.5, 'three', NULL, JSON('[4]')) AS v;
```

```
|----------------------------|
|             v              |
|----------------------------|
| [1,2.5,"three",null,[4]]   |
|----------------------------|
```

### 列から配列を作成する {#build-an-array-from-columns}

次のクエリは、GitHub 組織内の各リポジトリの名前、スター数、フォーク数を 1 つの配列として返します：

```sql
SELECT name, JSON_ARRAY(name, stargazers_count, forks_count) AS stats
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

詳細については、[https://www.sqlite.org/json1.html#jarray](https://www.sqlite.org/json1.html#jarray) を参照してください。
