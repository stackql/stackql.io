---
title: TIMEDIFF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 云资源清单
description: "StackQL 中的 TIMEDIFF 函数：以带符号的年、月、日和时间字符串形式返回两个时间值之差。"
image: "/img/stackql-featured-image.png"
---
返回两个时间值之差，形式为 `(+|-)YYYY-MM-DD HH:MM:SS.SSS` 的字符串，即第二个值需要加上多少时间才能到达第一个值。

另请参阅：  
[[` SELECT `]](/language-spec/select) [[` JULIANDAY `]](/language-spec/functions/datetime/julianday) [[` UNIXEPOCH `]](/language-spec/functions/datetime/unixepoch)

* * * 

## 语法 {#syntax}

```sql
SELECT TIMEDIFF(time_value1, time_value2) FROM <multipartIdentifier>;
```

## 参数 {#arguments}

__*time_value1*__  
较晚的时间值，可采用日期和时间函数接受的任意格式。

__*time_value2*__  
较早的时间值。

## 返回值 {#return-values}
返回一个字符串，当 *time_value1* 早于 *time_value2* 时为负值。时间值无效时，结果为 `NULL`。

* * *

## 示例 {#examples}

### 时间值之差 {#differences-between-time-values}

月份部分取决于日历，因此反向计算的差值大小并不相同：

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

### 资源的存续时长 {#age-of-a-resource}

以下查询显示 GitHub 组织中每个仓库在创建后多久收到了最后一次推送：

```sql
SELECT name, TIMEDIFF(pushed_at, created_at) AS active_for
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

有关更多信息，请参阅 [https://www.sqlite.org/lang_datefunc.html](https://www.sqlite.org/lang_datefunc.html)。
