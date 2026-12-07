---
title: サインインとフェデレーション
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - 認証
  - oauth
  - aws iam identity center
  - sso
  - ワークロード ID フェデレーション
  - github actions oidc
description: "AUTH LOGIN（OAuth 認可コード、AWS IAM Identity Center）で StackQL のプロバイダーに対話的にサインインするか、ワークロードフェデレーションで CI や Kubernetes のワークロードの ID トークンをクラウドの認証情報と交換します。"
image: "/img/stackql-featured-image.png"
---

関連項目：  
[[` AUTH `]](/language-spec/auth) [[ プロバイダーの使用 ]](/getting-started/using-a-provider) [[ プロバイダーセッション ]](/getting-started/provider-sessions)

ほとんどのプロバイダーは、[プロバイダーの使用](/getting-started/using-a-provider)で説明しているように、環境変数またはキーファイルを使って認証します。`v1.2.1025` 以降の StackQL は、StackQL を実行するマシン上に有効期間の長いシークレットを必要としない 2 つの認証方法もサポートしています：

- **対話型サインイン**（ターミナルを操作するユーザー向け）：[`AUTH LOGIN`](/language-spec/auth) は、サインインしたユーザーにアクセスを許可する API に対しては OAuth 2.0 認可コードフローを実行し、AWS IAM Identity Center（SSO）に対しては AWS CLI を使わずにデバイスログインを実行します。
- **ワークロードフェデレーション**（CI ジョブと Kubernetes の Pod 向け）：プラットフォームがワークロードに発行する ID トークンを、リクエストで必要になった時点で、有効期間の短いクラウドの認証情報と交換します。

どちらも、[`--auth`](/command-line-usage/global-flags) JSON オブジェクト内のプロバイダーのエントリで構成します。

## OAuth サインイン {#oauth-sign-in}

このフローは、API がサインインしたユーザーにアクセスを許可する場合に使用します。API の認可サーバーにパブリック OAuth クライアントを登録し、S256 PKCE を使用する認可コードグラントを有効にして、コールバックアドレス `http://127.0.0.1:8765/callback` をそのとおりに登録します。API が必要とするスコープを要求してください。認可サーバーがリフレッシュトークンの発行に必要とするスコープも含めます。

1. エンドポイントとクライアント ID を環境変数に設定します：

   ```bash
   export STACKQL_OAUTH_AUTHORIZE_URL='https://issuer.example/authorize'
   export STACKQL_OAUTH_TOKEN_URL='https://issuer.example/token'
   export STACKQL_OAUTH_CLIENT_ID='your-client-id'
   ```

2. サインインに使用するターミナルで StackQL を起動します。`myprovider` はインストール済みのプロバイダーに、`read` は API が必要とするスコープに置き換えてください：

   ```bash
   stackql shell --auth='{
     "myprovider": {
       "type": "interactive",
       "authorization_url_env_var": "STACKQL_OAUTH_AUTHORIZE_URL",
       "token_url_env_var": "STACKQL_OAUTH_TOKEN_URL",
       "client_id_env_var": "STACKQL_OAUTH_CLIENT_ID",
       "redirect_uri": "http://127.0.0.1:8765/callback",
       "scopes": ["read"]
     }
   }'
   ```

3. `AUTH LOGIN` を実行します。StackQL は開くアドレスを出力し、コールバックを最大 3 分間待機します：

   ```sql
   AUTH LOGIN myprovider INTERACTIVE;
   ```

   ```
   Open this URL to sign in: https://issuer.example/authorize?client_id=your-client-id&code_challenge=...&code_challenge_method=S256&redirect_uri=http%3A%2F%2F127.0.0.1%3A8765%2Fcallback&response_type=code&scope=read&state=...
   ```

   同じマシンのブラウザーでこのアドレスを開き、サインインします。StackQL が認可コードを受け取ると、ブラウザーに `Callback received. Return to StackQL for the sign-in result.` と表示されます。

4. 同じセッションでプロバイダーに対してクエリを実行します。StackQL は、必要に応じてクエリの前にアクセストークンを更新します。

1 つのクエリでは、開始から終了まで 1 つのアクセストークンを使用します。クエリの実行中にトークンの有効期限が切れ、更新もできない場合は、もう一度サインインしてクエリを再実行してください。トークンが有効な間に更新を強制するコマンドはありません。もう一度サインインするには、`AUTH REVOKE myprovider;` を実行してから `AUTH LOGIN myprovider INTERACTIVE;` を実行します（認可サーバーがブラウザーのセッションを再利用する場合があります）。

