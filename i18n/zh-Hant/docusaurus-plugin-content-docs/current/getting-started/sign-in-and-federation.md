---
title: 登入與同盟
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - 驗證
  - oauth
  - aws iam identity center
  - sso
  - 工作負載身分同盟
  - github actions oidc
description: "以 AUTH LOGIN 互動式登入 StackQL Provider（OAuth 授權碼、AWS IAM Identity Center），或以工作負載同盟將 CI 與 Kubernetes 的工作負載身分權杖交換為雲端憑證。"
image: "/img/stackql-featured-image.png"
---

另請參閱：  
[[` AUTH `]](/language-spec/auth) [[ 使用 Provider ]](/getting-started/using-a-provider) [[ Provider 工作階段 ]](/getting-started/provider-sessions)

大多數 Provider 會從環境變數或金鑰檔案進行驗證，如[使用 Provider](/getting-started/using-a-provider) 所述。自 `v1.2.1025` 起，StackQL 也支援兩種不需要在執行它的機器上存放長期祕密的驗證方式：

- **互動式登入**，適用於在終端機前操作的人員：[`AUTH LOGIN`](/language-spec/auth) 會為授予已登入使用者存取權的 API 執行 OAuth 2.0 授權碼流程，或在不使用 AWS CLI 的情況下執行 AWS IAM Identity Center（SSO）裝置登入。
- **工作負載同盟**，適用於 CI 作業與 Kubernetes Pod：平台簽發給工作負載的身分權杖，會在要求需要時交換為短期雲端憑證。

兩者都在 [`--auth`](/command-line-usage/global-flags) JSON 物件中該 Provider 的項目裡設定。

## OAuth 登入 {#oauth-sign-in}

當 API 授予已登入的使用者存取權時，請使用此流程。在 API 的授權伺服器上註冊公用 OAuth 用戶端，啟用搭配 S256 PKCE 的授權碼授與，並註冊確切的回呼位址 `http://127.0.0.1:8765/callback`。請要求 API 所需的範圍，包括授權伺服器在簽發重新整理權杖之前所要求的任何範圍。

1. 將端點與用戶端 ID 放入環境中：

   ```bash
   export STACKQL_OAUTH_AUTHORIZE_URL='https://issuer.example/authorize'
   export STACKQL_OAUTH_TOKEN_URL='https://issuer.example/token'
   export STACKQL_OAUTH_CLIENT_ID='your-client-id'
   ```

2. 在您要登入的終端機中啟動 StackQL，並將 `myprovider` 取代為已安裝的 Provider，將 `read` 取代為 API 所需的範圍：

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

3. 執行 `AUTH LOGIN`。StackQL 會輸出要開啟的位址，並等待回呼最多三分鐘：

   ```sql
   AUTH LOGIN myprovider INTERACTIVE;
   ```

   ```
   Open this URL to sign in: https://issuer.example/authorize?client_id=your-client-id&code_challenge=...&code_challenge_method=S256&redirect_uri=http%3A%2F%2F127.0.0.1%3A8765%2Fcallback&response_type=code&scope=read&state=...
   ```

   在同一部機器上的瀏覽器中開啟該位址並登入。StackQL 取得授權碼後，瀏覽器會顯示 `Callback received. Return to StackQL for the sign-in result.`。

4. 在同一個工作階段中對該 Provider 執行查詢。必要時，StackQL 會在查詢之前重新整理存取權杖。

一個查詢從頭到尾都使用同一個存取權杖。如果權杖在查詢期間到期且無法重新整理，請重新登入並重新執行查詢。沒有命令可以在權杖仍有效時強制重新整理；若要重新登入，請執行 `AUTH REVOKE myprovider;`，然後執行 `AUTH LOGIN myprovider INTERACTIVE;`（授權伺服器可能會重複使用瀏覽器的工作階段）。

| 欄位 | 描述 |
|--|--|
| `type` | `interactive`. |
| `authorization_url`, `authorization_url_env_var` | 授權端點，或保存授權端點的環境變數名稱。此流程必須提供兩者之一。 |
| `token_url`, `token_url_env_var` | 權杖端點，或保存權杖端點的環境變數名稱。 |
| `client_id`, `client_id_env_var` | 用戶端 ID，或保存用戶端 ID 的環境變數名稱。 |
| `client_secret_env_var` | 對於機密用戶端，保存其祕密的環境變數名稱。 |
| `redirect_uri`, `redirect_uri_env_var` | 回呼位址，預設為 `http://127.0.0.1:8765/callback`。它必須使用 `http`、回送 IP 位址（`127.0.0.1` 或 `::1`，而不是名稱 `localhost`）、明確的連接埠與路徑，且必須與在授權伺服器上註冊的位址相符。其他任何位址都會以 `OAuth redirect URI must be an HTTP loopback address with an explicit port and callback path` 失敗。 |
| `scopes`, `scopes_env_var` | 要求的範圍，或保存這些範圍的環境變數名稱。 |

