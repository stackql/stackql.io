---
title: JSON
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - クラウドインベントリ
description: "StackQL の JSON 関数：JSON5 の入力も受け付け、JSON 値を検証して正規化された最小化形式で返します。"
image: "/img/stackql-featured-image.png"
---
引数が有効な JSON であることを確認し、正規化された最小化形式で返します。引用符で囲まれていないキーなどの JSON5 の入力も受け付け、標準の JSON に変換します。

関連項目：  
[[` SELECT `]](/language-spec/select) [[` JSON_VALID `]](/language-spec/functions/json/json_valid) [[` JSON_PRETTY `]](/language-spec/functions/json/json_pretty)

* * * 

## 構文 {#syntax}

```sql
SELECT JSON(json_value) FROM <multipartIdentifier>;
```

## 引数 {#arguments}

__*json_value*__  
JSON または JSON5 の文字列。

## 戻り値 {#return-values}
JSON 文字列を返します。引数が有効な JSON でも JSON5 でもない場合はエラーが発生します。事前に値をテストするには [`JSON_VALID`](/language-spec/functions/json/json_valid) を使用してください。

* * *

## 例 {#examples}

### JSON 値を最小化する {#minify-a-json-value}

空白文字が削除されます：

```sql
SELECT JSON(' { "a" : [1, 2] } ') AS v;
```

```
|-------------|
|      v      |
|-------------|
| {"a":[1,2]} |
|-------------|
```

### JSON5 を JSON に変換する {#convert-json5-to-json}

引用符で囲まれていないキーは、結果では引用符で囲まれます：

```sql
SELECT JSON('{a:1}') AS v;
```

```
|---------|
|    v    |
|---------|
| {"a":1} |
|---------|
```

詳細については、[https://www.sqlite.org/json1.html#jmini](https://www.sqlite.org/json1.html#jmini) を参照してください。
