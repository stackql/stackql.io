---
title: TIMEDIFF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - クラウドインベントリ
description: "StackQL の TIMEDIFF 関数：2 つの時刻値の差を、符号付きの年、月、日、時刻の文字列で返します。"
image: "/img/stackql-featured-image.png"
---
2 つの時刻値の差を `(+|-)YYYY-MM-DD HH:MM:SS.SSS` 形式の文字列で返します。これは、2 番目の値に加算すると 1 番目の値になる時間の量です。

関連項目：  
[[` SELECT `]](/language-spec/select) [[` JULIANDAY `]](/language-spec/functions/datetime/julianday) [[` UNIXEPOCH `]](/language-spec/functions/datetime/unixepoch)

* * * 

## 構文 {#syntax}

```sql
SELECT TIMEDIFF(time_value1, time_value2) FROM <multipartIdentifier>;
```

## 引数 {#arguments}

__*time_value1*__  
後の時刻値。日付と時刻の関数が受け付ける任意の形式で指定します。

__*time_value2*__  
前の時刻値。

## 戻り値 {#return-values}
文字列を返します。*time_value1* が *time_value2* より前の場合は負の値になります。無効な時刻値の場合、結果は `NULL` です。

* * *

## 例 {#examples}

### 時刻値の差 {#differences-between-time-values}

月の部分はカレンダーに依存するため、順序を逆にした差は同じ大きさになりません：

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

### リソースの経過時間 {#age-of-a-resource}

次のクエリは、GitHub 組織内の各リポジトリについて、作成から最後のプッシュまでの期間を表示します：

```sql
SELECT name, TIMEDIFF(pushed_at, created_at) AS active_for
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

詳細については、[https://www.sqlite.org/lang_datefunc.html](https://www.sqlite.org/lang_datefunc.html) を参照してください。
