---
title: PRINTF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - クラウドインベントリ
description: "StackQL の PRINTF 関数：C の printf 形式の書式文字列を使って、値を文字列に整形します。"
image: "/img/stackql-featured-image.png"
---
C の `printf` 形式の書式文字列に従って、引数を文字列に整形します。

関連項目：  
[[` SELECT `]](/language-spec/select) [[` CONCAT `]](/language-spec/functions/string/concat)

* * * 

## 構文 {#syntax}

```sql
SELECT PRINTF(format [, value ...]) FROM <multipartIdentifier>;
```

## 引数 {#arguments}

__*format*__  
書式文字列。変換指定には `%d`（整数）、`%f`（浮動小数点数、たとえば `%.2f`）、`%s`（文字列）、`%x`（16 進数）、`%q`（SQL の引用符で囲んだ文字列）、`%%`（リテラルのパーセント記号）があり、`%-30s` や `%08d` のように省略可能なフラグ、幅、精度を指定できます。

__*value*__  
変換指定に順に代入される値。

> StackQL が受け付けるのは `PRINTF` のみです。SQLite も提供している `FORMAT` エイリアスは、StackQL パーサーでは受け付けられません。

## 戻り値 {#return-values}
文字列を返します。

* * *

## 例 {#examples}

### 数値を整形する {#format-numbers}

次のクエリは、リテラルのパーセント記号付きで小数点以下 2 桁に丸め、整数をゼロで埋め、数値を 16 進数で出力します：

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

### テキストレポートの列を揃える {#align-columns-in-a-text-report}

次のクエリは、リポジトリ名を固定幅になるように埋め、スター数を右揃えにします：

```sql
SELECT PRINTF('%-35s %5d stars', name, stargazers_count) AS line
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

詳細については、[https://www.sqlite.org/printf.html](https://www.sqlite.org/printf.html) を参照してください。
