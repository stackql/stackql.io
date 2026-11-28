---
title: QUOTE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 클라우드 인벤토리
description: "StackQL의 QUOTE 함수: 값의 SQL 리터럴 텍스트로, 문자열은 작은따옴표로 묶고 포함된 따옴표는 두 번 씁니다."
image: "/img/stackql-featured-image.png"
---
값의 텍스트를 SQL 리터럴로 반환합니다. 문자열은 작은따옴표로 묶고 포함된 작은따옴표는 두 번 쓰며, 숫자는 그대로 반환하고, `NULL`은 단어 `NULL`로 반환합니다.

참고 항목:  
[[` SELECT `]](/language-spec/select) [[` JSON_QUOTE `]](/language-spec/functions/json/json_quote)

* * * 

## 구문 {#syntax}

```sql
SELECT QUOTE(value) FROM <multipartIdentifier>;
```

## 인수 {#arguments}

__*value*__  
임의의 값입니다.

## 반환 값 {#return-values}
문자열을 반환합니다.

* * *

## 예제 {#examples}

### 값을 SQL 리터럴로 따옴표 처리 {#quote-values-as-sql-literals}

다음 쿼리는 아포스트로피가 포함된 문자열, 숫자, `NULL`을 따옴표로 처리합니다:

```sql
SELECT QUOTE('it''s') AS s, QUOTE(42) AS n, QUOTE(NULL) AS z;
```

```
|---------|----|------|
|    s    | n  |  z   |
|---------|----|------|
| 'it''s' | 42 | NULL |
|---------|----|------|
```

자세한 내용은 [https://www.sqlite.org/lang_corefunc.html#quote](https://www.sqlite.org/lang_corefunc.html#quote) 문서를 참조하세요.
