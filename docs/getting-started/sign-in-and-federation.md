---
title: Sign-in and Federation
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - authentication
  - oauth
  - aws iam identity center
  - sso
  - workload identity federation
  - github actions oidc
description: "Sign in to StackQL providers interactively with AUTH LOGIN (OAuth authorization code, AWS IAM Identity Center), or exchange CI and Kubernetes workload identity tokens for cloud credentials with workload federation."
image: "/img/stackql-featured-image.png"
---

See also:  
[[` AUTH `]](/language-spec/auth) [[ Using a Provider ]](/getting-started/using-a-provider) [[ Provider Sessions ]](/getting-started/provider-sessions)

Most providers authenticate from environment variables or a key file, as described in [Using a Provider](/getting-started/using-a-provider).  From `v1.2.1025`, StackQL also supports two ways of authenticating that need no long-lived secret on the machine running it:

- **Interactive sign-in**, for a person at a terminal: [`AUTH LOGIN`](/language-spec/auth) runs an OAuth 2.0 authorization code flow for APIs that grant access to a signed-in user, or an AWS IAM Identity Center (SSO) device login without the AWS CLI.
- **Workload federation**, for CI jobs and Kubernetes pods: the identity token the platform issues to the workload is exchanged for short-lived cloud credentials when a request needs them.

Both are configured in the provider's entry of the [`--auth`](/command-line-usage/global-flags) JSON object.

## OAuth sign-in {#oauth-sign-in}

Use this flow when an API grants access to a signed-in user.  Register a public OAuth client with the API's authorization server, enable the authorization code grant with S256 PKCE, and register the exact callback address `http://127.0.0.1:8765/callback`.  Request the scopes the API needs, including any scope the authorization server requires before it issues a refresh token.

1. Put the endpoints and client ID in the environment:

   ```bash
   export STACKQL_OAUTH_AUTHORIZE_URL='https://issuer.example/authorize'
   export STACKQL_OAUTH_TOKEN_URL='https://issuer.example/token'
   export STACKQL_OAUTH_CLIENT_ID='your-client-id'
   ```

2. Start StackQL in the terminal where you will sign in, replacing `myprovider` with the installed provider and `read` with the scopes the API needs:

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

3. Run `AUTH LOGIN`.  StackQL prints the address to open and waits up to three minutes for the callback:

   ```sql
   AUTH LOGIN myprovider INTERACTIVE;
   ```

   ```
   Open this URL to sign in: https://issuer.example/authorize?client_id=your-client-id&code_challenge=...&code_challenge_method=S256&redirect_uri=http%3A%2F%2F127.0.0.1%3A8765%2Fcallback&response_type=code&scope=read&state=...
   ```

   Open it in a browser on the same machine and sign in.  The browser shows `Callback received. Return to StackQL for the sign-in result.` when StackQL has the authorization code.

4. Run queries against the provider in the same session.  StackQL refreshes the access token before a query when it needs to.

