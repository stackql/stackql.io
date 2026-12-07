---
title: 로그인 및 페더레이션
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - 인증
  - oauth
  - aws iam identity center
  - sso
  - 워크로드 ID 페더레이션
  - github actions oidc
description: "AUTH LOGIN(OAuth 권한 부여 코드, AWS IAM Identity Center)으로 StackQL 프로바이더에 대화형으로 로그인하거나, 워크로드 페더레이션으로 CI 및 Kubernetes 워크로드 ID 토큰을 클라우드 자격 증명으로 교환합니다."
image: "/img/stackql-featured-image.png"
---

참고 항목:  
[[` AUTH `]](/language-spec/auth) [[ 프로바이더 사용 ]](/getting-started/using-a-provider) [[ 프로바이더 세션 ]](/getting-started/provider-sessions)

대부분의 프로바이더는 [프로바이더 사용](/getting-started/using-a-provider)에서 설명한 대로 환경 변수나 키 파일로 인증합니다.  `v1.2.1028`부터 StackQL은 StackQL을 실행하는 머신에 수명이 긴 시크릿을 두지 않아도 되는 두 가지 인증 방법도 지원합니다.

- **대화형 로그인**: 터미널에서 작업하는 사용자를 위한 방법입니다. [`AUTH LOGIN`](/language-spec/auth) 문은 로그인한 사용자에게 액세스 권한을 부여하는 API에 대해 OAuth 2.0 권한 부여 코드 흐름을 실행하거나, AWS CLI 없이 AWS IAM Identity Center(SSO) 디바이스 로그인을 실행합니다.
- **워크로드 페더레이션**: CI 작업과 Kubernetes 파드를 위한 방법입니다. 플랫폼이 워크로드에 발급한 ID 토큰을 요청에 필요할 때 수명이 짧은 클라우드 자격 증명으로 교환합니다.

두 방법 모두 [`--auth`](/command-line-usage/global-flags) JSON 객체의 프로바이더 항목에서 구성합니다.

## OAuth 로그인 {#oauth-sign-in}

API가 로그인한 사용자에게 액세스 권한을 부여하는 경우 이 흐름을 사용합니다.  API의 권한 부여 서버에 공용 OAuth 클라이언트를 등록하고, S256 PKCE를 사용하는 권한 부여 코드 부여를 활성화한 다음, `http://127.0.0.1:8765/callback` 콜백 주소를 정확히 그대로 등록하세요.  API에 필요한 범위를 요청하고, 권한 부여 서버가 새로 고침 토큰을 발급하기 전에 요구하는 범위가 있으면 그 범위도 포함하세요.

1. 엔드포인트와 클라이언트 ID를 환경 변수로 설정합니다.

   ```bash
   export STACKQL_OAUTH_AUTHORIZE_URL='https://issuer.example/authorize'
   export STACKQL_OAUTH_TOKEN_URL='https://issuer.example/token'
   export STACKQL_OAUTH_CLIENT_ID='your-client-id'
   ```

2. 로그인할 터미널에서 StackQL을 시작합니다. `myprovider` 값은 설치된 프로바이더로, `read` 값은 API에 필요한 범위로 바꾸세요.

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

3. `AUTH LOGIN` 문을 실행합니다.  StackQL은 열어야 할 주소를 출력하고 콜백을 최대 3분 동안 기다립니다.

   ```sql
   AUTH LOGIN myprovider INTERACTIVE;
   ```

   ```
   Open this URL to sign in: https://issuer.example/authorize?client_id=your-client-id&code_challenge=...&code_challenge_method=S256&redirect_uri=http%3A%2F%2F127.0.0.1%3A8765%2Fcallback&response_type=code&scope=read&state=...
   ```

   같은 머신의 브라우저에서 이 주소를 열고 로그인합니다.  StackQL이 권한 부여 코드를 받으면 브라우저에 `Callback received. Return to StackQL for the sign-in result.` 메시지가 표시됩니다.

4. 같은 세션에서 프로바이더에 대해 쿼리를 실행합니다.  StackQL은 필요한 경우 쿼리 전에 액세스 토큰을 새로 고칩니다.

