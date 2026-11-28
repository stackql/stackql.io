---
title: TYPEOF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 雲端資源清單
description: "StackQL 中的 TYPEOF 函式：值的儲存型別，為 null、integer、real、text 或 blob 之一。"
image: "/img/stackql-featured-image.png"
---
傳回值的儲存型別：`null`、`integer`、`real`、`text` 或 `blob`。Provider 回應中的物件和陣列欄位會以 JSON 文字儲存，因此會回報 `text`。

另請參閱：  
[[` SELECT `]](/language-spec/select) [[ 資料型別 ]](/language-spec/data-types) [[` JSON_TYPE `]](/language-spec/functions/json/json_type)

* * * 

## 語法 {#syntax}

```sql
SELECT TYPEOF(expression) FROM <multipartIdentifier>;
```

## 引數 {#arguments}

__*expression*__  
任何運算式。

## 傳回值 {#return-values}
傳回字串。

* * *

## 範例 {#examples}

### 常值的型別 {#types-of-literal-values}

每個常值都會回報自己的型別：

```sql
SELECT TYPEOF(42) AS i, TYPEOF(4.2) AS r, TYPEOF('42') AS t, TYPEOF(NULL) AS n, TYPEOF(x'00') AS b;
```

```
|------|---------|------|------|------|
|  b   |    i    |  n   |  r   |  t   |
|------|---------|------|------|------|
| blob | integer | null | real | text |
|------|---------|------|------|------|
```

### Provider 欄位的型別 {#types-of-provider-fields}

下列查詢顯示 GitHub 存放庫資料列中一個整數欄位、一個陣列欄位，以及一個有時缺少的物件欄位的型別：

```sql
SELECT name,
TYPEOF(stargazers_count) AS stars_type,
TYPEOF(topics) AS topics_type,
TYPEOF(license) AS license_type
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

如需詳細資訊，請參閱 [https://www.sqlite.org/lang_corefunc.html#typeof](https://www.sqlite.org/lang_corefunc.html#typeof)。
