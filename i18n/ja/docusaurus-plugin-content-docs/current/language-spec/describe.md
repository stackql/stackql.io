---
title: DESCRIBE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - クラウドインベントリ
description: "StackQL の DESCRIBE：クエリやミューテーションの前に、リソースのフィールド、または特定のメソッドのパラメーターと戻り値の型を一覧表示します。"
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';
import Tabs from '@theme/Tabs';
import TabItem from '@theme/TabItem';

リソース、またはリソースの特定のメソッドを記述します。

関連項目：
[[ StackQL リソース階層 ]](/getting-started/resource-hierarchy)

* * *

## 構文 {#syntax}

*describeStatement::=*

<RailroadDiagram
type="describe"
/>

&nbsp;
&nbsp;

```sql
DESCRIBE [ METHOD ] [ EXTENDED ] <multipartIdentifier> ;
DESC [ EXTENDED ] <multipartIdentifier> ;
```

リソースを記述する場合は、`DESC` を `DESCRIBE` のエイリアスとして使用できます。`DESCRIBE METHOD` には完全なキーワードが必要です。

## レスポンス {#response}

<Tabs
  defaultValue="describe-resource"
  values={[
    { label: 'DESCRIBE', value: 'describe-resource', },
    { label: 'DESCRIBE METHOD', value: 'describe-method', },
  ]
}>
<TabItem value="describe-resource">

| 列 | 説明 |
| --- | --- |
| `name` | フィールド名 |
| `type` | データ型（`string`、`integer`、`boolean`、`number`、`object`、`array`） |
| `description` | フィールドの説明（`EXTENDED` を指定した場合） |

</TabItem>
<TabItem value="describe-method">

| 列 | 説明 |
| --- | --- |
| `name` | フィールド名 |
| `type` | データ型（`string`、`integer`、`boolean`、`number`、`object`、`array`） |
| `param_type` | `input_required`、`input_optional`、または `output` |
| `shape` | フィールドを記述する JSON オブジェクト：`type` と、該当する場合は `format`、`enum`、`wire_name`（API 自体のフィールド名）、`child_count`、`properties`、`required`、`items`。ネストされたオブジェクトと配列は 1 レベル展開されます。スキーマがさらに続くノードには `truncated: true` が付きます。`EXTENDED` を指定した場合は `description` も含まれます |
| `description` | フィールドの説明（`EXTENDED` を指定した場合） |

</TabItem>
</Tabs>

* * *

## 例 {#examples}

### 基本的な `DESCRIBE` 文 {#basic-describe-statement}
認証済みのセッションから基本的な `DESCRIBE` 文を実行し、リソースのフィールドを一覧表示します。

```sql
-- Show the available fields in a Compute Engine resource
DESCRIBE google.compute.instances;
```

### 拡張 `DESCRIBE` 文 {#extended-describe-statement}
認証済みのセッションから拡張 `DESCRIBE` 文を実行し、リソースのフィールドとその説明を一覧表示します。

```sql
-- Show the available fields in a Compute Engine resource
DESCRIBE EXTENDED google.compute.instances;
```

### `DESC` エイリアス {#desc-alias}
`DESC` は、リソースに対する `DESCRIBE` の短縮形で、`EXTENDED` の有無にかかわらず使用できます。`DESCRIBE` と同様に、どこでも読み取り専用の文として扱われます。これには、`read_only` モードと `safe` モードでの MCP サーバーの `run_select_query` ツールも含まれます。

```sql
-- Same result as DESCRIBE EXTENDED google.compute.instances
DESC EXTENDED google.compute.instances;
```

### 基本的な `DESCRIBE METHOD` 文 {#basic-describe-method-statement}
リソースの 1 つのメソッドをイントロスペクトします。結果には入力パラメーターとレスポンスフィールドが含まれ、ネストされた構造の最初のレベルが `shape` 列に表示されます。`v1.1.959` 以降、`DESCRIBE METHOD` はこの型付きの浅いビューを返し、検証済みのプロバイダードキュメントのみを読み取ります。プロバイダーの API 呼び出しは行いません。`EXTENDED` を指定すると説明が追加されます。

```sql
-- Show the inputs and outputs for the buckets.get method
DESCRIBE METHOD google.storage.buckets.get;
```

### 拡張 `DESCRIBE METHOD` 文 {#extended-describe-method-statement}
拡張 `DESCRIBE METHOD` 文を実行し、形状に加えてフィールドごとの説明も含めます。

```sql
-- Show inputs, outputs, and descriptions for the buckets.insert method
DESCRIBE METHOD EXTENDED google.storage.buckets.insert;
```

### `INSERT` のペイロードを確認する {#discovering-an-insert-payload}
`DESCRIBE METHOD` は、`INSERT`（またはミューテーションを行う任意のメソッド）が受け付けるフィールドを確認するための標準的な方法です。リクエストボディのフィールドは、宣言された型を持つ `data__` 入力として表示されます。`shape` 列には、ネストされた各フィールドの最初のレベルが表示されます。

```sql
-- See what google.compute.instances.insert accepts
DESCRIBE METHOD EXTENDED google.compute.instances.insert;
```

### ネストされたフィールドの掘り下げ {#drilling-into-a-nested-field}
`stackql_preview.metadata.method_fields` リレーションは、展開を制御できる同じビューを返します。`--preview` フラグは不要です。このリレーションは `SELECT *` を受け付け、`provider`、`service`、`resource`、`method` の述語が必要です。省略可能な述語は、`path`（展開するフィールドへのドット区切りのパス。配列の項目は暗黙的にたどられます）、`depth`（展開するレベル数。デフォルトは `1`、最大は `32`）、`descriptions`（説明を含めるには `'true'`）、`param_type`（`input`、`output`、`input_required`、`input_optional` のいずれか）、`include_global`（プロバイダードキュメントがグローバルに宣言している省略可能なクエリパラメーターを含めるには `'true'`）です。1 つのビューは 4096 個のスキーマノードに制限されます。MCP の [`describe_method`](/mcp/describe_method) ツールも同じオプションを受け付けます。

次のクエリは、インスタンスのネットワークインターフェイスのアクセス設定を、説明付きで 2 レベルの深さまで展開し、リクエストの入力のみを表示します：

```sql
SELECT * FROM stackql_preview.metadata.method_fields
WHERE provider = 'google' AND service = 'compute'
  AND resource = 'instances' AND method = 'insert'
  AND path = 'data__networkInterfaces.accessConfigs'
  AND depth = 2 AND descriptions = 'true' AND param_type = 'input';
```