쿼리는 처음부터 끝까지 하나의 액세스 토큰을 사용합니다.  쿼리 도중 토큰이 만료되고 새로 고칠 수 없으면 다시 로그인한 후 쿼리를 다시 실행하세요.  토큰이 유효한 동안 새로 고침을 강제하는 명령은 없습니다. 다시 로그인하려면 `AUTH REVOKE myprovider;` 문을 실행한 다음 `AUTH LOGIN myprovider INTERACTIVE;` 문을 실행하세요(권한 부여 서버가 브라우저의 세션을 재사용할 수 있습니다).

| 필드 | 설명 |
|--|--|
| `type` | `interactive`. |
| `authorization_url`, `authorization_url_env_var` | 권한 부여 엔드포인트 또는 이를 담은 환경 변수의 이름입니다.  이 흐름에는 둘 중 하나가 필요합니다. |
| `token_url`, `token_url_env_var` | 토큰 엔드포인트 또는 이를 담은 환경 변수의 이름입니다. |
| `client_id`, `client_id_env_var` | 클라이언트 ID 또는 이를 담은 환경 변수의 이름입니다. |
| `client_secret_env_var` | 기밀 클라이언트의 경우 클라이언트 시크릿을 담은 환경 변수의 이름입니다. |
| `redirect_uri`, `redirect_uri_env_var` | 콜백 주소이며, 기본값은 `http://127.0.0.1:8765/callback`입니다.  이 주소는 `http`, 루프백 IP 주소(`localhost`라는 이름이 아닌 `127.0.0.1` 또는 `::1`), 명시적 포트, 경로를 사용해야 하며, 권한 부여 서버에 등록된 주소와 일치해야 합니다.  그렇지 않으면 `OAuth redirect URI must be an HTTP loopback address with an explicit port and callback path` 오류로 실패합니다. |
| `scopes`, `scopes_env_var` | 요청할 범위 또는 이를 담은 환경 변수의 이름입니다. |

<br/>

로그인은 세션이 메모리에 보관하며 프로세스가 종료되면 함께 끝납니다.

## AWS IAM Identity Center {#aws-iam-identity-center}

StackQL은 IAM Identity Center 디바이스 로그인을 직접 실행하고, 로그인한 사용자에게 할당된 권한 세트 역할의 임시 자격 증명으로 AWS 요청에 서명합니다.  AWS CLI는 필요하지 않습니다.  대상 계정에서 실행하려는 쿼리를 허용하는 권한 세트가 필요합니다(예: 아래 쿼리의 경우 `ec2:DescribeVpcs`).

1. AWS 관리자에게 받은 계정, 권한 세트 역할, 포털 URL, Identity Center 리전으로 `~/.aws/config` 파일 또는 `AWS_CONFIG_FILE` 환경 변수가 지정하는 파일에 명명된 프로필을 구성합니다.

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

   프로필은 `[sso-session ...]` 섹션을 참조해야 합니다.  프로필 자체에 `sso_start_url` 설정이 있는 프로필(레거시 형식)은 `auth: AWS profile "engineering" uses legacy inline SSO; configure sso_session and a matching [sso-session ...] section` 오류로 실패합니다.

2. `aws_profile` 필드에 프로필 이름을 지정하여 StackQL을 시작합니다(이 필드가 없으면 `AWS_PROFILE` 환경 변수가 프로필을 선택합니다).  이 명령에 대해 AWS 키 변수를 지우면 프로필이 자격 증명을 제공합니다. 공유 자격 증명 파일에 정적 키가 없고 `credential_process` 설정도 없는 프로필을 사용하세요.

   ```bash
   env -u AWS_ACCESS_KEY_ID -u AWS_SECRET_ACCESS_KEY -u AWS_SESSION_TOKEN \
     stackql shell --auth='{"aws":{"type":"aws_identity_center","aws_profile":"engineering"}}'
   ```

3. 같은 셸에서 로그인합니다.

   ```sql
   AUTH LOGIN aws INTERACTIVE;
   ```

   ```
   Open this URL to sign in: https://device.sso.us-east-1.amazonaws.com/
   Enter code: ABCD-EFGH
   ```

   주소를 열고 코드를 입력한 다음 요청을 승인합니다.  StackQL이 기본 브라우저도 열도록 하려면 `aws` 항목에 `"open_browser": true` 설정을 추가하세요. 이 경우에도 주소와 코드는 출력되며, 브라우저를 시작할 수 없으면 StackQL이 그 사실을 알리고 주소는 직접 열도록 남겨 둡니다.

