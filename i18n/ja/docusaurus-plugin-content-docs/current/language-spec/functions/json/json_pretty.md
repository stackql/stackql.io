---
title: JSON_PRETTY
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - クラウドインベントリ
description: "StackQL の JSON_PRETTY 関数：JSON 値を読みやすいようにインデント付きで複数行に整形します。"
image: "/img/stackql-featured-image.png"
---
JSON 値をインデント付きで複数行に整形して返します。ネストされたプロバイダーのフィールドを読む際に使用します。

関連項目：  
[[` SELECT `]](/language-spec/select) [[` JSON `]](/language-spec/functions/json/json-fn) [[` JSON_EXTRACT `]](/language-spec/functions/json/json_extract)

* * * 

## 構文 {#syntax}

```sql
SELECT JSON_PRETTY(json_value [, indent]) FROM <multipartIdentifier>;
```

## 引数 {#arguments}

__*json_value*__  
JSON 文字列。

__*indent*__  
省略可能。インデントの各レベルに使用する文字列。省略した場合は 4 つのスペースです。

## 戻り値 {#return-values}
JSON 文字列を返します。引数が有効な JSON でない場合はエラーが発生します。

* * *

## 例 {#examples}

### 2 つのスペースでインデントする {#indent-with-two-spaces}

2 番目の引数でインデントを設定します：

```sql
SELECT JSON_PRETTY('{"a":[1,2]}', '  ') AS v;
```

```
{
  "a": [
    1,
    2
  ]
}
```

### ネストされたプロバイダーのフィールドを読む {#read-a-nested-provider-field}

次のクエリは、GitHub 組織内のリポジトリの `license` オブジェクトを整形します：

```sql
SELECT name, JSON_PRETTY(license) AS license
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND license IS NOT NULL
LIMIT 1;
```

詳細については、[https://www.sqlite.org/json1.html#jpretty](https://www.sqlite.org/json1.html#jpretty) を参照してください。