<br/>

登入狀態由工作階段保存在記憶體中，並隨處理程序結束而結束。

## AWS IAM Identity Center {#aws-iam-identity-center}

StackQL 會自行執行 IAM Identity Center 裝置登入，並以指派給已登入使用者之權限集角色的臨時憑證簽署 AWS 要求。不需要 AWS CLI。您需要一個權限集，允許您要在目標帳戶中執行的查詢，例如下方查詢所需的 `ec2:DescribeVpcs`。

1. 在 `~/.aws/config` 或 `AWS_CONFIG_FILE` 指定的檔案中設定具名設定檔，填入 AWS 管理員提供的帳戶、權限集角色、入口網站 URL 與 Identity Center 區域：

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

   設定檔必須參考 `[sso-session ...]` 區段。在設定檔本身包含 `sso_start_url` 的設定檔（舊版形式）會以 `auth: AWS profile "engineering" uses legacy inline SSO; configure sso_session and a matching [sso-session ...] section` 失敗。

2. 以 `aws_profile` 中指定的設定檔啟動 StackQL（若未指定，則由 `AWS_PROFILE` 選取設定檔）。為此命令清除 AWS 金鑰變數，可讓設定檔提供憑證；請使用在共用憑證檔案中沒有靜態金鑰、也沒有 `credential_process` 的設定檔：

   ```bash
   env -u AWS_ACCESS_KEY_ID -u AWS_SECRET_ACCESS_KEY -u AWS_SESSION_TOKEN \
     stackql shell --auth='{"aws":{"type":"aws_identity_center","aws_profile":"engineering"}}'
   ```

3. 從同一個 shell 登入：

   ```sql
   AUTH LOGIN aws INTERACTIVE;
   ```

   ```
   Open this URL to sign in: https://device.sso.us-east-1.amazonaws.com/
   Enter code: ABCD-EFGH
   ```

   開啟該位址，輸入驗證碼並核准要求。在 `aws` 項目中加入 `"open_browser": true`，可讓 StackQL 同時開啟預設瀏覽器；StackQL 仍會輸出位址與驗證碼，若無法啟動瀏覽器，則會說明此情況，並留待您手動開啟位址。

4. 以該角色的憑證進行查詢。查詢的區域與 `sso_region` 無關：

   ```sql
   SELECT vpc_id, cidr_block
   FROM aws.ec2.vpcs
   WHERE region = 'ap-southeast-2';
   ```

登入之前的查詢會以 `AWS IAM Identity Center sign-in required; run AUTH LOGIN aws INTERACTIVE with the selected SSO profile` 失敗，且不會啟動登入。

StackQL 會將登入資訊儲存在應用程式根目錄（[`--approot`](/command-line-usage/global-flags)，預設為工作目錄中的 `.stackql`）下的 `aws-sso` 目錄中。之後使用相同應用程式根目錄與 AWS 設定的 StackQL 處理程序會重複使用該登入，並視需要更新角色憑證及重新整理 Identity Center 權杖，直到權杖無法再重新整理為止。請將應用程式根目錄放在私人的本機檔案系統上。

參考相同 `sso_session` 的其他設定檔，可以在同一個工作階段中選取，而不需要重新登入：

```sql
SET "$.auth.aws.aws_profile" = 'another-profile';
```

參考不同 `sso_session` 的設定檔需要自己的 `AUTH LOGIN`。`AUTH REVOKE aws;` 會刪除已儲存的登入；接下來的查詢會傳回需要登入的錯誤，而下一次登入可能會重複使用瀏覽器的 AWS 工作階段。

## 工作負載同盟 {#workload-federation}

CI 系統或 Kubernetes 叢集會為工作負載簽發 OpenID Connect 身分權杖。當 Provider 的 `--auth` 項目中有 `federation` 物件時，StackQL 會取得該權杖，並將它交換為目標雲端的短期憑證：擔任的 AWS 角色、Google Cloud 存取權杖或 Microsoft Entra 存取權杖。此項目不需要 `type`。請將雲端設定為信任該權杖的簽發者，並限定於工作負載的主旨與受眾。

