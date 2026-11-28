---
title: JSON_QUOTE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 클라우드 인벤토리
description: "StackQL의 JSON_QUOTE 함수: SQL 값을 JSON 표현으로 변환하며, 문자열은 따옴표로 묶고 이스케이프합니다."
image: "/img/stackql-featured-image.png"
---
SQL 값을 JSON 표현으로 변환합니다. 문자열은 특수 문자를 이스케이프하여 큰따옴표로 묶고, 숫자는 JSON 숫자로, `NULL`은 JSON `null`로 반환합니다.

참고 항목:  
[[` SELECT `]](/language-spec/select) [[` QUOTE `]](/language-spec/functions/string/quote) [[` JSON_OBJECT `]](/language-spec/functions/json/json_object)

* * * 

## 구문 {#syntax}

```sql
SELECT JSON_QUOTE(value) FROM <multipartIdentifier>;
```

## 인수 {#arguments}

__*value*__  
문자열, 숫자 또는 `NULL`입니다.

## 반환 값 {#return-values}
JSON 값을 문자열로 반환합니다.

* * *

## 예제 {#examples}

### 값을 JSON으로 따옴표 처리 {#quote-values-as-json}

포함된 큰따옴표가 이스케이프됩니다:

```sql
SELECT JSON_QUOTE('say "hi"') AS a, JSON_QUOTE(3.5) AS b, JSON_QUOTE(NULL) AS c;
```

```
|--------------|-----|------|
|      a       |  b  |  c   |
|--------------|-----|------|
| "say \"hi\"" | 3.5 | null |
|--------------|-----|------|
```

자세한 내용은 [https://www.sqlite.org/json1.html#jquote](https://www.sqlite.org/json1.html#jquote) 문서를 참조하세요.
