---
title: CONCAT_WS
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 클라우드 인벤토리
description: "StackQL의 CONCAT_WS 함수: 값 사이에 구분 기호를 넣어 하나의 문자열로 연결하며, NULL 값은 건너뜁니다."
image: "/img/stackql-featured-image.png"
---
첫 번째 인수 다음의 인수들을 하나의 문자열로 연결하며, 첫 번째 인수를 구분 기호로 그 사이에 넣습니다. `NULL` 값은 해당 구분 기호와 함께 건너뜁니다.

참고 항목:  
[[` SELECT `]](/language-spec/select) [[` CONCAT `]](/language-spec/functions/string/concat) [[ 연결 연산자 ]](/language-spec/functions/string/concatenation)

* * * 

## 구문 {#syntax}

```sql
SELECT CONCAT_WS(separator, value [, value ...]) FROM <multipartIdentifier>;
```

## 인수 {#arguments}

__*separator*__  
연속된 값 사이에 넣을 문자열입니다.

__*value*__  
하나 이상의 식입니다. 숫자는 텍스트로 변환됩니다.

## 반환 값 {#return-values}
문자열을 반환합니다. *separator*가 `NULL`이면 결과는 `NULL`입니다.

* * *

## 예제 {#examples}

### 구분 기호로 값 연결 {#join-values-with-a-separator}

`NULL` 값과 해당 구분 기호는 제외됩니다:

```sql
SELECT CONCAT_WS('-', 'a', 'b', NULL, 'c') AS v;
```

```
|-------|
|   v   |
|-------|
| a-b-c |
|-------|
```

### 열로 경로 생성 {#build-a-path-from-columns}

다음 쿼리는 GitHub 조직의 각 리포지토리에 대해 `owner/repository/branch` 경로를 생성합니다:

```sql
SELECT CONCAT_WS('/', 'stackql-labs', name, default_branch) AS repo_path
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

자세한 내용은 [https://www.sqlite.org/lang_corefunc.html#concat_ws](https://www.sqlite.org/lang_corefunc.html#concat_ws) 문서를 참조하세요.