| 欄位 | 搭配使用 | 描述 |
|--|--|--|
| `source` | 所有項目 | 身分權杖的來源：`github`、`gitlab`、`bitbucket`、`kubernetes` 或 `keycloak`。 |
| `target` | 所有項目 | `aws`、`gcp` 或 `entra`。`aws` 僅適用於以 AWS SigV4 簽署要求的 Provider，而這些 Provider 也只接受 `aws`。 |
| `audience` | `github` | 必要。要向 GitHub 要求的受眾，例如 `sts.amazonaws.com`。 |
| `token_env_var` | `gitlab`, `bitbucket` | 保存權杖的環境變數。`gitlab` 必須提供；`bitbucket` 的預設值為 `BITBUCKET_STEP_OIDC_TOKEN`。 |
| `token_file`, `token_file_env_var` | `kubernetes` | 投射的權杖檔案，或保存其路徑的環境變數名稱。每次需要新的交換時都會讀取該檔案。 |
| `issuer_token_url`, `issuer_client_id_env_var`, `issuer_client_secret_env_var`, `issuer_scope` | `keycloak` | 在簽發者進行用戶端憑證授與時所使用的權杖端點與用戶端憑證（以環境變數名稱指定）。 |
| `role_arn`, `role_arn_env_var`, `region`, `session_name` | `target` `aws` | 要擔任的角色（或保存其 ARN 的變數）、AWS STS 區域，以及角色工作階段名稱（預設為 `omnisdk`）。 |
| `google_audience`, `google_service_account` | `target` `gcp` | 工作負載身分集區提供者的完整資源名稱（必要），以及要模擬的服務帳戶（選用）。 |
| `exchange_url` | 任何 `target` | 取代預設的權杖交換端點。 |

<br/>

對於 `target` `entra`，Provider 項目還需要應用程式註冊的 `client_id` 或 `client_id_env_var`，以及 `tenant` 或 `tenant_env_var`（除非已設定 `exchange_url`）。要求的範圍預設為：`gcp` 為 `https://www.googleapis.com/auth/cloud-platform`，`entra` 為 `https://management.azure.com/.default`；Provider 項目中的 `scopes` 會取代此預設值。

### GitHub Actions {#github-actions}

為作業授予 `id-token: write`，並將雲端設定為信任 `https://token.actions.githubusercontent.com`，且主旨限定於您的存放庫與分支或部署環境。StackQL 會向執行器要求權杖。此作業以擔任的 AWS 角色列出 S3 儲存貯體：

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

在執行器之外，或沒有 `id-token: write` 時，查詢會在傳送任何雲端要求之前失敗。

### GitLab CI {#gitlab-ci}

GitLab 會將權杖寫入 `id_tokens` 下所指定的變數，並帶有雲端預期的受眾。對於 Microsoft Entra，該受眾為 `api://AzureADTokenExchange`，且應用程式註冊需要該專案的同盟憑證：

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

在步驟上設定 `oidc: true`，在 AWS IAM 中註冊工作區的簽發者與受眾，並允許該步驟的主旨擔任角色。Bitbucket 會將權杖放在 `BITBUCKET_STEP_OIDC_TOKEN` 中，這也是此來源的預設值：

```json
{"aws": {"federation": {"source": "bitbucket", "target": "aws", "role_arn_env_var": "STACKQL_AWS_ROLE_ARN", "region": "us-east-1"}}}
```

### Kubernetes {#kubernetes}

在使用專用服務帳戶的 Pod 中執行 StackQL，並掛接投射的服務帳戶權杖。AWS 角色的信任政策必須接受叢集的簽發者、受眾 `sts.amazonaws.com` 與主旨 `system:serviceaccount:<namespace>:<service-account>`。權杖會以該受眾投射：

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

將磁碟區掛接在 StackQL 容器中的 `/var/run/federation`，並將來源指向該檔案：

```json
{"aws": {"federation": {"source": "kubernetes", "token_file": "/var/run/federation/token", "target": "aws", "role_arn_env_var": "STACKQL_AWS_ROLE_ARN", "region": "us-east-1"}}}
```

### Keycloak {#keycloak}

Keycloak 等簽發者可以透過用戶端憑證授與提供權杖。在領域中建立已啟用用戶端驗證與服務帳戶角色的 OpenID Connect 用戶端，並新增受眾對應器，使其存取權杖帶有雲端所信任的受眾。對於 Google Cloud，請為該領域建立 OIDC 工作負載身分集區提供者，並授予對應的主體存取其所讀取資源的權限。用戶端 ID 與祕密分別放在 `KEYCLOAK_CLIENT_ID` 與 `KEYCLOAK_CLIENT_SECRET` 中時：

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

接著，`SELECT name FROM google.storage.buckets WHERE project = 'my-project';` 等查詢會以交換後的權杖執行。加入 `google_service_account` 即可模擬服務帳戶，而不直接使用同盟主體。
