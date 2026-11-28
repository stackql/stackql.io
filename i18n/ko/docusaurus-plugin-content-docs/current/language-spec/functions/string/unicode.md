---
title: UNICODE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 클라우드 인벤토리
description: "StackQL의 UNICODE 함수: 문자열의 첫 번째 문자에 해당하는 유니코드 코드 포인트."
image: "/img/stackql-featured-image.png"
---
문자열의 첫 번째 문자에 해당하는 숫자 유니코드 코드 포인트를 반환합니다.

참고 항목:  
[[` SELECT `]](/language-spec/select) [[` CHAR `]](/language-spec/functions/string/char)

* * * 

## 구문 {#syntax}

```sql
SELECT UNICODE(string) FROM <multipartIdentifier>;
```

## 인수 {#arguments}

__*string*__  
문자열입니다.

## 반환 값 {#return-values}
정수를 반환합니다. `NULL`이거나 빈 문자열이면 결과는 `NULL`입니다.

* * *

## 예제 {#examples}

### 첫 번째 문자의 코드 포인트 {#code-point-of-the-first-character}

다음 쿼리는 `S`와 `é`의 코드 포인트를 반환합니다:

```sql
SELECT UNICODE('StackQL') AS a, UNICODE('é') AS b;
```

```
|----|-----|
| a  |  b  |
|----|-----|
| 83 | 233 |
|----|-----|
```

자세한 내용은 [https://www.sqlite.org/lang_corefunc.html#unicode](https://www.sqlite.org/lang_corefunc.html#unicode) 문서를 참조하세요.
