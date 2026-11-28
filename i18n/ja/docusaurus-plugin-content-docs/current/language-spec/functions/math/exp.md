---
title: EXP
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - クラウドインベントリ
description: "StackQL の EXP 関数：数値引数を指数とする e（ネイピア数）のべき乗。"
image: "/img/stackql-featured-image.png"
---
*e*（ネイピア数、約 2.71828）を数値引数で累乗した値を返します。

関連項目：  
[[` SELECT `]](/language-spec/select) [[` LN `]](/language-spec/functions/math/logarithmic/ln) [[` POW `]](/language-spec/functions/math/pow)

* * * 

## 構文 {#syntax}

```sql
SELECT EXP(numeric_expression) FROM <multipartIdentifier>;
```

## 引数 {#arguments}

__*numeric_expression*__  
真数値または概数値のデータ型カテゴリに属する式。

## 戻り値 {#return-values}
浮動小数点数を返します。*numeric_expression* が `NULL` の場合、結果は `NULL` です。

* * *

## 例 {#examples}

### 指数関数の値 {#exponential-values}

次のクエリは、*e*、*e* の 0 乗、*e* の -1 乗を返します：

```sql
SELECT EXP(1) AS e, EXP(0) AS one, EXP(-1) AS inverse_e;
```

```
|-------------------|---------------------|-----|
|         e         |      inverse_e      | one |
|-------------------|---------------------|-----|
| 2.718281828459045 | 0.36787944117144233 | 1   |
|-------------------|---------------------|-----|
```

詳細については、[https://www.sqlite.org/lang_mathfunc.html#exp](https://www.sqlite.org/lang_mathfunc.html#exp) を参照してください。
