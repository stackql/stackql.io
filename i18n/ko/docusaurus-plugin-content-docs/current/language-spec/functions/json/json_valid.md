---
title: JSON_VALID
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 클라우드 인벤토리
description: "StackQL의 JSON_VALID 및 JSON_ERROR_POSITION 함수: 값이 유효한 JSON인지 검사하고 첫 번째 구문 오류의 위치를 찾습니다."
image: "/img/stackql-featured-image.png"
---
문자열이 올바른 형식의 JSON인지 검사합니다. `JSON_ERROR_POSITION` 함수는 대신 첫 번째 구문 오류의 위치를 반환합니다.

참고 항목:  
[[` SELECT `]](/language-spec/select) [[` JSON `]](/language-spec/functions/json/json-fn) [[` JSON_TYPE `]](/language-spec/functions/json/json_type)

* * * 

## 구문 {#syntax}

```sql
SELECT JSON_VALID(value) FROM <multipartIdentifier>;
SELECT JSON_ERROR_POSITION(value) FROM <multipartIdentifier>;
```

## 인수 {#arguments}

__*value*__  
검사할 문자열입니다.

## 반환 값 {#return-values}
`JSON_VALID` 함수는 올바른 형식의 JSON(RFC 8259)이면 `1`을 반환하고, 따옴표 없는 키 같은 JSON5를 포함하여 그 밖의 경우에는 `0`을 반환합니다. `NULL`에 대한 결과는 `NULL`입니다. `JSON_ERROR_POSITION` 함수는 유효한 JSON이면 `0`을, 그렇지 않으면 첫 번째 오류의 문자 위치(1부터 시작)를 반환합니다.

* * *

## 예제 {#examples}

### 값 검사 {#test-values}

두 번째 값에는 따옴표 없는 키가 있으므로 유효한 JSON이 아닙니다:

```sql
SELECT JSON_VALID('{"a": 1}') AS a, JSON_VALID('{a: 1}') AS b, JSON_VALID(NULL) AS c;
```

```
|---|---|------|
| a | b |  c   |
|---|---|------|
| 1 | 0 | null |
|---|---|------|
```

### 구문 오류 위치 찾기 {#locate-a-syntax-error}

두 번째 값에는 콜론 뒤에 값이 없습니다:

```sql
SELECT JSON_ERROR_POSITION('{"a": 1}') AS a, JSON_ERROR_POSITION('{"a": }') AS b;
```

```
|---|---|
| a | b |
|---|---|
| 0 | 6 |
|---|---|
```

자세한 내용은 [https://www.sqlite.org/json1.html#jvalid](https://www.sqlite.org/json1.html#jvalid) 문서를 참조하세요.
