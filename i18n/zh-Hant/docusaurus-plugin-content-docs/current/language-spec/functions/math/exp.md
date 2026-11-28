---
title: EXP
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 雲端資源清單
description: "StackQL 中的 EXP 函式：e（歐拉數）的數值引數次方。"
image: "/img/stackql-featured-image.png"
---
傳回 *e*（歐拉數，約為 2.71828）的數值引數次方。

另請參閱：  
[[` SELECT `]](/language-spec/select) [[` LN `]](/language-spec/functions/math/logarithmic/ln) [[` POW `]](/language-spec/functions/math/pow)

* * * 

## 語法 {#syntax}

```sql
SELECT EXP(numeric_expression) FROM <multipartIdentifier>;
```

## 引數 {#arguments}

__*numeric_expression*__  
屬於精確數值或近似數值資料型別類別的運算式。

## 傳回值 {#return-values}
傳回浮點數。如果 *numeric_expression* 為 `NULL`，結果為 `NULL`。

* * *

## 範例 {#examples}

### 指數值 {#exponential-values}

下列查詢傳回 *e*、*e* 的 0 次方，以及 *e* 的 -1 次方：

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

如需詳細資訊，請參閱 [https://www.sqlite.org/lang_mathfunc.html#exp](https://www.sqlite.org/lang_mathfunc.html#exp)。
