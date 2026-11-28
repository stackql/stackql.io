---
title: HEX
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 클라우드 인벤토리
description: "StackQL의 HEX 함수: 값의 바이트를 대문자 16진수로 나타낸 문자열."
image: "/img/stackql-featured-image.png"
---
값의 바이트를 대문자 16진수 문자열로 반환합니다. 숫자는 먼저 텍스트 형식으로 변환되므로 `HEX(255)`는 정수가 아니라 문자 `255`를 인코딩합니다.

참고 항목:  
[[` SELECT `]](/language-spec/select) [[` PRINTF `]](/language-spec/functions/string/printf) [[ MD5 ]](/language-spec/functions/hash/md5)

* * * 

## 구문 {#syntax}

```sql
SELECT HEX(value) FROM <multipartIdentifier>;
```

## 인수 {#arguments}

__*value*__  
문자열, 숫자 또는 BLOB입니다.

## 반환 값 {#return-values}
문자열을 반환합니다. `HEX(NULL)`은 빈 문자열을 반환합니다.

* * *

## 예제 {#examples}

### 값을 16진수로 인코딩 {#encode-values-as-hexadecimal}

다음 쿼리는 문자열과 숫자를 인코딩합니다:

```sql
SELECT HEX('stackql') AS h, HEX(255) AS n;
```

```
|----------------|--------|
|       h        |   n    |
|----------------|--------|
| 737461636B716C | 323535 |
|----------------|--------|
```

자세한 내용은 [https://www.sqlite.org/lang_corefunc.html#hex](https://www.sqlite.org/lang_corefunc.html#hex) 문서를 참조하세요.