4. 역할의 자격 증명으로 쿼리합니다.  쿼리 리전은 `sso_region` 설정과 관계가 없습니다.

   ```sql
   SELECT vpc_id, cidr_block
   FROM aws.ec2.vpcs
   WHERE region = 'ap-southeast-2';
   ```

로그인 전에 실행한 쿼리는 로그인을 시작하지 않고 `AWS IAM Identity Center sign-in required; run AUTH LOGIN aws INTERACTIVE with the selected SSO profile` 오류로 실패합니다.

StackQL은 로그인을 애플리케이션 루트([`--approot`](/command-line-usage/global-flags) 플래그, 기본값은 작업 디렉터리의 `.stackql` 디렉터리) 아래의 `aws-sso` 디렉터리에 저장합니다.  같은 애플리케이션 루트와 AWS 구성을 사용하는 이후의 StackQL 프로세스는 토큰을 더 이상 새로 고칠 수 없을 때까지 이 로그인을 재사용하며, 필요에 따라 역할 자격 증명을 갱신하고 Identity Center 토큰을 새로 고칩니다.  애플리케이션 루트는 비공개 로컬 파일 시스템에 두세요.

같은 `sso_session` 값을 참조하는 다른 프로필은 다시 로그인하지 않고 같은 세션에서 선택할 수 있습니다.

```sql
SET "$.auth.aws.aws_profile" = 'another-profile';
```

다른 `sso_session` 값을 참조하는 프로필에는 별도의 `AUTH LOGIN` 문이 필요합니다.  `AUTH REVOKE aws;` 문은 저장된 로그인을 삭제합니다. 그러면 다음 쿼리는 로그인 필요 오류를 반환하며, 다음 로그인에서는 브라우저의 AWS 세션이 재사용될 수 있습니다.

## 워크로드 페더레이션 {#workload-federation}

CI 시스템이나 Kubernetes 클러스터는 워크로드에 OpenID Connect ID 토큰을 발급합니다.  프로바이더의 `--auth` 항목에 `federation` 객체가 있으면 StackQL은 이 토큰을 가져와 대상 클라우드의 수명이 짧은 자격 증명, 즉 수임한 AWS 역할, Google Cloud 액세스 토큰 또는 Microsoft Entra 액세스 토큰으로 교환합니다.  항목에 `type` 필드는 필요하지 않습니다.  토큰의 발급자를 신뢰하되 워크로드의 주체와 대상으로 제한하도록 클라우드를 구성하세요.

| 필드 | 적용 대상 | 설명 |
|--|--|--|
| `source` | 모든 항목 | ID 토큰의 출처로, `github`, `gitlab`, `bitbucket`, `kubernetes`, `keycloak` 중 하나입니다. |
| `target` | 모든 항목 | `aws`, `gcp` 또는 `entra`입니다.  `aws` 값은 AWS SigV4로 요청에 서명하는 프로바이더에서만 작동하며, 이러한 프로바이더는 `aws` 값만 허용합니다. |
| `audience` | `github` | 필수입니다.  GitHub에 요청할 대상입니다(예: `sts.amazonaws.com`). |
| `token_env_var` | `gitlab`, `bitbucket` | 토큰을 담은 환경 변수입니다.  `gitlab`에는 필수이며, `bitbucket`의 기본값은 `BITBUCKET_STEP_OIDC_TOKEN`입니다. |
| `token_file`, `token_file_env_var` | `kubernetes` | 프로젝티드 토큰 파일 또는 그 경로를 담은 환경 변수의 이름입니다.  새 교환이 필요할 때마다 파일을 읽습니다. |
| `issuer_token_url`, `issuer_client_id_env_var`, `issuer_client_secret_env_var`, `issuer_scope` | `keycloak` | 발급자에서 클라이언트 자격 증명 부여를 수행하는 데 사용할 토큰 엔드포인트와 클라이언트 자격 증명(환경 변수 이름으로 지정)입니다. |
| `role_arn`, `role_arn_env_var`, `region`, `session_name` | `target` `aws` | 수임할 역할(또는 역할 ARN을 담은 변수), AWS STS 리전, 역할 세션 이름(기본값 `omnisdk`)입니다. |
| `google_audience`, `google_service_account` | `target` `gcp` | 워크로드 ID 풀 공급자의 전체 리소스 이름(필수)과, 선택적으로 가장할 서비스 계정입니다. |
| `exchange_url` | 모든 `target` | 기본 토큰 교환 엔드포인트를 대체합니다. |

