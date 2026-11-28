---
title: EXP
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - інвентаризація хмарних ресурсів
description: "Функція EXP у StackQL: число e (число Ейлера), піднесене до степеня числового аргументу."
image: "/img/stackql-featured-image.png"
---
Повертає *e* (число Ейлера, приблизно 2.71828), піднесене до степеня числового аргументу.

Див. також:  
[[` SELECT `]](/language-spec/select) [[` LN `]](/language-spec/functions/math/logarithmic/ln) [[` POW `]](/language-spec/functions/math/pow)

* * * 

## Синтаксис {#syntax}

```sql
SELECT EXP(numeric_expression) FROM <multipartIdentifier>;
```

## Аргументи {#arguments}

__*numeric_expression*__  
Вираз, тип даних якого належить до категорії точних або наближених числових типів.

## Значення, що повертається {#return-values}
Повертає число з рухомою комою.  Якщо *numeric_expression* має значення `NULL`, результатом є `NULL`.

* * *

## Приклади {#examples}

### Значення експоненти {#exponential-values}

Наведений нижче запит повертає *e*, *e* у степені 0 і *e* у степені -1:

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

Докладніше див. [https://www.sqlite.org/lang_mathfunc.html#exp](https://www.sqlite.org/lang_mathfunc.html#exp)