A query uses one access token from start to finish.  If the token expires during a query and cannot be refreshed, sign in again and rerun the query.  There is no command to force a refresh while the token is valid; to sign in again, run `AUTH REVOKE myprovider;` and then `AUTH LOGIN myprovider INTERACTIVE;` (the authorization server may reuse the browser's session).

| Field | Description |
|--|--|
| `type` | `interactive`. |
| `authorization_url`, `authorization_url_env_var` | The authorization endpoint, or the name of an environment variable holding it.  One of the two is required for this flow. |
| `token_url`, `token_url_env_var` | The token endpoint, or the name of an environment variable holding it. |
| `client_id`, `client_id_env_var` | The client ID, or the name of an environment variable holding it. |
| `client_secret_env_var` | For a confidential client, the name of an environment variable holding its secret. |
| `redirect_uri`, `redirect_uri_env_var` | The callback address, default `http://127.0.0.1:8765/callback`.  It must use `http`, a loopback IP address (`127.0.0.1` or `::1`, not the name `localhost`), an explicit port and a path, and it must match the address registered with the authorization server.  Anything else fails with `OAuth redirect URI must be an HTTP loopback address with an explicit port and callback path`. |
| `scopes`, `scopes_env_var` | The scopes to request, or the name of an environment variable holding them. |

<br/>

The sign-in is held in memory by the session and ends with the process.

## AWS IAM Identity Center {#aws-iam-identity-center}

StackQL runs the IAM Identity Center device login itself and signs AWS requests with the temporary credentials of the permission set role assigned to the signed-in user.  The AWS CLI is not needed.  You need a permission set that allows the queries you want to run in the target account, for example `ec2:DescribeVpcs` for the query below.

1. Configure a named profile in `~/.aws/config`, or in the file named by `AWS_CONFIG_FILE`, with the account, permission set role, portal URL and Identity Center region from your AWS administrator:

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

   The profile must reference an `[sso-session ...]` section.  A profile with `sso_start_url` in the profile itself (the legacy form) fails with `auth: AWS profile "engineering" uses legacy inline SSO; configure sso_session and a matching [sso-session ...] section`.

2. Start StackQL with the profile named in `aws_profile` (without it, `AWS_PROFILE` selects the profile).  Clearing the AWS key variables for this command lets the profile supply the credentials; use a profile with no static keys in the shared credentials file and no `credential_process`:

   ```bash
   env -u AWS_ACCESS_KEY_ID -u AWS_SECRET_ACCESS_KEY -u AWS_SESSION_TOKEN \
     stackql shell --auth='{"aws":{"type":"aws_identity_center","aws_profile":"engineering"}}'
   ```

3. Sign in from the same shell:

   ```sql
   AUTH LOGIN aws INTERACTIVE;
   ```

   ```
   Open this URL to sign in: https://device.sso.us-east-1.amazonaws.com/
   Enter code: ABCD-EFGH
   ```

   Open the address, enter the code and approve the request.  Add `"open_browser": true` to the `aws` entry to have StackQL open the default browser as well; it still prints the address and code, and if the browser cannot be started it says so and leaves the address to open by hand.

4. Query with the role's credentials.  The query region is independent of `sso_region`:

   ```sql
   SELECT vpc_id, cidr_block
   FROM aws.ec2.vpcs
   WHERE region = 'ap-southeast-2';
   ```

A query before the login fails with `AWS IAM Identity Center sign-in required; run AUTH LOGIN aws INTERACTIVE with the selected SSO profile`, without starting a login.

StackQL saves the login in the `aws-sso` directory under the application root ([`--approot`](/command-line-usage/global-flags), default `.stackql` in the working directory).  A later StackQL process with the same application root and AWS configuration reuses the login, renewing the role credentials and refreshing the Identity Center token as needed, until the token can no longer be refreshed.  Keep the application root on a private, local file system.

Another profile that references the same `sso_session` can be selected in the same session without signing in again:

```sql
SET "$.auth.aws.aws_profile" = 'another-profile';
```

A profile that references a different `sso_session` needs its own `AUTH LOGIN`.  `AUTH REVOKE aws;` deletes the saved login; the next query then returns the sign-in-required error, and the next login may reuse the browser's AWS session.

## Workload federation {#workload-federation}

A CI system or Kubernetes cluster issues the workload an OpenID Connect identity token.  With a `federation` object in the provider's `--auth` entry, StackQL obtains that token and exchanges it for short-lived credentials of the target cloud: an assumed AWS role, a Google Cloud access token or a Microsoft Entra access token.  No `type` is needed in the entry.  Configure the cloud to trust the token's issuer, restricted to the workload's subject and audience.

| Field | Used with | Description |
|--|--|--|
| `source` | every entry | Where the identity token comes from: `github`, `gitlab`, `bitbucket`, `kubernetes` or `keycloak`. |
| `target` | every entry | `aws`, `gcp` or `entra`.  `aws` works only for providers that sign requests with AWS SigV4, and those providers accept only `aws`. |
| `audience` | `github` | Required.  The audience to request from GitHub, for example `sts.amazonaws.com`. |
| `token_env_var` | `gitlab`, `bitbucket` | The environment variable holding the token.  Required for `gitlab`; for `bitbucket` the default is `BITBUCKET_STEP_OIDC_TOKEN`. |
| `token_file`, `token_file_env_var` | `kubernetes` | The projected token file, or the name of an environment variable holding its path.  The file is read each time a new exchange is needed. |
| `issuer_token_url`, `issuer_client_id_env_var`, `issuer_client_secret_env_var`, `issuer_scope` | `keycloak` | Token endpoint and client credentials (by environment variable name) for a client credentials grant at the issuer. |
| `role_arn`, `role_arn_env_var`, `region`, `session_name` | `target` `aws` | The role to assume (or the variable holding its ARN), the AWS STS region and the role session name (default `omnisdk`). |
| `google_audience`, `google_service_account` | `target` `gcp` | The full resource name of the workload identity pool provider (required), and optionally a service account to impersonate. |
| `exchange_url` | any `target` | Replaces the default token exchange endpoint. |

<br/>

For `target` `entra`, the provider entry also needs the app registration's `client_id` or `client_id_env_var`, and `tenant` or `tenant_env_var` unless `exchange_url` is set.  The requested scope defaults to `https://www.googleapis.com/auth/cloud-platform` for `gcp` and `https://management.azure.com/.default` for `entra`; `scopes` in the provider entry replaces it.

### GitHub Actions {#github-actions}

Give the job `id-token: write`, and configure the cloud to trust `https://token.actions.githubusercontent.com` with the subject restricted to your repository and branch or deployment environment.  StackQL requests the token from the runner.  This job lists S3 buckets with an assumed AWS role:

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

Outside a runner, or without `id-token: write`, the query fails before any cloud request is sent.

### GitLab CI {#gitlab-ci}

GitLab writes the token into the variable named under `id_tokens`, with the audience the cloud expects.  For Microsoft Entra that is `api://AzureADTokenExchange`, and the app registration needs a federated credential for the project:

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

Set `oidc: true` on the step, register the workspace's issuer and audience in AWS IAM and let the step's subject assume the role.  Bitbucket puts the token in `BITBUCKET_STEP_OIDC_TOKEN`, which is the default for this source:

```json
{"aws": {"federation": {"source": "bitbucket", "target": "aws", "role_arn_env_var": "STACKQL_AWS_ROLE_ARN", "region": "us-east-1"}}}
```

### Kubernetes {#kubernetes}

Run StackQL in a pod with a dedicated service account, and mount a projected service account token.  The AWS role's trust policy must accept the cluster's issuer, the audience `sts.amazonaws.com` and the subject `system:serviceaccount:<namespace>:<service-account>`.  The token is projected with that audience:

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

Mount the volume at `/var/run/federation` in the StackQL container and point the source at the file:

```json
{"aws": {"federation": {"source": "kubernetes", "token_file": "/var/run/federation/token", "target": "aws", "role_arn_env_var": "STACKQL_AWS_ROLE_ARN", "region": "us-east-1"}}}
```

### Keycloak {#keycloak}

An issuer such as Keycloak can supply the token through a client credentials grant.  In the realm, create an OpenID Connect client with client authentication and service account roles enabled, and add an audience mapper so its access token carries the audience the cloud trusts.  For Google Cloud, create an OIDC workload identity pool provider for the realm and grant the mapped principal access to the resources it reads.  With the client ID and secret in `KEYCLOAK_CLIENT_ID` and `KEYCLOAK_CLIENT_SECRET`:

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

A query such as `SELECT name FROM google.storage.buckets WHERE project = 'my-project';` then runs with the exchanged token.  Add `google_service_account` to impersonate a service account instead of using the federated principal directly.
