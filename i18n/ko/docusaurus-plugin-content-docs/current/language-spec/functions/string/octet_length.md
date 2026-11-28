---
title: OCTET_LENGTH
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 클라우드 인벤토리
description: "StackQL의 OCTET_LENGTH 함수: 문자열을 UTF-8로 인코딩했을 때의 바이트 수."
image: "/img/stackql-featured-image.png"
---
문자열을 인코딩한 바이트 수를 반환합니다. 반면 [`LENGTH`](/language-spec/functions/string/length) 함수는 문자 수를 셉니다.

참고 항목:  
[[` SELECT `]](/language-spec/select) [[` LENGTH `]](/language-spec/functions/string/length)

* * * 

## 구문 {#syntax}

```sql
SELECT OCTET_LENGTH(string) FROM <multipartIdentifier>;
```

## 인수 {#arguments}

__*string*__  
문자열 또는 BLOB입니다. 숫자는 텍스트 형식으로 측정됩니다.

## 반환 값 {#return-values}
정수를 반환합니다. *string*이 `NULL`이면 결과는 `NULL`입니다.

* * *

## 예제 {#examples}

### 문자와 바이트 {#characters-and-bytes}

악센트가 있는 문자는 UTF-8에서 2바이트를 차지합니다:

```sql
SELECT LENGTH('héllo') AS chars, OCTET_LENGTH('héllo') AS bytes;
```

```
|-------|-------|
| bytes | chars |
|-------|-------|
| 6     | 5     |
|-------|-------|
```

자세한 내용은 [https://www.sqlite.org/lang_corefunc.html#octet_length](https://www.sqlite.org/lang_corefunc.html#octet_length) 문서를 참조하세요.
