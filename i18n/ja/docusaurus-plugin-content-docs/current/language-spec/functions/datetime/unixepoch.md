---
title: UNIXEPOCH
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - クラウドインベントリ
description: "StackQL の UNIXEPOCH 関数：時刻値に省略可能な修飾子を適用し、1970-01-01 00:00:00 UTC からの秒数に変換します。"
image: "/img/stackql-featured-image.png"
---
修飾子を適用した後の時刻値を、1970-01-01 00:00:00 UTC からの秒数（Unix タイムスタンプ）として返します。

関連項目：  
[[` SELECT `]](/language-spec/select) [[` DATETIME `]](/language-spec/functions/datetime/datetime-fn) [[` TIMEDIFF `]](/language-spec/functions/datetime/timediff)

* * * 

## 構文 {#syntax}

```sql
SELECT UNIXEPOCH(time_value [, modifier ...]) FROM <multipartIdentifier>;
```

## 引数 {#arguments}

__*time_value*__  
日付と時刻の関数が受け付ける任意の形式の時刻値。たとえば `2024-01-01 00:00:00`、`2024-01-01T00:00:00Z` のような ISO 8601 タイムスタンプ、または `now` です。

__*modifier*__  
省略可能。`+1 day` や `-365 days` などの[日付修飾子](/language-spec/functions/datetime/date_modifiers)。`subsec` 修飾子を指定すると、秒の小数部が保持されます。

## 戻り値 {#return-values}
整数を返します。`subsec` を指定した場合は浮動小数点数を返します。無効な時刻値の場合、結果は `NULL` です。

* * *

## 例 {#examples}

### 時刻値を変換する {#convert-time-values}

最初の 2 つの値は、同じ時点を 2 つの形式で表したものです。3 番目の値は 1 日を加算します：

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

### 経過期間で行をフィルタリングする {#filter-rows-by-age}

次のクエリは、GitHub 組織内のリポジトリのうち、過去 1 年間にプッシュを受けたものを返します：

```sql
SELECT name
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND UNIXEPOCH(pushed_at) > UNIXEPOCH('now', '-365 days');
```

詳細については、[https://www.sqlite.org/lang_datefunc.html](https://www.sqlite.org/lang_datefunc.html) を参照してください。
