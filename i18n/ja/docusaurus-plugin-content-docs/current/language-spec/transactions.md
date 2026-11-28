---
title: トランザクション
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - トランザクション
  - begin
  - commit
  - rollback
  - 補償
description: "StackQL の BEGIN、COMMIT、ROLLBACK：プロバイダーの INSERT 文をグループ化し、ロールバック時にはそれらが作成するリソースを破棄または削除します（永続的なジャーナル、復旧、セッションごとの設定を含む）。"
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

プロバイダーの文をグループ化し、まとめてコミットするか、作成したリソースを削除してロールバックします。StackQL `v1.1.959` 以降で利用できます。

関連項目：  
[[` INSERT `]](/language-spec/insert) [[` SET `]](/language-spec/set) [[ ネイティブ IaC（プレビュー版） ]](/getting-started/native-iac) [[ グローバルフラグ ]](/command-line-usage/global-flags)

* * *

## 構文 {#syntax}

*beginStatement::=*

<RailroadDiagram
type="begin"
/>

*commitStatement::=*

<RailroadDiagram
type="commit"
/>

*rollbackStatement::=*

<RailroadDiagram
type="rollback"
/>

&nbsp;  
&nbsp;  

```sql
{ BEGIN | START TRANSACTION };
COMMIT;
ROLLBACK;
```

クラウド API には独自のトランザクションがないため、StackQL はトランザクションを補償として実装しています。トランザクション内のプロバイダーのミューテーションはすべて永続的なジャーナルに記録され、`ROLLBACK` は、プロバイダーが宣言する逆操作（作成の場合は削除）を呼び出して、実行済みのミューテーションを元に戻します。これはデータベースの分離ではありません。ほかのクライアントには、プロバイダーが変更を適用した時点でその変更が見えます。また、SQL バックエンドに対する分離もエミュレートされません。

`v1.1.959` 以降、すべてのトランザクションはエンジンの `omnisdk` のトランザクションサポートによって実行され、設定は不要です。以前のトランザクションコーディネーターと `--acid` フラグは、このリリースで削除されました。

## 動作 {#behaviour}

デフォルトの遅延モード（`lazy`）では、トランザクション内のミューテーションは送信されずにキューに入れられ、`ROLLBACK` はそのキューを破棄します。そのため、次の文はプロバイダーに何も送信しません。

```sql
BEGIN;
INSERT INTO google.compute.networks (project, data__name, data__autoCreateSubnetworks)
SELECT 'my-project', 'txn-network-01', false;
ROLLBACK;
```

```
transaction begun: Y2JI4I55B3LQLDIFFS2VUCYNT5
mutating statement queued
Rollback OK
```

