---
title: 登录与身份联合
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - 身份验证
  - oauth
  - aws iam identity center
  - sso
  - 工作负载身份联合
  - github actions oidc
description: "使用 AUTH LOGIN（OAuth 授权代码、AWS IAM Identity Center）以交互方式登录 StackQL Provider，或通过工作负载身份联合将 CI 和 Kubernetes 的工作负载身份令牌交换为云凭据。"
image: "/img/stackql-featured-image.png"
---

另请参阅：  
[[` AUTH `]](/language-spec/auth) [[ 使用 Provider ]](/getting-started/using-a-provider) [[ Provider 会话 ]](/getting-started/provider-sessions)

大多数 Provider 通过环境变量或密钥文件进行身份验证，如[使用 Provider](/getting-started/using-a-provider) 中所述。从 `v1.2.1025` 起，StackQL 还支持两种身份验证方式，它们都不需要在运行 StackQL 的计算机上保存长期机密：

- **交互式登录**，适用于在终端前操作的人员：[`AUTH LOGIN`](/language-spec/auth) 会针对向已登录用户授予访问权限的 API 运行 OAuth 2.0 授权代码流，或者在不使用 AWS CLI 的情况下执行 AWS IAM Identity Center（SSO）设备登录。
- **工作负载身份联合**，适用于 CI 作业和 Kubernetes Pod：当请求需要凭据时，平台颁发给工作负载的身份令牌会被交换为短期云凭据。

两者都在 [`--auth`](/command-line-usage/global-flags) JSON 对象中该 Provider 的条目里配置。

## OAuth 登录 {#oauth-sign-in}

当 API 向已登录用户授予访问权限时，使用此流程。在该 API 的授权服务器上注册一个公共 OAuth 客户端，启用使用 S256 PKCE 的授权代码授予，并注册确切的回调地址 `http://127.0.0.1:8765/callback`。请求该 API 所需的作用域，包括授权服务器在颁发刷新令牌之前要求的任何作用域。

1. 将端点和客户端 ID 放入环境变量：

   ```bash
   export STACKQL_OAUTH_AUTHORIZE_URL='https://issuer.example/authorize'
   export STACKQL_OAUTH_TOKEN_URL='https://issuer.example/token'
   export STACKQL_OAUTH_CLIENT_ID='your-client-id'
   ```

2. 在你将要登录的终端中启动 StackQL，将 `myprovider` 替换为已安装的 Provider，将 `read` 替换为该 API 所需的作用域：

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

3. 运行 `AUTH LOGIN`。StackQL 会输出要打开的地址，并最多等待 3 分钟以接收回调：

   ```sql
   AUTH LOGIN myprovider INTERACTIVE;
   ```

   ```
   Open this URL to sign in: https://issuer.example/authorize?client_id=your-client-id&code_challenge=...&code_challenge_method=S256&redirect_uri=http%3A%2F%2F127.0.0.1%3A8765%2Fcallback&response_type=code&scope=read&state=...
   ```

   在同一台计算机上的浏览器中打开该地址并登录。StackQL 收到授权代码后，浏览器会显示 `Callback received. Return to StackQL for the sign-in result.`。

4. 在同一会话中对该 Provider 运行查询。需要时，StackQL 会在查询之前刷新访问令牌。

一个查询从开始到结束都使用同一个访问令牌。如果令牌在查询期间过期且无法刷新，请重新登录并重新运行该查询。令牌仍然有效时，没有可以强制刷新的命令；如需重新登录，请先运行 `AUTH REVOKE myprovider;`，再运行 `AUTH LOGIN myprovider INTERACTIVE;`（授权服务器可能会复用浏览器的会话）。

| 字段 | 说明 |
|--|--|
| `type` | `interactive`. |
| `authorization_url`、`authorization_url_env_var` | 授权端点，或保存该端点的环境变量的名称。此流程需要二者之一。 |
| `token_url`、`token_url_env_var` | 令牌端点，或保存该端点的环境变量的名称。 |
| `client_id`、`client_id_env_var` | 客户端 ID，或保存该 ID 的环境变量的名称。 |
| `client_secret_env_var` | 对于机密客户端，保存其机密的环境变量的名称。 |
| `redirect_uri`、`redirect_uri_env_var` | 回调地址，默认为 `http://127.0.0.1:8765/callback`。它必须使用 `http`、环回 IP 地址（`127.0.0.1` 或 `::1`，而不是名称 `localhost`）、显式端口和路径，并且必须与在授权服务器上注册的地址一致。其他任何地址都会失败并报错 `OAuth redirect URI must be an HTTP loopback address with an explicit port and callback path`。 |
| `scopes`、`scopes_env_var` | 要请求的作用域，或保存作用域的环境变量的名称。 |

