---
title: JSON_ARRAY
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 클라우드 인벤토리
description: "StackQL의 JSON_ARRAY 함수: 값 목록으로 JSON 배열을 생성합니다."
image: "/img/stackql-featured-image.png"
---
인수를 요소로 하는 JSON 배열을 반환합니다. 문자열은 JSON 문자열, 숫자는 JSON 숫자, `NULL`은 JSON `null`이 됩니다. 다른 JSON 함수가 생성한 JSON 값은 문자열이 아닌 JSON으로 포함됩니다.

참고 항목:  
[[` SELECT `]](/language-spec/select) [[` JSON_OBJECT `]](/language-spec/functions/json/json_object) [[` JSON_GROUP_ARRAY `]](/language-spec/functions/json/json_group_array)

* * * 

## 구문 {#syntax}

```sql
SELECT JSON_ARRAY([value, ...]) FROM <multipartIdentifier>;
```

## 인수 {#arguments}

__*value*__  
0개 이상의 값입니다.

## 반환 값 {#return-values}
JSON 배열 문자열을 반환합니다.

* * *

## 예제 {#examples}

### 리터럴로 배열 생성 {#build-an-array-from-literals}

마지막 요소는 `JSON` 함수에서 생성되었으므로 배열로 포함됩니다:

```sql
SELECT JSON_ARRAY(1, 2.5, 'three', NULL, JSON('[4]')) AS v;
```

```
|----------------------------|
|             v              |
|----------------------------|
| [1,2.5,"three",null,[4]]   |
|----------------------------|
```

### 열로 배열 생성 {#build-an-array-from-columns}

다음 쿼리는 GitHub 조직에 있는 각 리포지토리의 이름, 스타 수, 포크 수를 하나의 배열로 반환합니다:

```sql
SELECT name, JSON_ARRAY(name, stargazers_count, forks_count) AS stats
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

자세한 내용은 [https://www.sqlite.org/json1.html#jarray](https://www.sqlite.org/json1.html#jarray) 문서를 참조하세요.
