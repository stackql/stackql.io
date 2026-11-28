---
title: How to authenticate StackQL to AWS
description: StackQL authenticates to AWS using the standard AWS_ACCESS_KEY_ID and AWS_SECRET_ACCESS_KEY environment variables, with session tokens supported for assumed roles and AWS CloudShell.
keywords: [stackql, aws authentication, aws access key, environment variables, cloudshell, iam]
proficiencyLevel: Beginner
faq:
  - question: What IAM permissions does StackQL need for AWS?
    answer: Only the permissions for the operations you run. For read-only inventory and audit queries, the AWS-managed ReadOnlyAccess policy (or a narrower custom policy) is sufficient. INSERT, UPDATE, DELETE, and EXEC operations require the corresponding write permissions on the target services.
  - question: Does StackQL support temporary AWS credentials?
    answer: Yes. Credentials issued by sts assume-role or provided automatically in AWS CloudShell work by setting the standard environment variables, including the session token, before starting StackQL.
  - question: Can StackQL assume an IAM role itself?
    answer: Yes, from StackQL v1.1.959. With an auth type of aws_assume_role and a role ARN in the --auth configuration, StackQL calls STS AssumeRole with the base credentials, signs provider requests with the temporary credentials it receives, and refreshes them before they expire.
  - question: Can I authenticate to AWS and other providers in the same session?
    answer: Yes. Each provider reads its own environment variables, so exporting AWS, GitHub, and Azure credentials together enables cross-provider queries and joins in a single shell or server session.
---

# How to authenticate StackQL to AWS

StackQL authenticates to AWS using the standard AWS credential environment variables. Set them before starting a StackQL shell, `exec` command, server, or MCP server; no configuration file is required.

## Steps {#steps}

1. Create or identify an IAM principal (user or role) with the permissions your queries need. For read-only querying, the `ReadOnlyAccess` managed policy or a narrower equivalent is sufficient.

2. Export the credentials as environment variables:

```bash
export AWS_ACCESS_KEY_ID=YOURACCESSKEYID
export AWS_SECRET_ACCESS_KEY=YOURSECRETACCESSKEY
```

For temporary credentials (an assumed role via `sts assume-role`, or an AWS CloudShell session, which sets these automatically), the session token is exported as well:

```bash
export AWS_SESSION_TOKEN=YOURSESSIONTOKEN
```

3. Pull the AWS provider (first use only):

```sql
REGISTRY PULL aws;
```

4. Verify with a query:

```sql
SELECT instance_id, instance_type
FROM aws.ec2.instances
WHERE region = 'us-east-1';
```

A successful result set confirms authentication. Note that AWS queries require a `region` predicate in the `WHERE` clause - this is a routing parameter, not a credential setting.

## Assume a role {#assume-a-role}

From StackQL `v1.1.959`, StackQL can assume an IAM role itself.  Set the provider's auth type to `aws_assume_role` in the `--auth` configuration and name the role; StackQL calls STS `AssumeRole` with the base credentials and signs every provider request with the temporary credentials it receives:

```bash
stackql shell --auth='{"aws": {"type": "aws_assume_role", "keyIDenvvar": "AWS_ACCESS_KEY_ID", "credentialsenvvar": "AWS_SECRET_ACCESS_KEY", "aws_role_arn": "arn:aws:iam::123456789012:role/StackQLReadOnly"}}'
```

| Key | Description |
|--|--|
| `aws_role_arn` or `aws_role_arn_env_var` | Required.  The role ARN, or the name of an environment variable holding it; a literal ARN wins when both are set. |
| `aws_role_external_id` or `aws_role_external_id_env_var` | Optional external ID sent with the request. |
| `aws_role_session_name` | Role session name, 2 to 64 characters.  Default `stackql-assume-role-session`. |
| `aws_role_duration_seconds` | Optional session duration, 900 to 43200 seconds.  STS's default applies when omitted. |
| `aws_sts_region` | Region of the STS endpoint, independent of the query's `region`.  Default `us-east-1`. |
| `aws_sts_endpoint` | Optional STS endpoint URL.  Default `https://sts.<aws_sts_region>.amazonaws.com` (`.amazonaws.com.cn` for China regions). |

The base credentials that sign the STS call come from `keyIDenvvar` (or `keyID`) and `credentialsenvvar`, otherwise from `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY` and `AWS_SESSION_TOKEN`, otherwise from the shared credentials and config profile named by `profile` or `AWS_PROFILE`.  Role chaining (assuming a role from an assumed role configured the same way) is not supported.

- One STS call serves every statement in a session, including all branches of a `UNION`, and the credentials are refreshed shortly before they expire.
- An STS failure stops the statement before any provider request is sent, with a message such as `STS AssumeRole rejected: status 403, code AccessDenied`.
- `SET "$.auth.aws" = '...'` switches the role for later queries in the session; see [Provider Sessions and Secrets](/getting-started/provider-sessions).

## Where the variables apply {#where-the-variables-apply}

The same environment variables work in every StackQL execution mode:

- **Interactive shell**: `stackql shell`
- **Batch**: `stackql exec "..."`
- **Server mode**: `stackql srv` (PostgreSQL wire protocol)
- **MCP server**: `stackql mcp`, or via the `env` block of an MCP client configuration such as `claude_desktop_config.json`

In CI systems, source the variables from the platform's secret store rather than hardcoding them. Metadata operations (`SHOW`, `DESCRIBE`, `REGISTRY`) work without credentials; only data operations (`SELECT`, `INSERT`, `UPDATE`, `DELETE`, `EXEC`) require an authenticated session.

## Related concepts {#related-concepts}

- [How to query AWS EC2 instances with StackQL](/ai/how-tos/query-aws-ec2-instances-with-stackql) - first queries after authenticating
- [How to query S3 buckets with StackQL](/ai/how-tos/query-s3-buckets-with-stackql) - the S3 query pattern
- [How to authenticate StackQL to Azure](/ai/how-tos/authenticate-stackql-to-azure) - the Azure equivalent
- [How to authenticate StackQL to Google Cloud](/ai/how-tos/authenticate-stackql-to-google-cloud) - the GCP equivalent
- [Common StackQL errors](/ai/troubleshooting/common-stackql-errors) - including authentication failures
