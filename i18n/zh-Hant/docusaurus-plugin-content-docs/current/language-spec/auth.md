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
description: "StackQL 中的 AUTH：以 AUTH LOGIN ... INTERACTIVE 為目前工作階段登入 Provider，並以 AUTH REVOKE 結束登入。"
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

為目前工作階段登入 Provider，或結束登入。StackQL `v1.2.1028` 及更新的發行版本提供互動式登入。

另請參閱：  
[[ 登入與同盟 ]](/getting-started/sign-in-and-federation) [[ 使用 Provider ]](/getting-started/using-a-provider) [[` SET `]](/language-spec/set)

* * *

## 語法 {#syntax}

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
查詢中所使用的 Provider 名稱，例如 `aws`。必要。

__*INTERACTIVE*__  
啟動該 Provider 的 [`--auth`](/command-line-usage/global-flags) 項目所設定的登入流程，在診斷串流上輸出要開啟的位址（若為裝置流程，還會輸出要輸入的驗證碼），並等待登入完成：

| Provider 的 `--auth` 項目 | 流程 |
|--|--|
| 包含授權 URL 的 `"type": "interactive"` | 搭配 PKCE 的 OAuth 2.0 授權碼流程，透過對本機回送位址的回呼完成。請參閱 [OAuth 登入](/getting-started/sign-in-and-federation#oauth-sign-in)。 |
| `"type": "aws_identity_center"` | AWS IAM Identity Center 裝置授權，可在任何瀏覽器中完成。請參閱 [AWS IAM Identity Center](/getting-started/sign-in-and-federation#aws-iam-identity-center)。 |

<br/>

對沒有此類項目的 Provider 執行 `AUTH LOGIN <provider> INTERACTIVE`，會以 `auth: unknown type "interactive"` 失敗。不加 `INTERACTIVE` 時，`AUTH LOGIN <provider>` 仍會為 `aws_identity_center` 項目啟動裝置登入；對於 OAuth 項目或以金鑰為基礎的憑證，則不會啟動任何登入，只會檢查是否能載入該 Provider 所設定的憑證。

`AUTH REVOKE <provider>` 會結束工作階段所保存的 OAuth 登入；對於 AWS IAM Identity Center，則會刪除已儲存的登入，因此下一個查詢需要重新執行 `AUTH LOGIN`。來自環境變數或金鑰檔案的憑證不會被撤銷：對於服務帳戶，此陳述式會以 `service account credentials cannot be revoked through AUTH REVOKE` 失敗。

這兩個陳述式都可以在互動式 shell 和 `stackql exec` 中執行。登入屬於工作階段：OAuth 登入會持續到處理程序結束，而 AWS IAM Identity Center 登入還會儲存在應用程式根目錄下，供之後的處理程序使用。啟用[存取管理](/command-line-usage/access-management)時，`AUTH LOGIN` 和 `AUTH REVOKE` 會遭到拒絕；請改為透過主機設定佈建 Provider 憑證。

* * *

## 範例 {#examples}

### 登入 AWS IAM Identity Center {#sign-in-to-aws-iam-identity-center}

以 `aws_identity_center` 項目啟動 shell，該項目指定使用 `sso_session` 的 AWS 設定檔。`AUTH LOGIN` 會輸出驗證位址與驗證碼；在瀏覽器中核准後，同一個 shell 中的查詢會以該角色的臨時憑證簽署：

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

登入之前的查詢會以 `AWS IAM Identity Center sign-in required; run AUTH LOGIN aws INTERACTIVE with the selected SSO profile` 失敗。

### 結束登入 {#end-a-sign-in}

執行 `AUTH REVOKE` 後，已儲存的 AWS 登入即被移除，因此在再次執行 `AUTH LOGIN` 之前，之後的查詢都會以需要登入的錯誤失敗：

```sql
AUTH REVOKE aws;
```
