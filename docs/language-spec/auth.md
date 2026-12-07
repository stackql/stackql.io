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
description: "AUTH in StackQL: sign in to a provider for the current session with AUTH LOGIN ... INTERACTIVE, and end the sign-in with AUTH REVOKE."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

Signs in to a provider for the current session, or ends a sign-in.  Interactive sign-in is available in StackQL releases from `v1.2.1025`.

See also:  
[[ Sign-in and Federation ]](/getting-started/sign-in-and-federation) [[ Using a Provider ]](/getting-started/using-a-provider) [[` SET `]](/language-spec/set)

* * *

## Syntax {#syntax}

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
The provider name as used in queries, for example `aws`.  Required.

__*INTERACTIVE*__  
Starts the sign-in flow that the provider's [`--auth`](/command-line-usage/global-flags) entry configures, prints the address to open (and, for a device flow, the code to enter) on the diagnostic stream, and waits for the sign-in to finish:

| `--auth` entry for the provider | Flow |
|--|--|
| `"type": "interactive"` with an authorization URL | OAuth 2.0 authorization code with PKCE, completed by a callback to a loopback address on the local machine.  See [OAuth sign-in](/getting-started/sign-in-and-federation#oauth-sign-in). |
| `"type": "aws_identity_center"` | AWS IAM Identity Center device authorization, completed in any browser.  See [AWS IAM Identity Center](/getting-started/sign-in-and-federation#aws-iam-identity-center). |

<br/>

`AUTH LOGIN <provider> INTERACTIVE` for a provider with no such entry fails with `auth: unknown type "interactive"`.  Without `INTERACTIVE`, `AUTH LOGIN <provider>` still starts the device login for an `aws_identity_center` entry; for an OAuth entry or for key-based credentials it starts no sign-in and only checks that the provider's configured credential can be loaded.

`AUTH REVOKE <provider>` ends an OAuth sign-in held by the session, and for AWS IAM Identity Center deletes the saved login, so the next query needs a new `AUTH LOGIN`.  Credentials from environment variables or key files are not revoked: for a service account the statement fails with `service account credentials cannot be revoked through AUTH REVOKE`.

Both statements run in the interactive shell and in `stackql exec`.  The sign-in belongs to the session: an OAuth sign-in lasts until the process ends, and an AWS IAM Identity Center login is also saved under the application root for later processes.  With [access management](/command-line-usage/access-management) enabled, `AUTH LOGIN` and `AUTH REVOKE` are refused; provision provider credentials through host configuration instead.

* * *

## Examples {#examples}

### Sign in to AWS IAM Identity Center {#sign-in-to-aws-iam-identity-center}

The shell is started with an `aws_identity_center` entry naming an AWS profile that uses an `sso_session`.  `AUTH LOGIN` prints a verification address and code; after approval in a browser, queries in the same shell are signed with the role's temporary credentials:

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

A query before the login fails with `AWS IAM Identity Center sign-in required; run AUTH LOGIN aws INTERACTIVE with the selected SSO profile`.

### End a sign-in {#end-a-sign-in}

After `AUTH REVOKE`, the saved AWS login is gone, so a later query fails with the sign-in-required error until `AUTH LOGIN` is run again:

```sql
AUTH REVOKE aws;
```
