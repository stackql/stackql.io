---
title: CONCAT
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 클라우드 인벤토리
description: "StackQL의 CONCAT 함수: 임의 개수의 값을 하나의 문자열로 연결하며, NULL 인수는 건너뜁니다."
image: "/img/stackql-featured-image.png"
---
인수를 하나의 문자열로 연결합니다. `NULL` 인수는 건너뜁니다. 반면 [`||` 연산자](/language-spec/functions/string/concatenation)는 피연산자 중 하나가 `NULL`이면 `NULL`을 반환합니다.

참고 항목:  
[[` SELECT `]](/language-spec/select) [[` CONCAT_WS `]](/language-spec/functions/string/concat_ws) [[ 연결 연산자 ]](/language-spec/functions/string/concatenation)

* * * 

## 구문 {#syntax}

```sql
SELECT CONCAT(value [, value ...]) FROM <multipartIdentifier>;
```

## 인수 {#arguments}

__*value*__  
하나 이상의 식입니다. 숫자는 텍스트로 변환됩니다.

## 반환 값 {#return-values}
문자열을 반환합니다. 모든 인수가 `NULL`이면 결과는 빈 문자열입니다.

* * *

## 예제 {#examples}

### NULL 값 생략 {#skip-null-values}

`NULL` 인수는 결과에 아무것도 추가하지 않습니다:

```sql
SELECT CONCAT('stackql', '-', NULL, 'labs') AS v;
```

```
|--------------|
|      v       |
|--------------|
| stackql-labs |
|--------------|
```

### 열로 레이블 생성 {#build-a-label-from-columns}

다음 쿼리는 GitHub 조직의 각 리포지토리에 주 언어를 나타내는 레이블을 붙입니다:

```sql
SELECT name, CONCAT(name, ' (', language, ')') AS label
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

자세한 내용은 [https://www.sqlite.org/lang_corefunc.html#concat](https://www.sqlite.org/lang_corefunc.html#concat) 문서를 참조하세요.
