---
title: PRINTF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 클라우드 인벤토리
description: "StackQL의 PRINTF 함수: C printf 스타일의 서식 문자열로 값의 서식을 지정하여 문자열로 만듭니다."
image: "/img/stackql-featured-image.png"
---
C `printf` 스타일의 서식 문자열에 따라 인수의 서식을 지정하여 문자열로 만듭니다.

참고 항목:  
[[` SELECT `]](/language-spec/select) [[` CONCAT `]](/language-spec/functions/string/concat)

* * * 

## 구문 {#syntax}

```sql
SELECT PRINTF(format [, value ...]) FROM <multipartIdentifier>;
```

## 인수 {#arguments}

__*format*__  
서식 문자열입니다. 변환 지정자에는 `%d`(정수), `%f`(부동 소수점, 예를 들어 `%.2f`), `%s`(문자열), `%x`(16진수), `%q`(SQL 따옴표 처리된 문자열), `%%`(리터럴 퍼센트 기호)가 있으며, `%-30s` 또는 `%08d`처럼 선택적 플래그, 너비, 정밀도를 지정할 수 있습니다.

__*value*__  
변환 지정자에 순서대로 대입할 값입니다.

> StackQL은 `PRINTF` 함수만 허용합니다. SQLite에서 함께 제공하는 `FORMAT` 별칭은 StackQL 파서에서 허용되지 않습니다.

## 반환 값 {#return-values}
문자열을 반환합니다.

* * *

## 예제 {#examples}

### 숫자 서식 지정 {#format-numbers}

다음 쿼리는 소수점 이하 둘째 자리까지 반올림하여 리터럴 퍼센트 기호를 붙이고, 정수를 0으로 채우고, 숫자를 16진수로 출력합니다:

```sql
SELECT PRINTF('%.2f%%', 12.3456) AS pct, PRINTF('%08d', 42) AS padded, PRINTF('%x', 255) AS hex;
```

```
|-----|----------|--------|
| hex |  padded  |  pct   |
|-----|----------|--------|
| ff  | 00000042 | 12.35% |
|-----|----------|--------|
```

### 텍스트 보고서의 열 정렬 {#align-columns-in-a-text-report}

다음 쿼리는 리포지토리 이름을 고정 너비로 채우고 스타 수를 오른쪽 정렬합니다:

```sql
SELECT PRINTF('%-35s %5d stars', name, stargazers_count) AS line
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

자세한 내용은 [https://www.sqlite.org/printf.html](https://www.sqlite.org/printf.html) 문서를 참조하세요.
