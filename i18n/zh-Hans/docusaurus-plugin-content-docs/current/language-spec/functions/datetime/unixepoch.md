---
title: UNIXEPOCH
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 云资源清单
description: "StackQL 中的 UNIXEPOCH 函数：将时间值（可带修饰符）转换为自 1970-01-01 00:00:00 UTC 以来的秒数。"
image: "/img/stackql-featured-image.png"
---
应用所有修饰符后，以自 1970-01-01 00:00:00 UTC 以来的秒数（Unix 时间戳）形式返回时间值。

另请参阅：  
[[` SELECT `]](/language-spec/select) [[` DATETIME `]](/language-spec/functions/datetime/datetime-fn) [[` TIMEDIFF `]](/language-spec/functions/datetime/timediff)

* * * 

## 语法 {#syntax}

```sql
SELECT UNIXEPOCH(time_value [, modifier ...]) FROM <multipartIdentifier>;
```

## 参数 {#arguments}

__*time_value*__  
日期和时间函数接受的任意格式的时间值，例如 `2024-01-01 00:00:00`、`2024-01-01T00:00:00Z` 这样的 ISO 8601 时间戳，或 `now`。

__*modifier*__  
可选的[日期修饰符](/language-spec/functions/datetime/date_modifiers)，例如 `+1 day` 或 `-365 days`。`subsec` 修饰符会保留秒的小数部分。

## 返回值 {#return-values}
返回一个整数；使用 `subsec` 时返回浮点数。时间值无效时，结果为 `NULL`。

* * *

## 示例 {#examples}

### 转换时间值 {#convert-time-values}

前两个值是以两种格式表示的同一时刻；第三个值加上了一天：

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

### 按时间远近过滤行 {#filter-rows-by-age}

以下查询返回 GitHub 组织中过去一年内收到过推送的仓库：

```sql
SELECT name
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND UNIXEPOCH(pushed_at) > UNIXEPOCH('now', '-365 days');
```

有关更多信息，请参阅 [https://www.sqlite.org/lang_datefunc.html](https://www.sqlite.org/lang_datefunc.html)。