- `BEGIN` は `transaction begun: <id>` を出力し、キューに入れられたミューテーションは `mutating statement queued` を出力します。`COMMIT` は `transaction committed` を、`ROLLBACK` は `Rollback OK` を出力します。
- コミットできるのは作成のみです。つまり、`inverse` 宣言で削除メソッドと作成されたリソースを識別するレスポンスフィールドを指定しているプロバイダーメソッドを通じた `INSERT` です。`UPDATE`、`DELETE`、`REPLACE` などのミューテーションと、逆操作が宣言されていないメソッドを通じた `INSERT` は、プロバイダーに何かが送信される前に失敗します。失敗するのは、遅延モード（`lazy`）では `COMMIT` 時、即時モード（`eager`）では実行時です。逆操作の宣言は新しい機能で、公開されているプロバイダーメソッドの多くにはまだ宣言がありません。そのため、トランザクションに依存する前にプロバイダーを確認してください。プロバイダーの作成者は、[StackQL プロバイダーの開発](/developers/developing-stackql-providers#transaction-inverses)で説明しているとおりに逆操作を宣言します。
- 遅延モード（`lazy`）では、キューに入れられたミューテーションは `COMMIT` 時に送信されます。読み取り、または `RETURNING` を含む文は、その効果を確認できるように、まずキューに入れられたミューテーションを送信します。即時モード（`eager`）では、各ミューテーションは実行時に送信され、`ROLLBACK` はすでに作成されたリソースを削除します。モードは [`$.transaction`](#transaction-configuration) で設定するか、[`--session`](/command-line-usage/global-flags) フラグの `rollback_type` で設定します（デフォルトの `nop` は `lazy` を選択し、`eager` は `eager` を選択します）。
- トランザクション内では、最初に失敗した文でバッチが終了します。構文エラーやローカルの DDL 文（`CREATE TABLE`、`CREATE VIEW`、`CREATE MATERIALIZED VIEW`）は拒否され、トランザクションが中止されます。その後は `ROLLBACK` するまで `COMMIT` が拒否されます。トランザクションの外では、ローカルの DDL はこれまでどおりに動作します。
- `SET`、`UNSET`、およびプロバイダーの読み取りでも作成でもないその他の文は、トランザクション内では `statement cannot execute inside a provider transaction` で拒否されます。セッションは `BEGIN` の前に構成してください。
- ネストされたトランザクションは拒否されます。また、開いているトランザクションがない状態での `COMMIT` または `ROLLBACK` は、`no active provider transaction` で失敗します。
- トランザクション内の文が失敗すると、`stackql exec` はステータス `1` で終了します。
- 読み取りカーソルは、`COMMIT` または `ROLLBACK` の前に読み切る必要があります。トランザクションを暗黙的に開く PostgreSQL クライアント（SQLAlchemy、psycopg）でローカルの DDL を実行するには、`AUTOCOMMIT` 接続が必要です。

ジャーナルとトランザクションレコードは、`<approot>/iac` 配下の[ネイティブ IaC](/getting-started/native-iac#ledger-and-state-location) のステートとともに保持されます。トランザクションレコードは `ledger/<collection>/.transactions/` に、ジャーナルは `journal/txn-<id>.jsonl` に保持されます。

## トランザクションのステータス {#transaction-status}

`stackql_preview.txn.status` は、開いているトランザクションの `id`、`status`、`version`、`pending` のミューテーション（JSON 配列）を返します。述語は受け付けません。

```sql
BEGIN;
SELECT * FROM stackql_preview.txn.status;
ROLLBACK;
```

```
transaction begun: SHFQN2KCDNFPWNN6XXWPC22KX4
|----------------------------|--------|---------|---------|
|             id             | status | version | pending |
|----------------------------|--------|---------|---------|
| SHFQN2KCDNFPWNN6XXWPC22KX4 | active |       4 | null    |
|----------------------------|--------|---------|---------|
Rollback OK
```

## トランザクションの設定 {#transaction-configuration}

デフォルトでは、トランザクションは IaC ステートルート内のコレクション `sql` を使用します。`SET "$.transaction"` は、セッションの次のトランザクションの設定を置き換えます。値は完全な JSON オブジェクトである必要があり、`collection` が必須で、トランザクションが開いている間は変更できません。

```sql
SET "$.transaction" = '{"collection": "demo", "mode": "lazy"}';
BEGIN;
SELECT * FROM stackql_preview.txn.status;
COMMIT;
```

| キー | 説明 |
|--|--|
| `collection` | 必須。トランザクションがリソースを記録する台帳のコレクション。 |
| `state` | IaC ステートルート配下の省略可能なディレクトリ。ネイティブ IaC と同様です。 |
| `mode` | `lazy` または `eager`。`rollback_type` より優先されます。 |
| `keys`, `targets` | リソースの明示的な指定。`targets` は、リレーションをそのリソースキー、ID フィールド、指定用のパラメーターに対応付けます。たとえば `{"aws.ec2.vpcs": {"key": "vpc", "identity": "VpcId", "addressed_by": "VpcId"}}` です。作成されるリソースの ID を、プロバイダーが宣言した逆操作から導出できない場合にのみ必要です。 |
| `lease_seconds` | コレクションに対して保持されるリース。デフォルトは `300` です。 |
| `timeout_seconds` | 実行の最大有効期間。デフォルトは `900` です。 |
| `resume_id` | 再開する以前のトランザクションの ID。[復旧](#recovery)を参照してください。 |

<br/>

`UNSET "$.transaction"` はデフォルトに戻します。プロバイダーエイリアス（`$.providers`）は、トランザクション内では使用できません。

## 復旧 {#recovery}

トランザクションを開いたまま終了したプロセスは、そのトランザクションをジャーナルに残し、そのリースは `lease_seconds` の経過後に期限切れになります。これを完了するには、再接続し、同じコレクションとステートを `resume_id` とともに設定してから `BEGIN` します。ほかの操作の前にステータスを読み取り、その後 `COMMIT` または `ROLLBACK` します。

```sql
SET "$.transaction" = '{"collection": "demo", "resume_id": "SHFQN2KCDNFPWNN6XXWPC22KX4"}';
BEGIN;
SELECT * FROM stackql_preview.txn.status;
ROLLBACK;
```

先に以前のプロセスを停止するか隔離してください。リースでは、すでに実行中のプロバイダーリクエストを遮断できません。クローズされたトランザクション ID は再開できません。

ミューテーションの結果が不確かな場合は、プロバイダーの状態を検証してから、`stackql_preview.txn.recover` で記録します。その際、ステータスから得たトランザクションの `version`、`key`、`outcome`（`applied` または `absent`）、観測されたリソースの `version`、適用済みの作成の場合は検証済みの `identity` からなる `resources` JSON 配列、および `continue` を渡します。`'true'` は文が完了したことを証明し、`'false'` は後続のロールバックのために文を中止します。復旧はプロバイダーへのリクエストを送信しません。

```sql
SELECT * FROM stackql_preview.txn.recover
WHERE version = '7'
  AND resources = '[{"key": "item", "outcome": "applied", "version": "2", "identity": "id-0123"}]'
  AND continue = 'false';
ROLLBACK;
```

## 権限 {#permissions}

[アクセス管理](/command-line-usage/access-management)が有効な場合、`BEGIN`、`COMMIT`、`ROLLBACK` には `host/sql/begin`、`host/sql/commit`、`host/sql/rollback` に対する `execute` が必要です。また、トランザクション内のすべての操作に所有権と権限のチェックが適用されます。アクセス管理が無効な場合、開いているトランザクションはそのセッションに結び付けられますが、永続的なトランザクション ID によってユーザーの所有権が確立されることはありません。
