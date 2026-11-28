---
title: EXP
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 云资源清单
description: "StackQL 中的 EXP 函数：e（欧拉数）的数值参数次幂。"
image: "/img/stackql-featured-image.png"
---
返回 *e*（欧拉数，约为 2.71828）的数值参数次幂。

另请参阅：  
[[` SELECT `]](/language-spec/select) [[` LN `]](/language-spec/functions/math/logarithmic/ln) [[` POW `]](/language-spec/functions/math/pow)

* * * 

## 语法 {#syntax}

```sql
SELECT EXP(numeric_expression) FROM <multipartIdentifier>;
```

## 参数 {#arguments}

__*numeric_expression*__  
属于精确数值或近似数值数据类型类别的表达式。

## 返回值 {#return-values}
返回一个浮点数。如果 *numeric_expression* 为 `NULL`，则结果为 `NULL`。

* * *

## 示例 {#examples}

### 指数值 {#exponential-values}

以下查询返回 *e*、*e* 的 0 次幂和 *e* 的 -1 次幂：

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

有关更多信息，请参阅 [https://www.sqlite.org/lang_mathfunc.html#exp](https://www.sqlite.org/lang_mathfunc.html#exp)。