<br/>

登录由会话保存在内存中，并随进程结束而结束。

## AWS IAM Identity Center {#aws-iam-identity-center}

StackQL 自行执行 IAM Identity Center 设备登录，并使用分配给已登录用户的权限集角色的临时凭据对 AWS 请求进行签名。不需要 AWS CLI。你需要一个权限集，允许在目标账号中运行你要执行的查询，例如下面的查询需要 `ec2:DescribeVpcs`。

1. 在 `~/.aws/config` 或 `AWS_CONFIG_FILE` 指定的文件中配置一个命名配置文件，填入 AWS 管理员提供的账号、权限集角色、门户 URL 和 Identity Center 区域：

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

   该配置文件必须引用一个 `[sso-session ...]` 节。在配置文件本身中设置 `sso_start_url` 的配置文件（旧版形式）会失败并报错 `auth: AWS profile "engineering" uses legacy inline SSO; configure sso_session and a matching [sso-session ...] section`。

2. 启动 StackQL 时在 `aws_profile` 中指定该配置文件（未指定时，由 `AWS_PROFILE` 选择配置文件）。为此命令清除 AWS 密钥变量后，凭据就由该配置文件提供；所用的配置文件在共享凭据文件中不应有静态密钥，也不应有 `credential_process`：

   ```bash
   env -u AWS_ACCESS_KEY_ID -u AWS_SECRET_ACCESS_KEY -u AWS_SESSION_TOKEN \
     stackql shell --auth='{"aws":{"type":"aws_identity_center","aws_profile":"engineering"}}'
   ```

3. 在同一个 shell 中登录：

   ```sql
   AUTH LOGIN aws INTERACTIVE;
   ```

   ```
   Open this URL to sign in: https://device.sso.us-east-1.amazonaws.com/
   Enter code: ABCD-EFGH
   ```

   打开该地址，输入代码并批准请求。在 `aws` 条目中添加 `"open_browser": true`，可让 StackQL 同时打开默认浏览器；它仍会输出地址和代码，如果无法启动浏览器，它会给出提示，并留待你手动打开该地址。

4. 使用该角色的凭据进行查询。查询的区域与 `sso_region` 无关：

   ```sql
   SELECT vpc_id, cidr_block
   FROM aws.ec2.vpcs
   WHERE region = 'ap-southeast-2';
   ```

登录之前的查询会失败并报错 `AWS IAM Identity Center sign-in required; run AUTH LOGIN aws INTERACTIVE with the selected SSO profile`，而不会启动登录。

StackQL 将登录保存在应用程序根目录（[`--approot`](/command-line-usage/global-flags)，默认为工作目录下的 `.stackql`）下的 `aws-sso` 目录中。之后使用相同应用程序根目录和 AWS 配置的 StackQL 进程会复用该登录，并根据需要续订角色凭据、刷新 Identity Center 令牌，直到该令牌无法再刷新为止。应将应用程序根目录放在私有的本地文件系统上。

引用同一 `sso_session` 的其他配置文件可以在同一会话中选择，而无需重新登录：

```sql
SET "$.auth.aws.aws_profile" = 'another-profile';
```

引用不同 `sso_session` 的配置文件需要单独执行 `AUTH LOGIN`。`AUTH REVOKE aws;` 会删除已保存的登录；之后的下一个查询会返回要求登录的错误，而下一次登录可能会复用浏览器的 AWS 会话。

## 工作负载身份联合 {#workload-federation}

CI 系统或 Kubernetes 集群会向工作负载颁发 OpenID Connect 身份令牌。在 Provider 的 `--auth` 条目中添加 `federation` 对象后，StackQL 会获取该令牌，并将其交换为目标云的短期凭据：担任的 AWS 角色、Google Cloud 访问令牌或 Microsoft Entra 访问令牌。该条目中不需要 `type`。在云中配置对该令牌颁发者的信任，并将其限制为该工作负载的主题和受众。

