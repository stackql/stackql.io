---
title: EXP
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - инвентаризация облачных ресурсов
description: "Функция EXP в StackQL: число e (число Эйлера), возведенное в степень числового аргумента."
image: "/img/stackql-featured-image.png"
---
Возвращает число *e* (число Эйлера, приблизительно 2.71828), возведенное в степень числового аргумента.

См. также:  
[[` SELECT `]](/language-spec/select) [[` LN `]](/language-spec/functions/math/logarithmic/ln) [[` POW `]](/language-spec/functions/math/pow)

* * * 

## Синтаксис {#syntax}

```sql
SELECT EXP(numeric_expression) FROM <multipartIdentifier>;
```

## Аргументы {#arguments}

__*numeric_expression*__  
Выражение, относящееся к категории точных или приближенных числовых типов данных.

## Возвращаемое значение {#return-values}
Возвращает число с плавающей запятой.  Если *numeric_expression* имеет значение `NULL`, результат - `NULL`.

* * *

## Примеры {#examples}

### Значения экспоненты {#exponential-values}

Следующий запрос возвращает *e*, *e* в степени 0 и *e* в степени -1:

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

Подробнее см. [https://www.sqlite.org/lang_mathfunc.html#exp](https://www.sqlite.org/lang_mathfunc.html#exp)
