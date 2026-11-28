---
title: JSON_ARRAY_INSERT
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - クラウドインベントリ
description: "StackQL の JSON_ARRAY_INSERT 関数：JSON 配列の指定した位置に値を挿入し、後続の要素をずらします。"
image: "/img/stackql-featured-image.png"
---
JSON 配列の指定した位置に 1 つ以上の値を挿入します。その位置とそれ以降にある既存の要素は、1 つ右に移動します。`$[#]` は末尾に追加します。

関連項目：  
[[` SELECT `]](/language-spec/select) [[` JSON_INSERT `]](/language-spec/functions/json/json_insert) [[` JSON_ARRAY_LENGTH `]](/language-spec/functions/json/json_array_length)

* * * 

## 構文 {#syntax}

```sql
SELECT JSON_ARRAY_INSERT(json_array, path, value [, path, value ...]) FROM <multipartIdentifier>;
```

## 引数 {#arguments}

__*json_array*__  
配列を含む JSON 値。

__*path*__  
挿入位置の JSON パス。たとえば `$[0]`、`$[1]`、または最後の要素の後を表す `$[#]` です。

__*value*__  
その位置に挿入する値。

## 戻り値 {#return-values}
変更後の JSON 文字列を返します。

* * *

## 例 {#examples}

### 挿入と追加 {#insert-and-append}

1 つ目の呼び出しは 2 番目の位置に挿入し、2 つ目の呼び出しは末尾に追加します：

```sql
SELECT JSON_ARRAY_INSERT('[1, 2, 3]', '$[1]', 'x') AS a,
JSON_ARRAY_INSERT('[1, 2, 3]', '$[#]', 'end') AS b;
```

```
|---------------|-----------------|
|       a       |        b        |
|---------------|-----------------|
| [1,"x",2,3]   | [1,2,3,"end"]   |
|---------------|-----------------|
```

### 配列フィールドの先頭に追加する {#prepend-to-an-array-field}

次のクエリは、GitHub 組織内の各リポジトリの `topics` 配列の先頭に値を追加します：

```sql
SELECT name, JSON_ARRAY_INSERT(topics, '$[0]', 'stackql') AS topics
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

詳細については、[https://www.sqlite.org/json1.html#jarrayins](https://www.sqlite.org/json1.html#jarrayins) を参照してください。