| 字段 | 适用于 | 说明 |
|--|--|--|
| `source` | 每个条目 | 身份令牌的来源：`github`、`gitlab`、`bitbucket`、`kubernetes` 或 `keycloak`。 |
| `target` | 每个条目 | `aws`、`gcp` 或 `entra`。`aws` 仅适用于使用 AWS SigV4 对请求签名的 Provider，并且这些 Provider 只接受 `aws`。 |
| `audience` | `github` | 必需。向 GitHub 请求的受众，例如 `sts.amazonaws.com`。 |
| `token_env_var` | `gitlab`、`bitbucket` | 保存令牌的环境变量。对于 `gitlab` 为必需；对于 `bitbucket`，默认为 `BITBUCKET_STEP_OIDC_TOKEN`。 |
| `token_file`、`token_file_env_var` | `kubernetes` | 投射的令牌文件，或保存其路径的环境变量的名称。每次需要新的交换时都会读取该文件。 |
| `issuer_token_url`、`issuer_client_id_env_var`、`issuer_client_secret_env_var`、`issuer_scope` | `keycloak` | 用于在颁发者处执行客户端凭据授予的令牌端点和客户端凭据（通过环境变量名称提供）。 |
| `role_arn`、`role_arn_env_var`、`region`、`session_name` | `target` `aws` | 要担任的角色（或保存其 ARN 的变量）、AWS STS 区域和角色会话名称（默认为 `omnisdk`）。 |
| `google_audience`、`google_service_account` | `target` `gcp` | 工作负载身份池提供方的完整资源名称（必需），以及可选的要模拟的服务账号。 |
| `exchange_url` | 任意 `target` | 替换默认的令牌交换端点。 |

<br/>

对于 `target` `entra`，Provider 条目还需要应用注册的 `client_id` 或 `client_id_env_var`，以及 `tenant` 或 `tenant_env_var`（除非设置了 `exchange_url`）。请求的作用域默认为：`gcp` 使用 `https://www.googleapis.com/auth/cloud-platform`，`entra` 使用 `https://management.azure.com/.default`；Provider 条目中的 `scopes` 会替换该默认值。

### GitHub Actions {#github-actions}

为作业授予 `id-token: write`，并在云中配置对 `https://token.actions.githubusercontent.com` 的信任，将主题限制为你的仓库以及分支或部署环境。StackQL 从运行器请求令牌。以下作业使用担任的 AWS 角色列出 S3 存储桶：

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

在运行器之外运行，或者没有 `id-token: write` 时，查询会在发送任何云请求之前失败。

### GitLab CI {#gitlab-ci}

GitLab 会将令牌写入 `id_tokens` 下指定的变量，并带有云所期望的受众。对于 Microsoft Entra，受众为 `api://AzureADTokenExchange`，并且应用注册需要为该项目配置联合凭据：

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

在步骤上设置 `oidc: true`，在 AWS IAM 中注册该工作区的颁发者和受众，并允许该步骤的主题担任该角色。Bitbucket 将令牌放在 `BITBUCKET_STEP_OIDC_TOKEN` 中，这也是此来源的默认值：

```json
{"aws": {"federation": {"source": "bitbucket", "target": "aws", "role_arn_env_var": "STACKQL_AWS_ROLE_ARN", "region": "us-east-1"}}}
```

### Kubernetes {#kubernetes}

在使用专用服务账号的 Pod 中运行 StackQL，并挂载投射的服务账号令牌。AWS 角色的信任策略必须接受该集群的颁发者、受众 `sts.amazonaws.com` 和主题 `system:serviceaccount:<namespace>:<service-account>`。投射令牌时使用该受众：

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

将该卷挂载到 StackQL 容器中的 `/var/run/federation`，并将来源指向该文件：

```json
{"aws": {"federation": {"source": "kubernetes", "token_file": "/var/run/federation/token", "target": "aws", "role_arn_env_var": "STACKQL_AWS_ROLE_ARN", "region": "us-east-1"}}}
```

### Keycloak {#keycloak}

Keycloak 等颁发者可以通过客户端凭据授予提供令牌。在 realm 中创建一个启用了客户端身份验证和服务账号角色的 OpenID Connect 客户端，并添加受众映射器，使其访问令牌带有云所信任的受众。对于 Google Cloud，为该 realm 创建一个 OIDC 工作负载身份池提供方，并向映射后的主体授予对其所读取资源的访问权限。将客户端 ID 和机密分别放在 `KEYCLOAK_CLIENT_ID` 和 `KEYCLOAK_CLIENT_SECRET` 中时：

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

之后，像 `SELECT name FROM google.storage.buckets WHERE project = 'my-project';` 这样的查询就会使用交换得到的令牌运行。添加 `google_service_account` 可模拟服务账号，而不是直接使用联合主体。
