---
title: ネイティブ IaC（プレビュー版）
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - Infrastructure as Code
  - iac
  - 望ましい状態
  - 収束
  - プレビュー版
description: "stackql_preview.iac リレーションに対する SQL 文で、望ましい状態のリソース仕様からクラウドデプロイの収束、プレビュー、適用、破棄、復旧を行う StackQL のプレビュー版機能。"
image: "/img/stackql-featured-image.png"
---

関連項目：  
[[ トランザクション ]](/language-spec/transactions) [[ プロバイダーセッションとシークレット ]](/getting-started/provider-sessions) [[` mcp `]](/command-line-usage/mcp) [[ グローバルフラグ ]](/command-line-usage/global-flags)

StackQL は、望ましい状態を扱うエンジンを `stackql_preview.iac` 配下の SQL リレーションとして公開します。名前付きのリソースのコレクションは、JSON のリソース仕様で宣言するか、組み込みのブループリントからレンダリングします。このコレクションは、`INSERT` で収束させ、`SELECT` でプレビューし、`DELETE` で破棄し、`UPDATE` で復旧します。StackQL は、管理するリソースをその ID と依存関係とともにローカルの台帳に記録します。同じコレクションに対する以降の実行では、この台帳を使って同じリソースを更新または削除します。台帳が保持するのは所有権と進行状況であり、リソース属性のコピーではありません。望ましい状態は、実行のたびにプロバイダー上の実際の状態と比較されます。

:::caution[プレビュー版]

ネイティブ IaC はプレビュー版の機能です。動作、構文、出力はリリース間で予告なく変更される可能性があるため、本番環境ではこれに依存しないでください。ここで説明する SQL 動詞は、StackQL `v1.1.975` 以降で利用できます。`v1.0` から `v1.1.959` までのリリースでは、代わりに `stackql_preview.iac.run` と `stackql_preview.iac.destroy` に対する `SELECT` を使用していましたが、どちらの形式も現在は受け付けられません。

:::

