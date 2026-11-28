---
title: SOUNDEX
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 클라우드 인벤토리
description: "StackQL의 SOUNDEX 함수: 발음이 비슷한 이름을 일치시키기 위한 문자열의 4자 Soundex 코드."
image: "/img/stackql-featured-image.png"
---
문자열의 4자 Soundex 코드를 반환하므로 `Robert`와 `Rupert`처럼 영어에서 발음이 비슷한 이름을 일치시킬 수 있습니다.

참고 항목:  
[[` SELECT `]](/language-spec/select) [[` LOWER `]](/language-spec/functions/string/lower)

* * * 

## 구문 {#syntax}

```sql
SELECT SOUNDEX(string) FROM <multipartIdentifier>;
```

## 인수 {#arguments}

__*string*__  
문자열입니다.

## 반환 값 {#return-values}
문자 1개와 숫자 3개로 이루어진 4자 문자열을 반환합니다. `NULL`이거나 ASCII 영문자가 없는 문자열이면 결과는 `?000`입니다.

* * *

## 예제 {#examples}

### 발음으로 이름 비교 {#compare-names-by-sound}

`Robert`와 `Rupert`는 같은 코드를 가집니다:

```sql
SELECT SOUNDEX('Robert') AS a, SOUNDEX('Rupert') AS b, SOUNDEX('Tymczak') AS c;
```

```
|------|------|------|
|  a   |  b   |  c   |
|------|------|------|
| R163 | R163 | T522 |
|------|------|------|
```

자세한 내용은 [https://www.sqlite.org/lang_corefunc.html#soundex](https://www.sqlite.org/lang_corefunc.html#soundex) 문서를 참조하세요.
