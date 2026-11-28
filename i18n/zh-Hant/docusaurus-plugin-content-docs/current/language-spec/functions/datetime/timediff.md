---
title: TIMEDIFF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 雲端資源清單
description: "StackQL 中的 TIMEDIFF 函式：兩個時間值之間的差距，以帶正負號的年、月、日和時間字串表示。"
image: "/img/stackql-featured-image.png"
---
以 `(+|-)YYYY-MM-DD HH:MM:SS.SSS` 形式的字串傳回兩個時間值之間的差距，也就是第二個值必須加上多少時間才會達到第一個值。

另請參閱：  
[[` SELECT `]](/language-spec/select) [[` JULIANDAY `]](/language-spec/functions/datetime/julianday) [[` UNIXEPOCH `]](/language-spec/functions/datetime/unixepoch)

* * * 

## 語法 {#syntax}

```sql
SELECT TIMEDIFF(time_value1, time_value2) FROM <multipartIdentifier>;
```

## 引數 {#arguments}

__*time_value1*__  
較晚的時間值，可使用日期和時間函式接受的任何格式。

__*time_value2*__  
較早的時間值。

## 傳回值 {#return-values}
傳回字串；當 *time_value1* 早於 *time_value2* 時為負值。時間值無效時，結果為 `NULL`。

* * *

## 範例 {#examples}

### 時間值之間的差距 {#differences-between-time-values}

月份部分取決於日曆，因此反向計算的差距大小並不相同：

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

### 資源的存在時間 {#age-of-a-resource}

下列查詢顯示 GitHub 組織中每個存放庫在建立後多久收到最後一次推送：

```sql
SELECT name, TIMEDIFF(pushed_at, created_at) AS active_for
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

如需詳細資訊，請參閱 [https://www.sqlite.org/lang_datefunc.html](https://www.sqlite.org/lang_datefunc.html)。
