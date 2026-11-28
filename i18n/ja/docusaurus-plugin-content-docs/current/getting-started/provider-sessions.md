---
title: プロバイダーセッションとシークレット
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - プロバイダーセッション
  - マルチアカウント
  - 認証情報
  - シークレット
  - キーチェーン
description: "StackQL のプロバイダーセッション：独自の認証情報、テナンシー、パラメーターのデフォルト値を持つエイリアスのバインド、セッション単位の認証情報の上書き、メモリまたは OS ストアでのシークレット保持。"
image: "/img/stackql-featured-image.png"
---

関連項目：  
[[` SET `]](/language-spec/set) [[` UNSET `]](/language-spec/unset) [[ セッション変数 ]](/getting-started/session-variables) [[ グローバルフラグ ]](/command-line-usage/global-flags)

セッションでは、独自の認証情報、テナンシーラベル、パラメーターのデフォルト値、リクエストの同時実行数の上限を持つエイリアスとして、プロバイダーをバインドできます。これにより、同じプロバイダーの複数のアカウントやテナントを、1 つのセッション内で、さらには 1 つの文でクエリできます。認証情報フィールドはセッション単位で上書きすることもできます。シークレットはセッションメモリに保持できるほか、運用者がオプトインした場合はオペレーティングシステムのシークレットストアにも保持できます。`v1.1.959` 以降では、セッションで正規のプロバイダーに対するチューニングとパラメーターのデフォルト値を設定したり、プロバイダードキュメントにパッチをオーバーレイしたりすることもできます。これらはすべて [`SET`](/language-spec/set) と [`UNSET`](/language-spec/unset) で設定します。エイリアス、認証情報の上書き、セッションシークレットは、StackQL `v1.0` 以降で利用できます。セッションの次の[トランザクション](/language-spec/transactions#transaction-configuration)の設定である `$.transaction` も、同じ方法で設定します。

ここで説明する内容はすべて、現在のセッションのスコープに限定されます。`stackql srv` サーバーへの独立した接続同士はバインディングやシークレットを共有せず、MCP リクエストはそれぞれが独立したセッションです。そのため、MCP サーバーを使用する場合は、1 つの文のバッチ内で設定とクエリを行ってください。MCP サーバーはこのようなバッチを `unknown` に分類します。そのため、サーバーが `full_access` モードで実行されていない限り[承認が必要](/command-line-usage/mcp#statement-classification)であり、`read_only` モードでは拒否されます。

## プロバイダーエイリアス {#provider-aliases}

`SET "$.providers.<alias>"` は、エイリアスをプロバイダーにバインドします。値は、文字列に格納された JSON ドキュメントです：

| キー | 必須 | 説明 |
|--|--|--|
| `provider` | はい | エイリアスの解決先となる正規のプロバイダー（たとえば `aws`）。 |
| `tenancy` | はい | アカウント名やテナント名などのグループ化ラベル。StackQL はこれをプロバイダーに照らして検証しません。 |
| `auth` | `auth` または `auth_secret` のいずれか | エイリアス形式の認証ドキュメント。この形式は、プロバイダーの [`--auth`](/command-line-usage/global-flags) オブジェクト内のエントリとは異なります。AWS の場合、キーは `keyIDenvvar` と `credentialsenvvar` ではなく `access_key_id_env_var` と `secret_access_key_env_var` で、エイリアス形式が認識しないキーは `invalid session configuration field or type` で失敗します。エイリアスは、正規のプロバイダーの認証情報を借用しません。 |
| `auth_secret` | `auth` または `auth_secret` のいずれか | 認証ドキュメントを保持する[セッションシークレット](#session-secrets)の名前。 |
| `params` | いいえ | 宣言済みのプロバイダーパラメーター（宣言済みのサーバーパラメーターを含む）のデフォルト値。クエリ内の述語はデフォルト値より優先されます。 |
| `tuning` | いいえ | エイリアスのリクエストに対する `max_concurrent` と `max_per_host` の上限、および `v1.1.959` 以降では `page_limit`、`proxy_port`、`retry_tries`、`retry_rate`（[プロバイダーのデフォルト](#provider-defaults)を参照）。プロバイダーとテナンシーが同じエイリアスはこれらの制御を共有するため、同一のチューニングを宣言する必要があります。 |
<br/>
次の例では、2 つの AWS アカウントを別々のエイリアスでバインドし、それぞれが異なる名前の環境変数からキーを読み取り、1 つの文で両方をクエリします：

```sql
SET "$.providers.production" = '{
  "provider": "aws",
  "tenancy": "production-account",
  "auth": {
    "type": "aws_signing_v4",
    "access_key_id_env_var": "PRODUCTION_AWS_ACCESS_KEY_ID",
    "secret_access_key_env_var": "PRODUCTION_AWS_SECRET_ACCESS_KEY"
  },
  "params": {"region": "ap-southeast-2"},
  "tuning": {"max_concurrent": 4, "max_per_host": 4}
}';

SET "$.providers.development" = '{
  "provider": "aws",
  "tenancy": "development-account",
  "auth": {
    "type": "aws_signing_v4",
    "access_key_id_env_var": "DEVELOPMENT_AWS_ACCESS_KEY_ID",
    "secret_access_key_env_var": "DEVELOPMENT_AWS_SECRET_ACCESS_KEY"
  },
  "params": {"region": "ap-southeast-2"},
  "tuning": {"max_concurrent": 2}
}';

SELECT name, 'production' AS account FROM production.s3.buckets
UNION ALL
SELECT name, 'development' AS account FROM development.s3.buckets;
```

環境変数の参照は、StackQL プロセスの環境から解決されます。セッションローカルな環境はありません。一時的な AWS 認証情報には、セッショントークンのフィールドまたは環境変数の参照も必要です。

エイリアスは、メタデータ文とデータ文ではそのプロバイダーと同じように動作します。`SHOW`、`DESCRIBE`、`SELECT`、`INSERT`、`UPDATE`、`DELETE`、`EXEC` はいずれも、プロバイダー名の代わりにエイリアスを受け付けます。エイリアスは、ネイティブの組み込みリレーションやプレビュー版の IaC リレーションには適用されません。異なるエイリアスを使用する `UNION ALL` の各分岐は、順番に実行されます。

各クエリは、エイリアスの認証情報の独立したスナップショットを取得します。バインディングの変更はそれ以降のクエリに影響し、すでに実行中のクエリには影響しません。`UNSET "$.providers.<alias>"` はバインディングを削除します。

## 認証情報フィールドの上書き {#overriding-credential-fields}

`SET "$.auth.<provider>.<field>"` は、セッション内でプロバイダーの認証コンテキストのフィールドを 1 つ変更します。フィールド名は、プロバイダーの `--auth` エントリのキーです：

```sql
SET "$.auth.github.password_var" = 'GITHUB_TOKEN_READONLY';
SELECT name FROM github.repos.repos WHERE org = 'stackql';
UNSET "$.auth.github.password_var";
```

`SET "$.auth.<provider>"` は、セッション内でプロバイダーの認証ドキュメント全体を `--auth` 形式で置き換えます。たとえば、[引き受けた AWS ロール](/ai/how-tos/authenticate-stackql-to-aws#assume-a-role)に切り替える場合に使用します：

```sql
SET "$.auth.aws" = '{"type": "aws_assume_role", "keyIDenvvar": "AWS_ACCESS_KEY_ID", "credentialsenvvar": "AWS_SECRET_ACCESS_KEY", "aws_role_arn": "arn:aws:iam::123456789012:role/StackQLReadOnly"}';
```

エイリアスと同様に、変更は `SET` の後に開始されたクエリに適用されます。認証が解除されたプロバイダー、または使用可能な `auth` を持たないエイリアスに対するクエリは、リクエストが送信される前に失敗します。

## プロバイダーのデフォルト {#provider-defaults}

`v1.1.959` 以降では、`SET "$.tuning_by_provider.<provider>"` と `SET "$.params_by_provider.<provider>"` を使用すると、エイリアスをバインドせずに、正規のプロバイダーに対するリクエストのチューニングとパラメーターのデフォルト値を、セッションの終わりまで設定できます：

```sql
SET "$.tuning_by_provider.google" = '{"page_limit": 3}';
SET "$.params_by_provider.google" = '{"maxResults": "200"}';
```

| チューニングキー | 説明 |
|--|--|
| `page_limit` | リソースごとに読み取る最大ページ数。`0` は継承された値を使用し、負の値は上限を解除します。 |
| `max_concurrent`, `max_per_host` | リクエストの同時実行数の上限。 |
| `retry_tries`, `retry_rate` | HTTP のリトライ回数とレート。エンジンのグローバルなリトライ設定と同じ意味です。 |
| `proxy_port` | HTTP トランスポートがリクエストに対して選択するプロキシのポートを置き換えます。`0` は継承された値を使用し、`-1` はトランスポート自身のポートに戻します。どのリクエストがプロキシを使用するかは、`NO_PROXY` による除外を含めて、引き続きトランスポートが決定します。`--http.proxy.port` は引き続きレジストリのトランスポートを設定します。 |

<br/>

ページ数の上限は、エイリアスの `tuning.page_limit`、正規のプロバイダーのチューニング、[`--http.response.pageLimit`](/command-line-usage/global-flags) の順に解決されます。`maxResults` クエリパラメーターを宣言している読み取りでは、値はクエリ自体の述語、エイリアスの `params.maxResults`、正規のプロバイダーのパラメーター、`--http.response.maxResults` の順に決まります。`SET` を実行するたびに、そのプロバイダーのオブジェクトが置き換えられます。どちらのパスに対する `UNSET` も、継承されたデフォルトに戻します。`stackql srv` サーバーの新しいクライアントセッションは、サーバーの設定からこれらのデフォルトを継承し、その後の変更はそのセッション内にとどまります。

## ドキュメントのマージ {#document-merge}

`SET "$.document_merge"` は、現在のセッションに限り、プロバイダードキュメントにパッチをオーバーレイします。これにより、以降のドキュメントの記述、ドキュメント駆動のクエリ、[ネイティブ IaC](/getting-started/native-iac) の実行では、レジストリのコピーを変更しないまま、パッチを適用したビューが使用されます。値は `patches` 配列を持つ JSON オブジェクト（各パッチでは、ドキュメント駆動のサービスと、そこにマージするフラグメントを指定します）、または `@` に続けて StackQL ホスト上の JSON ファイルの絶対パスを指定したものです：

```sql
SET "$.document_merge" = '{"patches":[{"service":"stackql_unstable_google.compute","merge":{"components":{"x-stackQL-resources":{"networks":{"methods":{"list":{"response":{"objectKey":"$.items"}}}}}}}}]}';
-- or read the same configuration from a file on the StackQL host
SET "$.document_merge" = '@/absolute/path/merge.json';
UNSET "$.document_merge";
```

- StackQL `v1.1.959` 以降のリリースで利用できます。
- `SET` を実行するたびに、ベースドキュメントに対するパッチセット全体が置き換えられます。そのため、必要なフラグメントをすべて順番に含めてください。失敗した `SET` は以前のビューを維持し、空の `patches` 配列は拒否されます。`UNSET` はベースに戻します。
- マージされたビューは、`patches` の横にある `doc_cache` オブジェクト（`{"patches": [...], "doc_cache": {"dir": "/path/to/cache"}}`）で別のディレクトリを指定しない限り、`<approot>/cache/document-views` に作成されます。`"fresh": true` は拒否されるため、代わりに新しいキャッシュディレクトリを使用してください。読み取り側が使用している間は、キャッシュを利用可能な状態に保ってください。
- ビューを作成すると、ベースドキュメントへのシンボリックリンクが作成されます。Windows では、シンボリックリンクの作成を許可されたプロセス（開発者モードまたは管理者特権のセッション）が必要です。そうでない場合、`SET` は `A required privilege is not held by the client` で失敗します。
- インライン JSON は SQL の文字列エスケープに従います。プログラムや多数の引用符を埋め込むパッチには、`@file` 形式を使用してください。ファイルパスは、リモートの SQL クライアントではなく、StackQL プロセスのファイルシステムを参照します。

## セッションシークレット {#session-secrets}

デフォルトで、すべてのセッションはメモリ専用のシークレットストアを持ち、設定は不要です。`SET "$.secrets.<name>"` はリテラル文字列（通常は JSON 形式の認証ドキュメント）を格納し、プロバイダーエイリアスは `auth_secret` でそれを参照します：

```sql
SET "$.secrets.production" = '{"type":"aws_signing_v4","access_key_id_env_var":"PRODUCTION_AWS_ACCESS_KEY_ID","secret_access_key_env_var":"PRODUCTION_AWS_SECRET_ACCESS_KEY"}';
SET "$.providers.production" = '{"provider":"aws","tenancy":"production-account","auth_secret":"production","params":{"region":"ap-southeast-2"}}';

SELECT name FROM production.s3.buckets;

UNSET "$.secrets.production";
```

シークレットをローテーションすると、それ以降のクエリに影響します。削除すると、それ以降の使用は失敗します。新しいセッションには新しい空のストアが割り当てられ、セッションを終了するとストアは解放されます。`UNSET "$.secret_store"` は現在のストアのバインディングを破棄し、空のセッションメモリで再開します。

通常の認証情報の使用や、変数または設定を格納する `SET` 文は、シークレットを SQL バックエンドに書き込みません。機密データを通常の変数やテーブルに格納する場合は、呼び出し元の責任になります。

## 永続的な OS シークレットストア {#persistent-os-secret-stores}

永続ストレージはデフォルトで無効です。有効にできるのは、運用者が `--allow-persistent-secrets` を指定して StackQL を起動した場合だけで、SQL から許可することはできません。このフラグが設定されている場合、セッションでは次の文で OS ストアを選択します：

```sql
SET "$.secret_store" = '{"backend": "os", "namespace": "stackql/provider-auth"}';
```

ストアは macOS Keychain、Linux Secret Service（セッションサービスが動作している `secret-tool`）、または Windows Credential Manager です。受け付けられるのは `os` バックエンドだけです。フラットファイルのストア、ファイルパス、暗黙的なファイルへのフォールバックは、フラグが設定されていても拒否されます。OS の機能が利用できない場合は、ファイルにフォールバックせずに失敗します。

OS ストアに書き込まれた値は SQL セッションの終了後も残り、`UNSET "$.secrets.<name>"` で明示的に削除します。ストアのバインディングをリセットしても、すでに永続化された値は削除されません。ストアへのアクセスは、StackQL プロセスのオペレーティングシステム上の ID によって制御されます。名前空間はユーザーごとのアクセス制御ではないため、このオプトインをマルチユーザー向けの保管庫として扱わないでください。

## SQL でのシークレット値 {#secret-values-in-sql}

運用者が `--allow-secret-dereference` を指定して StackQL を起動しない限り、シークレット値が SQL 内で参照解決されることはありません。このフラグを指定すると、`"$secrets.production"`、`"$secrets.production.credentials"`、`"$auth.github.password"`、`"$providers.production.auth.credentials"` などの参照が式の中で解決されます：

```sql
SELECT upper("$secrets.production.credentials") AS credential;

/*
-- the same statement in a session started without --allow-secret-dereference
SELECT upper("$secrets.production.credentials") AS credential;
-- FAILS with secret variable dereferencing is disabled
*/
```

コメントアウトされたコピーが示すように、フラグなしで起動した場合、同じ文は何も評価されないうちに拒否されます。このフラグは、明示的に参照解決された値が SQL のステージング、結果、ログ、永続化されたクエリのアーティファクトに入り得ることを了承するものです。通常のプロバイダー認証には、このフラグは必要ありません。

## 権限 {#permissions}

[アクセス管理](/command-line-usage/access-management)が有効な場合、変数とシークレットの読み取りには `session/variables:read` が、`SET` または `UNSET` には `session/config:write` が必要です。解決されたエイリアスは、実行前にその正規のプロバイダーとして認可されます。変数ごと、シークレットごとの所有権と権限の付与は実装されていません。
