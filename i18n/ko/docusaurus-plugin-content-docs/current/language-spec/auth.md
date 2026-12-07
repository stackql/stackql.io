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
description: "StackQL의 AUTH: AUTH LOGIN ... INTERACTIVE로 현재 세션의 프로바이더에 로그인하고, AUTH REVOKE로 로그인을 종료합니다."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

현재 세션에서 프로바이더에 로그인하거나 로그인을 종료합니다.  대화형 로그인은 StackQL `v1.2.1028` 이상에서 사용할 수 있습니다.

참고 항목:  
[[ 로그인 및 페더레이션 ]](/getting-started/sign-in-and-federation) [[ 프로바이더 사용 ]](/getting-started/using-a-provider) [[` SET `]](/language-spec/set)

* * *

## 구문 {#syntax}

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
쿼리에서 사용하는 프로바이더 이름입니다(예: `aws`).  필수입니다.

__*INTERACTIVE*__  
프로바이더의 [`--auth`](/command-line-usage/global-flags) 항목이 구성하는 로그인 흐름을 시작하고, 열어야 할 주소(디바이스 흐름의 경우 입력할 코드 포함)를 진단 스트림에 출력한 다음 로그인이 완료될 때까지 기다립니다.

| 프로바이더의 `--auth` 항목 | 흐름 |
|--|--|
| 권한 부여 URL이 있는 `"type": "interactive"` | PKCE를 사용하는 OAuth 2.0 권한 부여 코드 흐름으로, 로컬 머신의 루프백 주소로 콜백되면 완료됩니다.  [OAuth 로그인](/getting-started/sign-in-and-federation#oauth-sign-in)을 참조하세요. |
| `"type": "aws_identity_center"` | 어느 브라우저에서나 완료할 수 있는 AWS IAM Identity Center 디바이스 권한 부여입니다.  [AWS IAM Identity Center](/getting-started/sign-in-and-federation#aws-iam-identity-center)를 참조하세요. |

<br/>

이러한 항목이 없는 프로바이더에 대해 `AUTH LOGIN <provider> INTERACTIVE` 문을 실행하면 `auth: unknown type "interactive"` 오류로 실패합니다.  `INTERACTIVE` 키워드가 없어도 `AUTH LOGIN <provider>` 문은 `aws_identity_center` 항목에 대해 디바이스 로그인을 시작합니다. OAuth 항목이나 키 기반 자격 증명에 대해서는 로그인을 시작하지 않고, 프로바이더에 구성된 자격 증명을 로드할 수 있는지만 확인합니다.

`AUTH REVOKE <provider>` 문은 세션이 보관하는 OAuth 로그인을 종료하고, AWS IAM Identity Center의 경우 저장된 로그인을 삭제하므로 다음 쿼리에는 새 `AUTH LOGIN` 문이 필요합니다.  환경 변수나 키 파일의 자격 증명은 해지되지 않습니다. 서비스 계정의 경우 이 문은 `service account credentials cannot be revoked through AUTH REVOKE` 오류로 실패합니다.

두 문은 대화형 셸과 `stackql exec` 명령에서 모두 실행됩니다.  로그인은 세션에 속합니다. OAuth 로그인은 프로세스가 종료될 때까지 유지되며, AWS IAM Identity Center 로그인은 이후 프로세스를 위해 애플리케이션 루트 아래에도 저장됩니다.  [액세스 관리](/command-line-usage/access-management)가 활성화된 경우 `AUTH LOGIN` 문과 `AUTH REVOKE` 문은 거부되므로, 대신 호스트 구성을 통해 프로바이더 자격 증명을 프로비저닝하세요.

* * *

## 예제 {#examples}

### AWS IAM Identity Center 로그인 {#sign-in-to-aws-iam-identity-center}

`sso_session` 설정을 사용하는 AWS 프로필을 지정한 `aws_identity_center` 항목으로 셸을 시작합니다.  `AUTH LOGIN` 문은 확인 주소와 코드를 출력합니다. 브라우저에서 승인한 후에는 같은 셸의 쿼리가 역할의 임시 자격 증명으로 서명됩니다.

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

로그인 전에 실행한 쿼리는 `AWS IAM Identity Center sign-in required; run AUTH LOGIN aws INTERACTIVE with the selected SSO profile` 오류로 실패합니다.

### 로그인 종료 {#end-a-sign-in}

`AUTH REVOKE` 문을 실행하면 저장된 AWS 로그인이 삭제되므로, 이후 쿼리는 `AUTH LOGIN` 문을 다시 실행할 때까지 로그인 필요 오류로 실패합니다.

```sql
AUTH REVOKE aws;
```
