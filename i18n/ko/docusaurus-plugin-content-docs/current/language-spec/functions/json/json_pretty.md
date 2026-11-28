---
title: JSON_PRETTY
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 클라우드 인벤토리
description: "StackQL의 JSON_PRETTY 함수: 읽기 쉽도록 JSON 값을 여러 줄에 걸쳐 들여쓰기하여 서식을 지정합니다."
image: "/img/stackql-featured-image.png"
---
중첩된 프로바이더 필드를 읽기 쉽도록 여러 줄에 걸쳐 들여쓰기로 서식을 지정한 JSON 값을 반환합니다.

참고 항목:  
[[` SELECT `]](/language-spec/select) [[` JSON `]](/language-spec/functions/json/json-fn) [[` JSON_EXTRACT `]](/language-spec/functions/json/json_extract)

* * * 

## 구문 {#syntax}

```sql
SELECT JSON_PRETTY(json_value [, indent]) FROM <multipartIdentifier>;
```

## 인수 {#arguments}

__*json_value*__  
JSON 문자열입니다.

__*indent*__  
선택 사항입니다. 들여쓰기 수준마다 사용할 문자열입니다. 생략하면 공백 4개입니다.

## 반환 값 {#return-values}
JSON 문자열을 반환합니다. 유효한 JSON이 아닌 인수는 오류를 발생시킵니다.

* * *

## 예제 {#examples}

### 공백 2개로 들여쓰기 {#indent-with-two-spaces}

두 번째 인수로 들여쓰기를 설정합니다:

```sql
SELECT JSON_PRETTY('{"a":[1,2]}', '  ') AS v;
```

```
{
  "a": [
    1,
    2
  ]
}
```

### 중첩된 프로바이더 필드 읽기 {#read-a-nested-provider-field}

다음 쿼리는 GitHub 조직에 있는 리포지토리의 `license` 객체에 서식을 지정합니다:

```sql
SELECT name, JSON_PRETTY(license) AS license
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND license IS NOT NULL
LIMIT 1;
```

자세한 내용은 [https://www.sqlite.org/json1.html#jpretty](https://www.sqlite.org/json1.html#jpretty) 문서를 참조하세요.