<br/>

`target` 값이 `entra`인 경우 프로바이더 항목에는 앱 등록의 `client_id` 또는 `client_id_env_var` 필드도 필요하며, `exchange_url` 필드를 설정하지 않았다면 `tenant` 또는 `tenant_env_var` 필드도 필요합니다.  요청하는 범위의 기본값은 `gcp`의 경우 `https://www.googleapis.com/auth/cloud-platform`, `entra`의 경우 `https://management.azure.com/.default`이며, 프로바이더 항목의 `scopes` 필드가 이를 대체합니다.

### GitHub Actions {#github-actions}

작업에 `id-token: write` 권한을 부여하고, 주체를 리포지토리와 브랜치 또는 배포 환경으로 제한하여 `https://token.actions.githubusercontent.com` 발급자를 신뢰하도록 클라우드를 구성하세요.  StackQL은 실행기에 토큰을 요청합니다.  다음 작업은 수임한 AWS 역할로 S3 버킷을 나열합니다.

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

실행기 외부에서 실행하거나 `id-token: write` 권한이 없으면 클라우드 요청을 보내기 전에 쿼리가 실패합니다.

### GitLab CI {#gitlab-ci}

GitLab은 클라우드가 기대하는 대상으로 토큰을 발급하여 `id_tokens` 아래에 지정한 변수에 기록합니다.  Microsoft Entra의 경우 대상은 `api://AzureADTokenExchange`이며, 앱 등록에 해당 프로젝트에 대한 페더레이션 자격 증명이 필요합니다.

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

단계에 `oidc: true` 설정을 지정하고, 작업 영역의 발급자와 대상을 AWS IAM에 등록한 다음 단계의 주체가 역할을 수임할 수 있도록 허용하세요.  Bitbucket은 토큰을 `BITBUCKET_STEP_OIDC_TOKEN` 변수에 넣으며, 이 변수는 이 소스의 기본값입니다.

```json
{"aws": {"federation": {"source": "bitbucket", "target": "aws", "role_arn_env_var": "STACKQL_AWS_ROLE_ARN", "region": "us-east-1"}}}
```

### Kubernetes {#kubernetes}

전용 서비스 계정이 있는 파드에서 StackQL을 실행하고, 프로젝티드 서비스 계정 토큰을 마운트합니다.  AWS 역할의 신뢰 정책은 클러스터의 발급자, `sts.amazonaws.com` 대상, `system:serviceaccount:<namespace>:<service-account>` 주체를 허용해야 합니다.  토큰은 이 대상으로 프로젝션됩니다.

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

StackQL 컨테이너의 `/var/run/federation` 경로에 볼륨을 마운트하고 소스가 이 파일을 가리키도록 합니다.

```json
{"aws": {"federation": {"source": "kubernetes", "token_file": "/var/run/federation/token", "target": "aws", "role_arn_env_var": "STACKQL_AWS_ROLE_ARN", "region": "us-east-1"}}}
```

### Keycloak {#keycloak}

Keycloak 같은 발급자는 클라이언트 자격 증명 부여를 통해 토큰을 제공할 수 있습니다.  렐름에서 클라이언트 인증과 서비스 계정 역할을 활성화한 OpenID Connect 클라이언트를 만들고, 액세스 토큰에 클라우드가 신뢰하는 대상이 포함되도록 대상 매퍼를 추가합니다.  Google Cloud의 경우 렐름에 대한 OIDC 워크로드 ID 풀 공급자를 만들고, 매핑된 보안 주체에 읽을 리소스에 대한 액세스 권한을 부여합니다.  클라이언트 ID와 시크릿이 `KEYCLOAK_CLIENT_ID` 및 `KEYCLOAK_CLIENT_SECRET` 환경 변수에 있는 경우의 구성은 다음과 같습니다.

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

그러면 `SELECT name FROM google.storage.buckets WHERE project = 'my-project';` 같은 쿼리가 교환된 토큰으로 실행됩니다.  페더레이션된 보안 주체를 직접 사용하는 대신 서비스 계정을 가장하려면 `google_service_account` 필드를 추가하세요.
