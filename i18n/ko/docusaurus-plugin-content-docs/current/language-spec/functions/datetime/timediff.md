---
title: TIMEDIFF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 클라우드 인벤토리
description: "StackQL의 TIMEDIFF 함수: 두 시간 값의 차이를 부호가 있는 연, 월, 일 및 시간 형식으로 나타낸 문자열."
image: "/img/stackql-featured-image.png"
---
두 시간 값의 차이를 `(+|-)YYYY-MM-DD HH:MM:SS.SSS` 형식의 문자열로 반환합니다. 이 값은 두 번째 값에 더해야 첫 번째 값이 되는 시간의 양입니다.

참고 항목:  
[[` SELECT `]](/language-spec/select) [[` JULIANDAY `]](/language-spec/functions/datetime/julianday) [[` UNIXEPOCH `]](/language-spec/functions/datetime/unixepoch)

* * * 

## 구문 {#syntax}

```sql
SELECT TIMEDIFF(time_value1, time_value2) FROM <multipartIdentifier>;
```

## 인수 {#arguments}

__*time_value1*__  
나중 시간 값으로, 날짜 및 시간 함수가 허용하는 모든 형식을 사용할 수 있습니다.

__*time_value2*__  
이전 시간 값입니다.

## 반환 값 {#return-values}
문자열을 반환하며, *time_value1*이 *time_value2*보다 이전이면 음수 값입니다. 시간 값이 잘못된 경우 결과는 `NULL`입니다.

* * *

## 예제 {#examples}

### 시간 값 사이의 차이 {#differences-between-time-values}

월 부분은 달력에 따라 달라지므로 순서를 바꾼 차이는 크기가 같지 않습니다:

```sql
SELECT TIMEDIFF('2024-03-01', '2024-01-15') AS a,
TIMEDIFF('2024-01-15', '2024-03-01') AS b,
TIMEDIFF('2024-01-01 12:00:00', '2024-01-01 09:30:15') AS c;
```

```
|--------------------------|--------------------------|--------------------------|
|            a             |            b             |            c             |
|--------------------------|--------------------------|--------------------------|
| +0000-01-15 00:00:00.000 | -0000-01-17 00:00:00.000 | +0000-00-00 02:29:45.000 |
|--------------------------|--------------------------|--------------------------|
```

### 리소스의 경과 기간 {#age-of-a-resource}

다음 쿼리는 GitHub 조직의 각 리포지토리가 생성된 후 얼마나 지나서 마지막 푸시를 받았는지 보여 줍니다:

```sql
SELECT name, TIMEDIFF(pushed_at, created_at) AS active_for
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

자세한 내용은 [https://www.sqlite.org/lang_datefunc.html](https://www.sqlite.org/lang_datefunc.html) 문서를 참조하세요.
