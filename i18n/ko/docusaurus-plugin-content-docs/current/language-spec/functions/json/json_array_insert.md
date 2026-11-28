---
title: JSON_ARRAY_INSERT
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 클라우드 인벤토리
description: "StackQL의 JSON_ARRAY_INSERT 함수: JSON 배열의 지정된 위치에 값을 삽입하고 이후 요소를 뒤로 이동합니다."
image: "/img/stackql-featured-image.png"
---
JSON 배열의 지정된 위치에 하나 이상의 값을 삽입합니다. 해당 위치와 그 이후의 기존 요소는 오른쪽으로 한 칸씩 이동하며, `$[#]` 경로는 끝에 추가합니다.

참고 항목:  
[[` SELECT `]](/language-spec/select) [[` JSON_INSERT `]](/language-spec/functions/json/json_insert) [[` JSON_ARRAY_LENGTH `]](/language-spec/functions/json/json_array_length)

* * * 

## 구문 {#syntax}

```sql
SELECT JSON_ARRAY_INSERT(json_array, path, value [, path, value ...]) FROM <multipartIdentifier>;
```

## 인수 {#arguments}

__*json_array*__  
배열을 포함하는 JSON 값입니다.

__*path*__  
삽입 위치의 JSON 경로입니다. 예를 들어 `$[0]`, `$[1]` 또는 `$[#]`(마지막 요소 뒤)입니다.

__*value*__  
해당 위치에 삽입할 값입니다.

## 반환 값 {#return-values}
수정된 JSON 문자열을 반환합니다.

* * *

## 예제 {#examples}

### 삽입 및 추가 {#insert-and-append}

첫 번째 호출은 두 번째 위치에 삽입하고, 두 번째 호출은 끝에 추가합니다:

```sql
SELECT JSON_ARRAY_INSERT('[1, 2, 3]', '$[1]', 'x') AS a,
JSON_ARRAY_INSERT('[1, 2, 3]', '$[#]', 'end') AS b;
```

```
|---------------|-----------------|
|       a       |        b        |
|---------------|-----------------|
| [1,"x",2,3]   | [1,2,3,"end"]   |
|---------------|-----------------|
```

### 배열 필드 앞에 추가 {#prepend-to-an-array-field}

다음 쿼리는 GitHub 조직에 있는 각 리포지토리의 `topics` 배열 시작 부분에 값을 추가합니다:

```sql
SELECT name, JSON_ARRAY_INSERT(topics, '$[0]', 'stackql') AS topics
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

자세한 내용은 [https://www.sqlite.org/json1.html#jarrayins](https://www.sqlite.org/json1.html#jarrayins) 문서를 참조하세요.