| フィールド | 説明 |
|--|--|
| `type` | `interactive`. |
| `authorization_url`, `authorization_url_env_var` | 認可エンドポイント、またはそれを保持する環境変数の名前。このフローでは、どちらか一方が必須です。 |
| `token_url`, `token_url_env_var` | トークンエンドポイント、またはそれを保持する環境変数の名前。 |
| `client_id`, `client_id_env_var` | クライアント ID、またはそれを保持する環境変数の名前。 |
| `client_secret_env_var` | 機密クライアントの場合に、そのシークレットを保持する環境変数の名前。 |
| `redirect_uri`, `redirect_uri_env_var` | コールバックアドレス。デフォルトは `http://127.0.0.1:8765/callback` です。`http`、ループバック IP アドレス（名前の `localhost` ではなく `127.0.0.1` または `::1`）、明示的なポート、パスを使用し、認可サーバーに登録したアドレスと一致している必要があります。それ以外は `OAuth redirect URI must be an HTTP loopback address with an explicit port and callback path` で失敗します。 |
| `scopes`, `scopes_env_var` | 要求するスコープ、またはそれを保持する環境変数の名前。 |

<br/>

サインインはセッションによってメモリ内に保持され、プロセスの終了とともに終了します。

## AWS IAM Identity Center {#aws-iam-identity-center}

StackQL は IAM Identity Center のデバイスログインを自ら実行し、サインインしたユーザーに割り当てられた許可セットのロールの一時的な認証情報で AWS リクエストに署名します。AWS CLI は必要ありません。対象のアカウントで実行するクエリを許可する許可セットが必要です。たとえば、以下のクエリには `ec2:DescribeVpcs` が必要です。

1. `~/.aws/config`、または `AWS_CONFIG_FILE` で指定したファイルに、AWS 管理者から提供されたアカウント、許可セットのロール、ポータル URL、Identity Center のリージョンを使って名前付きプロファイルを構成します：

   ```ini
   [profile engineering]
   sso_session = company
   sso_account_id = 123456789012
   sso_role_name = ReadOnlyAccess
   [sso-session company]
   sso_start_url = https://example.awsapps.com/start
   sso_region = us-east-1
   sso_registration_scopes = sso:account:access
   ```

   プロファイルは `[sso-session ...]` セクションを参照する必要があります。プロファイル自体に `sso_start_url` を持つプロファイル（レガシー形式）は、`auth: AWS profile "engineering" uses legacy inline SSO; configure sso_session and a matching [sso-session ...] section` で失敗します。

2. `aws_profile` にプロファイルを指定して StackQL を起動します（指定しない場合は `AWS_PROFILE` でプロファイルが選択されます）。このコマンドで AWS のキーの変数をクリアすると、プロファイルが認証情報を提供します。共有認証情報ファイルに静的なキーがなく、`credential_process` もないプロファイルを使用してください：

   ```bash
   env -u AWS_ACCESS_KEY_ID -u AWS_SECRET_ACCESS_KEY -u AWS_SESSION_TOKEN \
     stackql shell --auth='{"aws":{"type":"aws_identity_center","aws_profile":"engineering"}}'
   ```

3. 同じシェルからサインインします：

   ```sql
   AUTH LOGIN aws INTERACTIVE;
   ```

   ```
   Open this URL to sign in: https://device.sso.us-east-1.amazonaws.com/
   Enter code: ABCD-EFGH
   ```

   アドレスを開き、コードを入力してリクエストを承認します。`aws` エントリに `"open_browser": true` を追加すると、StackQL はデフォルトのブラウザーも開きます。その場合もアドレスとコードは出力されます。ブラウザーを起動できない場合はその旨を表示し、アドレスは手動で開けるように残します。

4. ロールの認証情報でクエリを実行します。クエリのリージョンは `sso_region` とは関係ありません：

   ```sql
   SELECT vpc_id, cidr_block
   FROM aws.ec2.vpcs
   WHERE region = 'ap-southeast-2';
   ```

ログイン前のクエリは、ログインを開始せずに `AWS IAM Identity Center sign-in required; run AUTH LOGIN aws INTERACTIVE with the selected SSO profile` で失敗します。

