---
title: PRINTF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 雲端資源清單
description: "StackQL 中的 PRINTF 函式：以 C printf 樣式的格式字串將值格式化為字串。"
image: "/img/stackql-featured-image.png"
---
依照 C `printf` 樣式的格式字串，將其引數格式化為字串。

另請參閱：  
[[` SELECT `]](/language-spec/select) [[` CONCAT `]](/language-spec/functions/string/concat)

* * * 

## 語法 {#syntax}

```sql
SELECT PRINTF(format [, value ...]) FROM <multipartIdentifier>;
```

## 引數 {#arguments}

__*format*__  
格式字串。轉換包括 `%d`（整數）、`%f`（浮點數，例如 `%.2f`）、`%s`（字串）、`%x`（十六進位）、`%q`（以 SQL 引號括住的字串）和 `%%`（常值百分比符號），並可加上選用的旗標、寬度和精確度，例如 `%-30s` 或 `%08d`。

__*value*__  
依序代入各個轉換的值。

> StackQL 只接受 `PRINTF`；StackQL 剖析器不接受 SQLite 另外提供的 `FORMAT` 別名。

## 傳回值 {#return-values}
傳回字串。

* * *

## 範例 {#examples}

### 格式化數字 {#format-numbers}

下列查詢四捨五入至小數點後兩位並加上常值百分比符號、以零填補整數，並以十六進位輸出數字：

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

### 在文字報表中對齊資料行 {#align-columns-in-a-text-report}

下列查詢將存放庫名稱填補至固定寬度，並將星號數靠右對齊：

```sql
SELECT PRINTF('%-35s %5d stars', name, stargazers_count) AS line
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

如需詳細資訊，請參閱 [https://www.sqlite.org/printf.html](https://www.sqlite.org/printf.html)。