ネイティブ IaC は、StackQL のデプロイフレームワークである [stackql-deploy](https://stackql-deploy.io/) とは別のものです。stackql-deploy は、マニフェストから通常の StackQL クエリを実行し、独自のステートを保持しません。

## ネイティブ IaC の有効化 {#enabling-native-iac}

これらのリレーションは、プレビュー版のオプトインを指定して StackQL を起動した場合にのみ存在します。指定しない場合、文は `could not locate table` で失敗します。

```bash
stackql shell --preview '{"unstable":true}'
```

同じフラグは `exec`、`srv`、`mcp` でも機能します。`--preview` の `iacStateRoot` キーを指定すると、台帳がアプリケーションルート配下のデフォルトの場所から移動します（[台帳とステートの場所](#ledger-and-state-location)を参照）。

```bash
stackql shell --preview '{"unstable":true,"iacStateRoot":"/srv/stackql/iac"}'
```

収束、プレビュー、破棄には、仕様に含まれるプロバイダーの認証情報も必要です。認証情報は、ほかのクエリと同じように解決されます。

## リレーションと動詞 {#relations-and-verbs}

<div className="table-stack-mobile">

| 文 | 効果 |
|--|--|
| `INSERT INTO stackql_preview.iac.run` | コレクションを望ましい状態に収束させます。各リソースを作成、更新するか、変更せずに残します。 |
| `DELETE FROM stackql_preview.iac.run` | 台帳にある ID と依存関係を使って、コレクションのリソースを破棄します。依存するリソースが先に削除されます。 |
| `SELECT ... FROM stackql_preview.iac.plan` | 収束をプレビューします。リソースごとに 1 行を返し、予定されるアクションと変更セットを含みます。台帳とプロバイダーの状態を読み取りますが、ミューテーションは送信せず、何も書き込みません。 |
| `INSERT INTO stackql_preview.iac.plan` | プレビューが返した変更セットを適用します。 |
| `UPDATE stackql_preview.iac.recover` | 保留中の台帳エントリについて、運用者が検証した結果を記録します。ローカルの台帳のみが対象で、プロバイダーの呼び出しは行いません。 |
| `SELECT ... FROM stackql_preview.iac.ledger` | リソースの ID とフェーズを読み取ります。ロック、ジャーナル、プロバイダーの呼び出しは発生しません。 |
| `INSERT INTO stackql_preview.iac.run (blueprint, ...)` | `aws_vpc_subnet` などの組み込みのブループリントを収束させます。 |

</div>

<br/>

それ以外の動詞は、使用すべき文を示すメッセージとともに拒否されます。たとえば、`run` からの `SELECT` は次のようになります。

```sql
/*
SELECT * FROM stackql_preview.iac.run WHERE collection = 'demo';
-- FAILS with use INSERT INTO stackql_preview.iac.run to converge or DELETE FROM stackql_preview.iac.run to destroy
*/
```

### 検出 {#discovery}

`SHOW` と `DESCRIBE` は、リレーションとそれぞれが受け付ける内容を一覧表示します。コレクションは不要で、プロバイダーの呼び出しも行いません。

```sql
SHOW RESOURCES IN stackql_preview.iac;
```

```
|----------------|------------------------------------|
|      name      |                 id                 |
|----------------|------------------------------------|
| run            | stackql_preview.iac.run            |
|----------------|------------------------------------|
| recover        | stackql_preview.iac.recover        |
|----------------|------------------------------------|
| ledger         | stackql_preview.iac.ledger         |
|----------------|------------------------------------|
| plan           | stackql_preview.iac.plan           |
|----------------|------------------------------------|
| aws_vpc_subnet | stackql_preview.iac.aws_vpc_subnet |
|----------------|------------------------------------|
```

`SHOW METHODS` は、リレーションの動詞と必須の入力を返します。

```sql
SHOW METHODS IN stackql_preview.iac.run;
```

```
|------------|------------------------------------|---------|
| MethodName |           RequiredParams           | SQLVerb |
|------------|------------------------------------|---------|
| run        | collection, one of                 | INSERT  |
|            | blueprint/resources/resources_file |         |
|------------|------------------------------------|---------|
| destroy    | collection                         | DELETE  |
|------------|------------------------------------|---------|
```

`SHOW METHODS IN stackql_preview.iac.plan` は、`preview`（`SELECT`、`collection` と `resources` が必須）と `apply`（`INSERT`、`collection` と `change_set` が必須）を一覧表示します。`DESCRIBE stackql_preview.iac.plan` はプレビューの 5 つの列を一覧表示し、`DESCRIBE EXTENDED stackql_preview.iac.aws_vpc_subnet` はブループリントの入力を一覧表示します。`run`、`ledger`、`recover` に対する `DESCRIBE` は、そのリレーションが列ではなく仕様を受け取ることを返します。

## 文のルール {#statement-rules}

- 常に完全修飾名 `stackql_preview.iac.<relation>` を使用してください。
- `INSERT` には、列リストと、ちょうど 1 つの `VALUES` 行が必要です。
- すべての値は文字列リテラルまたは数値リテラルです。`concat(...)` などの式は拒否されます。JSON は SQL の文字列リテラルに入れます。[セッション変数](/getting-started/session-variables)（`$name`）は先にリテラルに解決されるため、受け付けられます。
- `WHERE` は、`AND` で結合された `column = literal` の述語のみを受け付けます。`LIKE`、`>`、`OR`、`ORDER BY` は拒否されます。
- `RETURNING *` を指定すると、文は結果の行を返します。指定しない場合も、収束や破棄は最後まで実行されますが、行は返さず、いずれかのリソースが失敗したか未完了の場合は失敗します。
- 失敗、エラー、または未完了のリソースがあると文は失敗し、`stackql exec` はステータス `1` で終了します。その場合も、`RETURNING *` を指定すれば診断用の行が返されます。

## パラメーター {#parameters}

| パラメーター | 使用する文 | ルール |
|--|--|--|
| `collection` | すべての文 | 必須。台帳のキーの接頭辞、リースのスコープ、および以降の実行で同じリソースを指定する手段。 |
| `resources` | `run` の `INSERT`、`plan` の `SELECT` | インラインの JSON の[リソース仕様](#resource-specification)。プレビューが受け付ける唯一の入力元。 |
| `resources_file` | `run` の `INSERT` | JSON の仕様ファイルのパス。StackQL プロセスが読み取ります。 |
| `blueprint` | `run` の `INSERT` | [ブループリント](#blueprints)のハンドル（たとえば `aws_vpc_subnet`）。その入力は追加の列として指定します。 |
| `inputs` | `run` の `INSERT`、`plan` | バインディング入力を表す 1 つの JSON オブジェクト。JSON の数値は精度を保持します。文字列はリテラル値であり、SQL やテンプレートではありません。 |
| `inputs_file` | `run` の `INSERT`、`plan` | 同じオブジェクトを保持するファイルのパス。`inputs` と `inputs_file` のどちらか一方を指定し、両方は指定しないでください。 |
| `state` | すべての文 | 省略可能なディレクトリ名。IaC ステートルートを基準とした相対名で、ルートの内部を指します。デフォルト：ルートそのもの。 |
| `region` およびその他の列 | `run`、`plan` | StackQL 自体は使用せず、実行のスコープ（プロバイダーのパラメーター）としてそのまま渡されます。`ledger` と `recover` では拒否されます。 |
| `run_id` | `run` | 省略可能。省略した場合、StackQL は実行ごとに一意の `<UTC timestamp>-<random>` 形式の ID を付与します。明示的に指定する ID は、ステートディレクトリ内で一意である必要があります。 |
| `prune` | `run` の `INSERT`、`plan` の `SELECT` | 省略可能。`0`（デフォルト）または `1`。`1` を指定すると、コレクションの台帳に記録されているが仕様にないリソースが削除されます。[省略されたリソースのプルーニング](#pruning-omitted-resources)を参照してください。`v1.2.1028` 以降。 |
| `change_set` | `plan` の `INSERT` | 必須。プレビューの行にある `change_set` 文字列。 |
| `keys` | `run` の `DELETE` | 省略可能。部分的な破棄の対象とするリソースキーの、空でない JSON 配列。たとえば `'["aws/ec2/subnet"]'`。 |
| `resource_key` | `ledger`、`recover` | `ledger` では省略可能なフィルター、`recover` では必須。 |
| `version`, `outcome`, `identity` | `recover` | [復旧](#recovery)を参照してください。 |

<br/>

`INSERT INTO stackql_preview.iac.run` には、`blueprint`、`resources`、`resources_file` のいずれか 1 つだけが必要です。`SELECT FROM stackql_preview.iac.plan` には `collection` と `resources` が必須です。`ledger` が受け付けるのは `collection`、`state`、`resource_key` のみです。`recover` は、`WHERE` では `collection`、`state`、`resource_key`、`version` を受け付け、`SET` では `outcome` と `identity` のみを受け付けます。

## リソース仕様 {#resource-specification}

仕様は、リソースの JSON リスト、またはそのリストを `resources` メンバーに持つオブジェクトです。リソースキーは一意である必要があります。各リソースでは、プロバイダー、作成に使用する `service.resource` のアドレス、ID を保持するレスポンスフィールド、その ID でリソースを指定するリクエストパラメーターを指定し、あわせて望ましいプロパティとほかのリソースへの依存関係を指定します。[omnisdk の例](https://github.com/stackql-labs/omnisdk/tree/main/cicd/examples/aws-vpc-subnet)にある次の仕様は、AWS の VPC と、それに依存するサブネットを宣言します。

```json
{
  "resources": [
    {
      "key": "aws/ec2/vpc",
      "provider": "aws",
      "address": "ec2.vpcs",
      "identity": "line_items.VpcId",
      "addressed_by": "VpcId",
      "write_once": {
        "TagSpecification.1.ResourceType": "vpc",
        "TagSpecification.1.Tag.1.Key": "resource-key"
      },
      "desired": {
        "CidrBlock": "10.42.0.0/16",
        "TagSpecification.1.Tag.1.Value": {"from": "self", "attribute": "key"}
      }
    },
    {
      "key": "aws/ec2/subnet",
      "provider": "aws",
      "address": "ec2.subnets",
      "identity": "line_items.SubnetId",
      "addressed_by": "SubnetId",
      "write_once": {
        "TagSpecification.1.ResourceType": "subnet",
        "TagSpecification.1.Tag.1.Key": "resource-key",
        "TagSpecification.1.Tag.1.Value": {"from": "self", "attribute": "key"}
      },
      "desired": {"CidrBlock": "10.42.1.0/24"},
      "inbound": [{"from": "aws/ec2/vpc", "as": "VpcId"}]
    }
  ]
}
```

| フィールド | 意味 |
|--|--|
| `key` | コレクション内で一意のリソースキー。 |
| `provider`, `address` | プロバイダーと、リソースの作成に使用する `service.resource`。 |
| `identity` | リソースの ID を保持するレスポンスフィールド。 |
| `addressed_by` | 読み取り、更新、削除の際にその ID を受け取るリクエストパラメーター。 |
| `write_once` | リソースの作成時にのみ送信されるリクエスト入力。 |
| `desired` | 収束のたびに維持されるプロパティ。値には、`{"from": "self", "attribute": "key"}` などの型付きバインディング、入力、環境の値、またはほかのリソースの属性を指定できます。 |
| `inbound` | 依存関係。`[{"from": "<key>", "as": "<parameter>"}]` は、リソース `<key>` の ID を `<parameter>` として渡し、作成と破棄の際のリソースの順序を決定します。 |

<br/>

廃止された `params` フィールドと `correlationParam` フィールドは拒否されます。完全な形式は [omnisdk](https://github.com/stackql-labs/omnisdk) で定義されています。

## 収束 {#converge}

仕様ファイル、コレクション名、実行スコープを指定して `stackql_preview.iac.run` に `INSERT` すると、コレクションが収束します。

```sql
INSERT INTO stackql_preview.iac.run (resources_file, collection, state, region)
VALUES ('/path/to/resources.json', 'my-collection', 'demo', 'ap-southeast-2')
RETURNING *;
```

結果の行には、`key`（`<collection>/<resource_key>`）、`status`、`identity` が含まれます。同じ文をもう一度実行すると、べき等性を確認できます。ID は変わってはならず、何も重複してはいけません。変更が不要だったリソースについても `status = 'applied'` が報告されます。収束には常に最新の望ましい状態のドキュメントを使用してください。古いドキュメントを再適用することは変更にあたり、古いドキュメントで宣言されていないフィールドの削除を要求する場合があります。

### ブループリント {#blueprints}

ブループリントは、少数の入力から仕様をレンダリングします。`aws_vpc_subnet` は、VPC とその中のサブネットです。`region`、`vpc_cidr`、`subnet_cidr` は必須で、`vpc_tags` と `subnet_tags` は JSON オブジェクトです。CIDR ブロックは変更できないため、CIDR ブロックを変更しようとすると、リソースを置き換えるのではなく拒否されます。また、タグは作成時に適用され、収束の対象にはなりません。

```sql
INSERT INTO stackql_preview.iac.run (blueprint, collection, region, vpc_cidr, subnet_cidr)
VALUES ('aws_vpc_subnet', 'my-vpc', 'ap-southeast-2', '10.42.0.0/16', '10.42.1.0/24')
RETURNING *;
```

入力が不足している場合は、何かが送信される前に失敗します。たとえば `omnisdk: vpc_cidr is required` となります。

## プレビューと適用 {#preview-and-apply}

インラインの仕様を指定して `stackql_preview.iac.plan` に `SELECT` を実行すると、何も変更せずに収束をプレビューします。

```sql
SELECT resource_key, action, reason, depends_on, change_set
FROM stackql_preview.iac.plan
WHERE collection = 'my-collection' AND resources = '<inline JSON specification>';
```

`action` は `create`、`update`、`replace`、`no-op`、`unknown`（たとえば、まだ作成されていないリソースに依存するリソースについて報告されます）のいずれかです。`depends_on` は JSON 配列です。すべての行に同じ `change_set` が含まれ、同じリレーションへの `INSERT` でこれを適用します。

```sql
INSERT INTO stackql_preview.iac.plan (collection, change_set)
VALUES ('my-collection', '<change_set>')
RETURNING status;
```

- プレビューと同じ `collection`、`state`、スコープ列、入力を使用してください。
- 適用時には、コレクションのリースのもとでプランが再確認されます。プレビュー以降に状態が変化していた場合、適用は古いものとして拒否されます。その場合はもう一度プレビューしてください。
- 変更セットは SQL の文字列リテラル内の JSON であるため、その中のすべての `'` とすべての `\` を二重にする必要があります。

## 破棄 {#destroy}

収束時と同じコレクション、ステート、スコープを指定して `stackql_preview.iac.run` から `DELETE` すると、依存するリソースから順にコレクションが破棄されます。

```sql
DELETE FROM stackql_preview.iac.run
WHERE collection = 'my-collection' AND state = 'demo' AND region = 'ap-southeast-2'
RETURNING *;
```

結果の行には、`key`、`status`、およびリソースが破棄されなかった場合は `reason` が含まれます。`status = 'outstanding'` の行は、そのリソースが残っていることを意味し、文は `IaC operation did not complete successfully for key <key> (status outstanding); inspect the journal` で失敗します。

`keys` を追加すると、指定したリソースのみが破棄されます。選択が空の場合はエラーになり、保持されるリソースが依存しているリソースは削除されません。

```sql
DELETE FROM stackql_preview.iac.run
WHERE collection = 'my-collection' AND state = 'demo' AND region = 'ap-southeast-2'
  AND keys = '["aws/ec2/subnet"]'
RETURNING *;
```

部分的な破棄を行ったあとは、再び収束させる前に、削除したリソースの宣言を仕様から取り除いてください。[プルーニング](#pruning-omitted-resources)を使用しない場合、リソースを省略してもそのリソースは削除されず、その宣言を再適用するとリソースが再作成されます。

## 省略されたリソースのプルーニング {#pruning-omitted-resources}

`v1.2.1028` 以降では、収束によって、仕様で宣言されなくなったものを削除することもできます。完全な望ましい状態を `prune = 1` とともに渡します。省略された各リソースの ID は台帳から得られます。StackQL は、まず保持されるリソースを収束させ、次に省略されたリソースを依存するリソースから順に削除します。

```sql
INSERT INTO stackql_preview.iac.run (resources_file, collection, state, region, prune)
VALUES ('/path/to/smaller-collection.json', 'my-collection', 'demo', 'ap-southeast-2', 1)
RETURNING *;
```

削除の内容を先に確認するには、プレビューに `prune = 1` を追加します。省略された各リソースは `action = 'delete'` と `reason = 'Omitted from desired state'` で返されます。返される変更セットにはプルーニングが含まれるため、`INSERT INTO stackql_preview.iac.plan` で適用すると、プレビューした内容だけが削除されます。

```sql
SELECT resource_key, action, reason, change_set
FROM stackql_preview.iac.plan
WHERE collection = 'my-collection' AND resources = '<inline JSON specification>' AND prune = 1;
```

次の場合、プルーニングは何かが変更される前に拒否されます。

- 仕様が空の場合：`omnisdk: pruning requires a nonempty desired state; use Destroy to remove the whole collection`。コレクション全体を削除するには [`DELETE FROM stackql_preview.iac.run`](#destroy) を使用してください。
- 省略されたリソースの確定した ID が台帳にない場合（たとえば、中断された実行のあと）：`omnisdk: cannot prune <key> without a confirmed identity`。先に[復旧](#recovery)で解決してください。
- 保持されるリソースが、省略されたリソースに依存している場合：`omnisdk: cannot prune <key>: retained resource <key> depends on it`。

`prune` が受け付けるのは `0` または `1` のみで、それ以外の値は `IaC prune must be 0 or 1` で失敗します。仕様にないリソースを残すには、`prune` を省略してください。

## 台帳とステートの場所 {#ledger-and-state-location}

ステートルートは `<approot>/iac` です。アプリケーションルートのデフォルトは、StackQL プロセスの作業ディレクトリ配下の `.stackql`（または [`--approot`](/command-line-usage/global-flags) の値）です。`--preview` の `iacStateRoot` でこれを上書きできます。台帳は `<root>/ledger/<collection>/` に、実行ジャーナルは `<root>/journal/` に保持されます。`state = 'demo'` を指定すると、それぞれ `<root>/demo/ledger/<collection>/` と `<root>/demo/journal/` に移動します。`state` の値は、ルート内の相対名である必要があります。[アクセス管理](/command-line-usage/access-management)が有効な場合、ルートは呼び出し元の `tenant` 属性またはプリンシパル ID によってさらに分割されます。ファイルパス（`resources_file`、`inputs_file`、`@file` オーバーレイ）は StackQL プロセスのファイルシステムを指します。MCP サーバーや PostgreSQL ワイヤプロトコルサーバーの場合、これはサーバーのホストです。

次のクエリは、コレクション内のすべてのリソースの ID とフェーズを読み取ります。

```sql
SELECT resource_key, identity, phase, version
FROM stackql_preview.iac.ledger
WHERE collection = 'my-collection' AND state = 'demo';
```

台帳の列は、`address`、`addressed_by`、`collection`、`depends_on`、`identity`、`key`、`phase`（`live` または `pending`）、`provider`、`resource_key`、`version` です。`pending` の行の `identity` は以前にコミットされた ID であり、保留中の操作が実行されたことの証拠ではありません。

1 つのデプロイのすべての実行で、`collection`、`state`、スコープ列、ステートルート、および[ドキュメントオーバーレイ](#provider-overlays)を同じに保ってください。台帳の場所が異なると、リソースが重複して作成される可能性があります。エラーを回避するために台帳やジャーナルを削除、移動、編集しないでください。また、エラーを回避するために新しいコレクション名に切り替えないでください。まず、返された行とジャーナルを確認してください。

## 復旧 {#recovery}

中断または失敗した操作によって、台帳エントリが `pending` のまま残ることがあります。たとえば、結果が不明な作成や、プロバイダーが完了しなかった削除です。エントリが保留中の間、破棄は `<key> has unresolved intent; recover its outcome before destroying this collection` で失敗し、そのキーを含むプレビューは `<key> has unresolved intent; recover it before planning` で失敗します。自動的に再実行されるものはありません。

1. エントリを読み取り、その `version` を控えます。

   ```sql
   SELECT resource_key, identity, phase, version
   FROM stackql_preview.iac.ledger
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet';
   ```

2. プロバイダー上で実際の結果を確認し、操作がもう実行中でないことを確かめます。存在だけでなく、完了と準備状態を検証してください。タグは証拠になりません。

3. 手順 1 のバージョン（デプロイでステートを使用している場合は `state` も）を指定して結果を記録します。`absent` は、未解決の最初の作成をクリアします。

   ```sql
   UPDATE stackql_preview.iac.recover SET outcome = 'absent'
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet' AND version = '1'
   RETURNING *;
   ```

   `applied` は、完了した操作を検証済みの ID とともに記録します。

   ```sql
   UPDATE stackql_preview.iac.recover SET outcome = 'applied', identity = 'subnet-0123456789abcdef0'
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet' AND version = '3'
   RETURNING *;
   ```

4. 同じコレクション、ステート、入力、仕様を指定して、元の収束をもう一度実行します。

`absent` は、エントリが以前の ID も依存するリソースもない最初の作成である場合を除き、拒否されます。`applied` には `identity` が必要で、以前の ID を置き換えることはできません。結果の行には、`key`、`identity`、`status`（`recovered_absent` または `recovered_applied`）が含まれます。古いバージョンは拒否されます（`ledger: version conflict: recovery observed 2, current 1`）。保留中でないエントリも同様に拒否されます（`<collection>/<key> is not pending`）。各復旧では、永続的なアサーションがジャーナルに書き込まれます。

## プロバイダーオーバーレイ {#provider-overlays}

公開されているプロバイダーにない更新ルートなど、プロバイダードキュメントの変更が必要なデプロイでは、収束させる前に [`SET "$.document_merge"`](/getting-started/provider-sessions#document-merge) を使って、セッションから見たプロバイダードキュメントにオーバーレイを適用できます。

```sql
SET "$.document_merge" = '@/absolute/path/merge.json';

INSERT INTO stackql_preview.iac.run (collection, region, resources_file, inputs_file)
VALUES ('my-collection', 'ap-southeast-2', '/path/to/resources.json', '/path/to/inputs.json')
RETURNING *;

UNSET "$.document_merge";
```

オーバーレイはセッションスコープであるため、シェルを開き直した場合は、デプロイを続行する前にもう一度 `SET` を実行する必要があります。

## MCP サーバー経由での使用 {#through-the-mcp-server}

プレビュー版のオプトインを指定して [MCP サーバー](/command-line-usage/mcp)を起動します。たとえば `stackql mcp --mcp.server.type=stdio --preview '{"unstable":true}'` です。[`run_select_query`](/mcp/run_select_query) は `plan` と `ledger` に対する `SELECT`、`SHOW`、`DESCRIBE` を実行し、[`run_mutation_query`](/mcp/run_mutation_query) は `INSERT`、`DELETE`、`UPDATE` の各文を実行します。ツールの呼び出しはそれぞれ新しいセッションになるため、`SET "$.document_merge" = ...;` とそれを必要とする文は、同じ `sql` バッチに入れてください。各呼び出しの扱いはサーバーモードによって決まります。

| 文 | クラス | `read_only` | `safe`（デフォルト） | `delete_safe` | `full_access` |
|--|--|--|--|--|--|
| `plan` または `ledger` に対する `SELECT`、`SHOW`、`DESCRIBE` | `select` | 許可 | 許可 | 許可 | 許可 |
| `run` または `plan` への `INSERT INTO`、`recover` の `UPDATE` | `mutation_create` | 拒否 | 承認が必要 | 許可 | 許可 |
| `run` からの `DELETE FROM`、`prune` 列を含む `run` への `INSERT INTO`（`v1.2.1028` 以降） | `mutation_delete` | 拒否 | 承認が必要 | 承認が必要 | 許可 |
| `SET` または `UNSET` を含むバッチ | `unknown` | 拒否 | 承認が必要 | 承認が必要 | 許可 |

<br/>

収束と破棄には、サーバーの `request_timeout` より長い時間がかかることがあります。サーバーで[タスク拡張機能](/command-line-usage/mcp#tasks)が有効になっていて、クライアントがそれを宣言している場合、`stackql_preview.iac.run` に対する単一の `INSERT` または `DELETE`、あるいは `stackql_preview.iac.plan` に対する `INSERT` は、独自のタイムアウト（デフォルトは 30 分）を持つタスクとして実行されます。`SET` も含むバッチは同期的に実行されます。タイムアウトした収束や破棄は、すでにリソースを変更している可能性があるため、再試行する前に台帳を読み取ってください。[スキル拡張機能](/command-line-usage/mcp#skills)が有効な場合、サーバーはこれらの文をエージェントに説明する `stackql-iac` スキルも提供します。

## 権限 {#permissions}

[アクセス管理](/command-line-usage/access-management)が有効な場合、リソースが必要とするプロバイダー操作と認証情報の付与に加えて、収束には `host/sql/insert` と `host/iac/run`、破棄には `host/sql/delete` と `host/iac/destroy`、復旧には `host/sql/update` と `host/iac/recover` に対する `execute` が必要です。`prune = 1` を指定した収束、およびプルーニングを含む変更セットを適用する `plan` への `INSERT` には、`host/iac/destroy` に対する `execute` も必要です。

## トラブルシューティング {#troubleshooting}

- `'state' must name a directory inside the iac state root`：`..` を含まない相対名を使用してください。
- `ledger accepts collection, state and optional resource_key predicates`：台帳の読み取りから `region` やその他のスコープ列を削除してください。
- 破棄時の認証情報エラー：`--auth` の設定は、収束またはプレビューの最初のリソースのプロバイダーにのみ渡されます。破棄と、2 番目以降のプロバイダーは、プロバイダードキュメント自体の設定と環境変数から認証情報を解決します。
- リソースが補償済みで未完了のものがないと報告した失敗した実行は、台帳にそれらのキーのトゥームストーンを残します。再び収束させる前に、古いリソースがプロバイダー上から削除されていることを確認してください。