StackQL は、ログイン情報をアプリケーションルート（[`--approot`](/command-line-usage/global-flags)、デフォルトは作業ディレクトリ内の `.stackql`）配下の `aws-sso` ディレクトリに保存します。同じアプリケーションルートと AWS 構成を使用する後続の StackQL プロセスは、トークンを更新できなくなるまでこのログイン情報を再利用し、必要に応じてロールの認証情報を再取得し、Identity Center のトークンを更新します。アプリケーションルートは、ほかのユーザーと共有しないローカルのファイルシステムに置いてください。

同じ `sso_session` を参照する別のプロファイルは、もう一度サインインせずに同じセッションで選択できます：

```sql
SET "$.auth.aws.aws_profile" = 'another-profile';
```

別の `sso_session` を参照するプロファイルには、個別の `AUTH LOGIN` が必要です。`AUTH REVOKE aws;` は保存されたログイン情報を削除します。その後、次のクエリはサインインが必要であることを示すエラーを返し、次のログインではブラウザーの AWS セッションが再利用される場合があります。

## ワークロードフェデレーション {#workload-federation}

CI システムや Kubernetes クラスターは、ワークロードに OpenID Connect の ID トークンを発行します。プロバイダーの `--auth` エントリに `federation` オブジェクトがあると、StackQL はそのトークンを取得し、対象クラウドの有効期間の短い認証情報と交換します。この認証情報は、引き受けた AWS ロール、Google Cloud のアクセストークン、または Microsoft Entra のアクセストークンです。エントリに `type` は必要ありません。クラウド側では、トークンの発行者を信頼し、ワークロードのサブジェクトとオーディエンスに制限するように構成してください。

| フィールド | 使用対象 | 説明 |
|--|--|--|
| `source` | すべてのエントリ | ID トークンの取得元。`github`、`gitlab`、`bitbucket`、`kubernetes`、`keycloak` のいずれか。 |
| `target` | すべてのエントリ | `aws`、`gcp`、`entra` のいずれか。`aws` は AWS SigV4 でリクエストに署名するプロバイダーでのみ機能し、それらのプロバイダーは `aws` のみを受け付けます。 |
| `audience` | `github` | 必須。GitHub に要求するオーディエンス。たとえば `sts.amazonaws.com`。 |
| `token_env_var` | `gitlab`、`bitbucket` | トークンを保持する環境変数。`gitlab` では必須です。`bitbucket` のデフォルトは `BITBUCKET_STEP_OIDC_TOKEN` です。 |
| `token_file`, `token_file_env_var` | `kubernetes` | 投影されたトークンファイル、またはそのパスを保持する環境変数の名前。新たな交換が必要になるたびにファイルが読み取られます。 |
| `issuer_token_url`, `issuer_client_id_env_var`, `issuer_client_secret_env_var`, `issuer_scope` | `keycloak` | 発行者でのクライアント認証情報グラントに使用するトークンエンドポイントとクライアントの認証情報（環境変数名で指定）。 |
| `role_arn`, `role_arn_env_var`, `region`, `session_name` | `target` が `aws` | 引き受けるロール（またはその ARN を保持する変数）、AWS STS のリージョン、ロールセッション名（デフォルトは `omnisdk`）。 |
| `google_audience`, `google_service_account` | `target` が `gcp` | Workload Identity プールプロバイダーの完全なリソース名（必須）、および必要に応じて、権限を借用するサービスアカウント。 |
| `exchange_url` | 任意の `target` | デフォルトのトークン交換エンドポイントを置き換えます。 |

<br/>

`target` が `entra` の場合、プロバイダーのエントリには、アプリの登録の `client_id` または `client_id_env_var` も必要です。また、`exchange_url` を設定しない限り、`tenant` または `tenant_env_var` も必要です。要求するスコープのデフォルトは、`gcp` では `https://www.googleapis.com/auth/cloud-platform`、`entra` では `https://management.azure.com/.default` です。プロバイダーのエントリの `scopes` でこれを置き換えられます。

### GitHub Actions {#github-actions}

ジョブに `id-token: write` を付与し、クラウド側で `https://token.actions.githubusercontent.com` を信頼するように構成して、サブジェクトをリポジトリとブランチ、またはデプロイ環境に制限します。StackQL はランナーにトークンを要求します。次のジョブは、引き受けた AWS ロールで S3 バケットを一覧表示します：

