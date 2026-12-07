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
description: "StackQL 中的 AUTH：使用 AUTH LOGIN ... INTERACTIVE 为当前会话登录 Provider，并使用 AUTH REVOKE 结束登录。"
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

为当前会话登录 Provider，或结束登录。交互式登录在 `v1.2.1025` 及之后的 StackQL 发布版本中可用。

另请参阅：  
[[ 登录与身份联合 ]](/getting-started/sign-in-and-federation) [[ 使用 Provider ]](/getting-started/using-a-provider) [[` SET `]](/language-spec/set)

* * *

## 语法 {#syntax}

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
在查询中使用的 Provider 名称，例如 `aws`。必需。

__*INTERACTIVE*__  
启动由该 Provider 的 [`--auth`](/command-line-usage/global-flags) 条目配置的登录流程，在诊断流上输出要打开的地址（对于设备流程，还会输出要输入的代码），并等待登录完成：

| Provider 的 `--auth` 条目 | 流程 |
|--|--|
| 带有授权 URL 的 `"type": "interactive"` | 使用 PKCE 的 OAuth 2.0 授权代码流，通过回调到本地计算机上的环回地址完成。参阅 [OAuth 登录](/getting-started/sign-in-and-federation#oauth-sign-in)。 |
| `"type": "aws_identity_center"` | AWS IAM Identity Center 设备授权，可在任意浏览器中完成。参阅 [AWS IAM Identity Center](/getting-started/sign-in-and-federation#aws-iam-identity-center)。 |

<br/>

对于没有此类条目的 Provider，`AUTH LOGIN <provider> INTERACTIVE` 会失败并报错 `auth: unknown type "interactive"`。不带 `INTERACTIVE` 时，对于 `aws_identity_center` 条目，`AUTH LOGIN <provider>` 仍会启动设备登录；对于 OAuth 条目或基于密钥的凭据，它不会启动任何登录，只检查能否加载该 Provider 所配置的凭据。

`AUTH REVOKE <provider>` 会结束会话持有的 OAuth 登录；对于 AWS IAM Identity Center，则会删除已保存的登录，因此下一个查询需要重新执行 `AUTH LOGIN`。来自环境变量或密钥文件的凭据不会被撤销：对于服务账号，该语句会失败并报错 `service account credentials cannot be revoked through AUTH REVOKE`。

这两条语句都可以在交互式 shell 和 `stackql exec` 中运行。登录属于会话：OAuth 登录持续到进程结束，AWS IAM Identity Center 登录还会保存在应用程序根目录下，供之后的进程使用。启用[访问管理](/command-line-usage/access-management)时，`AUTH LOGIN` 和 `AUTH REVOKE` 会被拒绝；应改为通过主机配置提供 Provider 凭据。

* * *

## 示例 {#examples}

### 登录 AWS IAM Identity Center {#sign-in-to-aws-iam-identity-center}

启动 shell 时使用一个 `aws_identity_center` 条目，该条目指定一个使用 `sso_session` 的 AWS 配置文件。`AUTH LOGIN` 会输出验证地址和代码；在浏览器中批准后，同一 shell 中的查询会使用该角色的临时凭据签名：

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

登录之前的查询会失败并报错 `AWS IAM Identity Center sign-in required; run AUTH LOGIN aws INTERACTIVE with the selected SSO profile`。

### 结束登录 {#end-a-sign-in}

执行 `AUTH REVOKE` 之后，已保存的 AWS 登录将被删除，因此在再次运行 `AUTH LOGIN` 之前，之后的查询都会因要求登录的错误而失败：

```sql
AUTH REVOKE aws;
```
