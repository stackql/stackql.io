---
title: UNIXEPOCH
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 클라우드 인벤토리
description: "StackQL의 UNIXEPOCH 함수: 시간 값을 선택적 한정자와 함께 1970-01-01 00:00:00 UTC 이후의 초 수로 변환합니다."
image: "/img/stackql-featured-image.png"
---
한정자를 적용한 후 시간 값을 1970-01-01 00:00:00 UTC 이후 경과한 초 수(Unix 타임스탬프)로 반환합니다.

참고 항목:  
[[` SELECT `]](/language-spec/select) [[` DATETIME `]](/language-spec/functions/datetime/datetime-fn) [[` TIMEDIFF `]](/language-spec/functions/datetime/timediff)

* * * 

## 구문 {#syntax}

```sql
SELECT UNIXEPOCH(time_value [, modifier ...]) FROM <multipartIdentifier>;
```

## 인수 {#arguments}

__*time_value*__  
날짜 및 시간 함수가 허용하는 모든 형식의 시간 값입니다. 예를 들어 `2024-01-01 00:00:00`, `2024-01-01T00:00:00Z` 같은 ISO 8601 타임스탬프 또는 `now`를 사용할 수 있습니다.

__*modifier*__  
`+1 day` 또는 `-365 days` 같은 선택적 [날짜 한정자](/language-spec/functions/datetime/date_modifiers)입니다. `subsec` 한정자를 사용하면 초의 소수 부분이 유지됩니다.

## 반환 값 {#return-values}
정수를 반환하며, `subsec` 한정자를 사용하면 부동 소수점 숫자를 반환합니다. 시간 값이 잘못된 경우 결과는 `NULL`입니다.

* * *

## 예제 {#examples}

### 시간 값 변환 {#convert-time-values}

처음 두 값은 같은 시점을 2가지 형식으로 나타낸 것이고, 세 번째 값은 하루를 더합니다:

```sql
SELECT UNIXEPOCH('2024-01-01 00:00:00') AS a,
UNIXEPOCH('2024-01-01T00:00:00Z') AS b,
UNIXEPOCH('2024-01-01', '+1 day') AS c;
```

```
|------------|------------|------------|
|     a      |     b      |     c      |
|------------|------------|------------|
| 1704067200 | 1704067200 | 1704153600 |
|------------|------------|------------|
```

### 경과 기간으로 행 필터링 {#filter-rows-by-age}

다음 쿼리는 GitHub 조직에서 지난 1년 동안 푸시를 받은 리포지토리를 반환합니다:

```sql
SELECT name
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND UNIXEPOCH(pushed_at) > UNIXEPOCH('now', '-365 days');
```

자세한 내용은 [https://www.sqlite.org/lang_datefunc.html](https://www.sqlite.org/lang_datefunc.html) 문서를 참조하세요.
