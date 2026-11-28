---
title: EXP
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 클라우드 인벤토리
description: "StackQL의 EXP 함수: e(오일러 수)를 숫자 인수만큼 거듭제곱한 값."
image: "/img/stackql-featured-image.png"
---
*e*(오일러 수, 약 2.71828)를 숫자 인수만큼 거듭제곱한 값을 반환합니다.

참고 항목:  
[[` SELECT `]](/language-spec/select) [[` LN `]](/language-spec/functions/math/logarithmic/ln) [[` POW `]](/language-spec/functions/math/pow)

* * * 

## 구문 {#syntax}

```sql
SELECT EXP(numeric_expression) FROM <multipartIdentifier>;
```

## 인수 {#arguments}

__*numeric_expression*__  
정확한 수치 또는 근사 수치 데이터 형식 범주의 식입니다.

## 반환 값 {#return-values}
부동 소수점 숫자를 반환합니다. *numeric_expression*이 `NULL`이면 결과는 `NULL`입니다.

* * *

## 예제 {#examples}

### 지수 값 {#exponential-values}

다음 쿼리는 *e*, *e*의 0 거듭제곱, *e*의 -1 거듭제곱을 반환합니다:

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

자세한 내용은 [https://www.sqlite.org/lang_mathfunc.html#exp](https://www.sqlite.org/lang_mathfunc.html#exp) 문서를 참조하세요.
