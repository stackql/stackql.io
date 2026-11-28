---
title: JSON_QUOTE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - クラウドインベントリ
description: "StackQL の JSON_QUOTE 関数：SQL 値を JSON 表現に変換し、文字列は引用符で囲んでエスケープします。"
image: "/img/stackql-featured-image.png"
---
SQL 値を JSON 表現に変換します。文字列は特殊文字をエスケープしたうえで二重引用符で囲まれ、数値は JSON 数値として、`NULL` は JSON の `null` として返されます。

関連項目：  
[[` SELECT `]](/language-spec/select) [[` QUOTE `]](/language-spec/functions/string/quote) [[` JSON_OBJECT `]](/language-spec/functions/json/json_object)

* * * 

## 構文 {#syntax}

```sql
SELECT JSON_QUOTE(value) FROM <multipartIdentifier>;
```

## 引数 {#arguments}

__*value*__  
文字列、数値、または `NULL`。

## 戻り値 {#return-values}
JSON 値を文字列として返します。

* * *

## 例 {#examples}

### 値を JSON として引用符で囲む {#quote-values-as-json}

文字列内の二重引用符はエスケープされます：

```sql
SELECT JSON_QUOTE('say "hi"') AS a, JSON_QUOTE(3.5) AS b, JSON_QUOTE(NULL) AS c;
```

```
|--------------|-----|------|
|      a       |  b  |  c   |
|--------------|-----|------|
| "say \"hi\"" | 3.5 | null |
|--------------|-----|------|
```

詳細については、[https://www.sqlite.org/json1.html#jquote](https://www.sqlite.org/json1.html#jquote) を参照してください。