```yaml
jobs:
  inventory:
    runs-on: ubuntu-latest
    permissions:
      id-token: write
      contents: read
    env:
      STACKQL_AWS_ROLE_ARN: arn:aws:iam::123456789012:role/stackql-read-only
    steps:
      - uses: stackql/setup-stackql@v2
      - run: |
          stackql exec --output csv --auth='{"aws":{"federation":{
            "source": "github",
            "audience": "sts.amazonaws.com",
            "target": "aws",
            "role_arn_env_var": "STACKQL_AWS_ROLE_ARN",
            "region": "us-east-1"
          }}}' "SELECT name FROM aws.s3.buckets WHERE region = 'us-east-1'"
```

ランナーの外で実行した場合や `id-token: write` がない場合、クエリはクラウドへのリクエストが送信される前に失敗します。

### GitLab CI {#gitlab-ci}

GitLab は、クラウドが想定するオーディエンスを持つトークンを、`id_tokens` の下に指定した名前の変数に書き込みます。Microsoft Entra の場合、オーディエンスは `api://AzureADTokenExchange` で、アプリの登録にはプロジェクト用のフェデレーション認証情報が必要です：

```yaml
inventory:
  id_tokens:
    AZURE_FEDERATION_TOKEN:
      aud: api://AzureADTokenExchange
  script:
    - >
      stackql exec --output csv --auth='{"azure":{
        "client_id_env_var": "AZURE_CLIENT_ID",
        "tenant_env_var": "AZURE_TENANT_ID",
        "federation": {"source": "gitlab", "target": "entra", "token_env_var": "AZURE_FEDERATION_TOKEN"}
      }}' "SELECT name, location FROM azure.resource.resource_groups WHERE subscription_id = '00000000-0000-0000-0000-000000000000'"
```

### Bitbucket Pipelines {#bitbucket-pipelines}

ステップに `oidc: true` を設定し、ワークスペースの発行者とオーディエンスを AWS IAM に登録して、ステップのサブジェクトがロールを引き受けられるようにします。Bitbucket はトークンを `BITBUCKET_STEP_OIDC_TOKEN` に格納します。これはこのソースのデフォルトです：

```json
{"aws": {"federation": {"source": "bitbucket", "target": "aws", "role_arn_env_var": "STACKQL_AWS_ROLE_ARN", "region": "us-east-1"}}}
```

### Kubernetes {#kubernetes}

専用のサービスアカウントを持つ Pod で StackQL を実行し、投影されたサービスアカウントトークンをマウントします。AWS ロールの信頼ポリシーは、クラスターの発行者、オーディエンス `sts.amazonaws.com`、サブジェクト `system:serviceaccount:<namespace>:<service-account>` を受け入れる必要があります。トークンは、そのオーディエンスを指定して投影します：

```yaml
volumes:
  - name: federation
    projected:
      sources:
        - serviceAccountToken:
            audience: sts.amazonaws.com
            expirationSeconds: 3600
            path: token
```

StackQL コンテナーの `/var/run/federation` にボリュームをマウントし、ソースでそのファイルを指定します：

```json
{"aws": {"federation": {"source": "kubernetes", "token_file": "/var/run/federation/token", "target": "aws", "role_arn_env_var": "STACKQL_AWS_ROLE_ARN", "region": "us-east-1"}}}
```

### Keycloak {#keycloak}

Keycloak などの発行者は、クライアント認証情報グラントを通じてトークンを提供できます。レルムで、クライアント認証とサービスアカウントロールを有効にした OpenID Connect クライアントを作成し、アクセストークンにクラウドが信頼するオーディエンスが含まれるようにオーディエンスマッパーを追加します。Google Cloud の場合は、レルム用の OIDC Workload Identity プールプロバイダーを作成し、マッピングされたプリンシパルに、読み取るリソースへのアクセス権を付与します。クライアント ID とシークレットを `KEYCLOAK_CLIENT_ID` と `KEYCLOAK_CLIENT_SECRET` に設定した場合の例です：

```json
{
  "google": {
    "federation": {
      "source": "keycloak",
      "target": "gcp",
      "issuer_token_url": "https://keycloak.example/realms/demo/protocol/openid-connect/token",
      "issuer_client_id_env_var": "KEYCLOAK_CLIENT_ID",
      "issuer_client_secret_env_var": "KEYCLOAK_CLIENT_SECRET",
      "google_audience": "//iam.googleapis.com/projects/123456789/locations/global/workloadIdentityPools/demo/providers/keycloak"
    }
  }
}
```

これで、`SELECT name FROM google.storage.buckets WHERE project = 'my-project';` などのクエリは、交換されたトークンで実行されます。フェデレーションプリンシパルを直接使用する代わりにサービスアカウントの権限を借用するには、`google_service_account` を追加します。
