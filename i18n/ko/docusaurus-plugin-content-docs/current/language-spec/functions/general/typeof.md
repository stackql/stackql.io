---
title: TYPEOF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 클라우드 인벤토리
description: "StackQL의 TYPEOF 함수: 값의 저장 형식으로, null, integer, real, text 또는 blob 중 하나입니다."
image: "/img/stackql-featured-image.png"
---
값의 저장 형식(`null`, `integer`, `real`, `text` 또는 `blob`)을 반환합니다. 프로바이더 응답의 객체 및 배열 필드는 JSON 텍스트로 저장되므로 `text`를 반환합니다.

참고 항목:  
[[` SELECT `]](/language-spec/select) [[ 데이터 형식 ]](/language-spec/data-types) [[` JSON_TYPE `]](/language-spec/functions/json/json_type)

* * * 

## 구문 {#syntax}

```sql
SELECT TYPEOF(expression) FROM <multipartIdentifier>;
```

## 인수 {#arguments}

__*expression*__  
임의의 식입니다.

## 반환 값 {#return-values}
문자열을 반환합니다.

* * *

## 예제 {#examples}

### 리터럴 값의 형식 {#types-of-literal-values}

각 리터럴은 자체 형식을 반환합니다:

```sql
SELECT TYPEOF(42) AS i, TYPEOF(4.2) AS r, TYPEOF('42') AS t, TYPEOF(NULL) AS n, TYPEOF(x'00') AS b;
```

```
|------|---------|------|------|------|
|  b   |    i    |  n   |  r   |  t   |
|------|---------|------|------|------|
| blob | integer | null | real | text |
|------|---------|------|------|------|
```

### 프로바이더 필드의 형식 {#types-of-provider-fields}

다음 쿼리는 GitHub 리포지토리 행에서 정수 필드, 배열 필드, 그리고 경우에 따라 누락되는 객체 필드의 형식을 보여 줍니다:

```sql
SELECT name,
TYPEOF(stargazers_count) AS stars_type,
TYPEOF(topics) AS topics_type,
TYPEOF(license) AS license_type
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

자세한 내용은 [https://www.sqlite.org/lang_corefunc.html#typeof](https://www.sqlite.org/lang_corefunc.html#typeof) 문서를 참조하세요.
