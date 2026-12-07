---
title: AUTH
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - auth login
  - auth revoke
  - oauth
  - aws iam identity center
  - sso
description: "StackQL の AUTH：AUTH LOGIN ... INTERACTIVE で現在のセッションのプロバイダーにサインインし、AUTH REVOKE でサインインを終了します。"
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

現在のセッションでプロバイダーにサインインするか、サインインを終了します。対話型サインインは StackQL `v1.2.1028` 以降で利用できます。

関連項目：  
[[ サインインとフェデレーション ]](/getting-started/sign-in-and-federation) [[ プロバイダーの使用 ]](/getting-started/using-a-provider) [[` SET `]](/language-spec/set)

* * *

## 構文 {#syntax}

*authStatement::=*

<RailroadDiagram
type="auth"
/>

&nbsp;  
&nbsp;  

```sql
AUTH LOGIN <provider> [ INTERACTIVE ];
AUTH REVOKE <provider>;
```

__*provider*__  
クエリで使用するプロバイダー名（たとえば `aws`）です。必須です。

__*INTERACTIVE*__  
プロバイダーの [`--auth`](/command-line-usage/global-flags) エントリで構成されたサインインフローを開始し、開くアドレス（デバイスフローの場合は入力するコードも）を診断ストリームに出力して、サインインが完了するまで待機します：

| プロバイダーの `--auth` エントリ | フロー |
|--|--|
| 認可 URL を指定した `"type": "interactive"` | PKCE を使用する OAuth 2.0 認可コードフロー。ローカルマシンのループバックアドレスへのコールバックで完了します。[OAuth サインイン](/getting-started/sign-in-and-federation#oauth-sign-in)を参照してください。 |
| `"type": "aws_identity_center"` | AWS IAM Identity Center のデバイス認可。任意のブラウザーで完了します。[AWS IAM Identity Center](/getting-started/sign-in-and-federation#aws-iam-identity-center) を参照してください。 |

<br/>

そのようなエントリがないプロバイダーに対する `AUTH LOGIN <provider> INTERACTIVE` は、`auth: unknown type "interactive"` で失敗します。`INTERACTIVE` を指定しない場合も、`aws_identity_center` エントリに対しては `AUTH LOGIN <provider>` がデバイスログインを開始します。OAuth エントリやキーベースの認証情報の場合はサインインを開始せず、プロバイダーに構成された認証情報を読み込めることだけを確認します。

`AUTH REVOKE <provider>` は、セッションが保持している OAuth サインインを終了し、AWS IAM Identity Center の場合は保存されたログイン情報を削除します。そのため、次のクエリには新たな `AUTH LOGIN` が必要です。環境変数やキーファイルから取得した認証情報は取り消されません。サービスアカウントの場合、この文は `service account credentials cannot be revoked through AUTH REVOKE` で失敗します。

どちらの文も、対話型シェルと `stackql exec` で実行できます。サインインはセッションに属します。OAuth サインインはプロセスが終了するまで有効で、AWS IAM Identity Center のログイン情報は、後続のプロセスのためにアプリケーションルート配下にも保存されます。[アクセス管理](/command-line-usage/access-management)が有効な場合、`AUTH LOGIN` と `AUTH REVOKE` は拒否されます。代わりに、ホストの構成を通じてプロバイダーの認証情報をプロビジョニングしてください。

* * *

## 例 {#examples}

### AWS IAM Identity Center にサインインする {#sign-in-to-aws-iam-identity-center}

シェルは、`sso_session` を使用する AWS プロファイルを指定した `aws_identity_center` エントリを使って起動します。`AUTH LOGIN` は確認用のアドレスとコードを出力します。ブラウザーで承認すると、同じシェルでのクエリはロールの一時的な認証情報で署名されます：

```bash
env -u AWS_ACCESS_KEY_ID -u AWS_SECRET_ACCESS_KEY -u AWS_SESSION_TOKEN \
  stackql shell --auth='{"aws":{"type":"aws_identity_center","aws_profile":"engineering"}}'
```

```sql
AUTH LOGIN aws INTERACTIVE;

SELECT vpc_id, cidr_block
FROM aws.ec2.vpcs
WHERE region = 'ap-southeast-2';
```

ログイン前のクエリは `AWS IAM Identity Center sign-in required; run AUTH LOGIN aws INTERACTIVE with the selected SSO profile` で失敗します。

### サインインを終了する {#end-a-sign-in}

`AUTH REVOKE` を実行すると保存された AWS のログイン情報が削除されるため、`AUTH LOGIN` を再度実行するまで、以降のクエリはサインインが必要であることを示すエラーで失敗します：

```sql
AUTH REVOKE aws;
```
