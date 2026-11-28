---
title: UNIXEPOCH
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 雲端資源清單
description: "StackQL 中的 UNIXEPOCH 函式：將時間值（可加上選用的修飾詞）轉換為自 1970-01-01 00:00:00 UTC 起算的秒數。"
image: "/img/stackql-featured-image.png"
---
傳回套用任何修飾詞後，時間值自 1970-01-01 00:00:00 UTC 起算的秒數（Unix 時間戳記）。

另請參閱：  
[[` SELECT `]](/language-spec/select) [[` DATETIME `]](/language-spec/functions/datetime/datetime-fn) [[` TIMEDIFF `]](/language-spec/functions/datetime/timediff)

* * * 

## 語法 {#syntax}

```sql
SELECT UNIXEPOCH(time_value [, modifier ...]) FROM <multipartIdentifier>;
```

## 引數 {#arguments}

__*time_value*__  
時間值，可使用日期和時間函式接受的任何格式，例如 `2024-01-01 00:00:00`、`2024-01-01T00:00:00Z` 這類 ISO 8601 時間戳記，或 `now`。

__*modifier*__  
選用的[日期修飾詞](/language-spec/functions/datetime/date_modifiers)，例如 `+1 day` 或 `-365 days`。`subsec` 修飾詞會保留秒的小數部分。

## 傳回值 {#return-values}
傳回整數；使用 `subsec` 時傳回浮點數。時間值無效時，結果為 `NULL`。

* * *

## 範例 {#examples}

### 轉換時間值 {#convert-time-values}

前兩個值是以兩種格式表示的同一時間點；第三個值加上一天：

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

### 依存在時間篩選資料列 {#filter-rows-by-age}

下列查詢傳回 GitHub 組織中過去一年內收到推送的存放庫：

```sql
SELECT name
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND UNIXEPOCH(pushed_at) > UNIXEPOCH('now', '-365 days');
```

如需詳細資訊，請參閱 [https://www.sqlite.org/lang_datefunc.html](https://www.sqlite.org/lang_datefunc.html)。
