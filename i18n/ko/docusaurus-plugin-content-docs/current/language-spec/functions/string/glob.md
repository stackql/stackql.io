---
title: GLOB
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 클라우드 인벤토리
description: "StackQL의 GLOB 함수: 문자열을 패턴과 비교하는 대소문자 구분 Unix 스타일 와일드카드 일치 검사."
image: "/img/stackql-featured-image.png"
---
문자열이 Unix 파일 이름 와일드카드 패턴과 일치하는지 검사합니다. 일치 검사는 대소문자를 구분합니다. `*` 기호는 임의의 문자 시퀀스와 일치하고, `?` 기호는 문자 1개와 일치하며, `[...]` 식은 집합에 속한 문자 1개와 일치합니다.

참고 항목:  
[[` SELECT `]](/language-spec/select) [[` REGEXP_LIKE `]](/language-spec/functions/re/regexp_like) [[` INSTR `]](/language-spec/functions/string/instr)

* * * 

## 구문 {#syntax}

```sql
SELECT GLOB(pattern, string) FROM <multipartIdentifier>;
```

## 인수 {#arguments}

__*pattern*__  
와일드카드 패턴입니다.

__*string*__  
패턴과 비교할 문자열입니다.

> 연산자 형식인 `string GLOB pattern`은 StackQL 파서에서 허용되지 않으므로 함수 형식을 사용하세요.

## 반환 값 {#return-values}
*string*이 *pattern*과 일치하면 참 값을, 그렇지 않으면 거짓 값을 반환합니다. 프로바이더 관계가 없는 쿼리에서는 `1` 또는 `0`이고, 프로바이더 행에 대해 평가될 때는 `true` 또는 `false`입니다. 결과를 숫자와 비교하지 말고 조건으로 사용하세요.

* * *

## 예제 {#examples}

### 대소문자 구분 일치 {#case-sensitive-matching}

`GLOB` 함수는 대소문자를 구분하여 비교하므로 두 번째 패턴은 일치하지 않습니다:

```sql
SELECT GLOB('*.io', 'stackql.io') AS a, GLOB('*.IO', 'stackql.io') AS b;
```

```
|---|---|
| a | b |
|---|---|
| 1 | 0 |
|---|---|
```

### 이름 패턴으로 행 필터링 {#filter-rows-by-a-name-pattern}

다음 쿼리는 GitHub 조직에서 이름이 `docusaurus-plugin-`으로 시작하는 리포지토리를 반환합니다:

```sql
SELECT name
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND GLOB('docusaurus-plugin-*', name);
```

자세한 내용은 [https://www.sqlite.org/lang_corefunc.html#glob](https://www.sqlite.org/lang_corefunc.html#glob) 문서를 참조하세요.
