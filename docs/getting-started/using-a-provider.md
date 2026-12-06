---
title: Using a Provider
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - cloud inventory
description: "Using a provider in StackQL: pull it from the registry, authenticate with environment variables or credentials, and query its services and resources."
image: "/img/stackql-featured-image.png"
---

See also:  
[[` exec `]](/command-line-usage/exec) [[` shell `]](/command-line-usage/shell) [[ StackQL Provider Registry ]](/providers)

StackQL queries can be run against a number of different cloud providers, including Google Cloud Platform, Amazon Web Services, Microsoft Azure, DigitalOcean, and more. StackQL provider specifications are pulled from the [__StackQL Provider Registry__](/providers), this can be done using the [__`REGISTRY PULL`__](/language-spec/registry) StackQL command, or by using the [__`stackql registry`__](/command-line-usage/registry) command line utility.


## Installing a Provider {#installing-a-provider}

To see the list of available providers, run the following command:  

```sql
REGISTRY LIST;
```

To install a provider, run the following command:

```sql
REGISTRY PULL okta;
```

To see providers installed on the current system, run the following command:

```sql
SHOW PROVIDERS;
```

## Authenticating to a Provider {#authenticating-to-a-provider}

Authenticating to a cloud provider is often the first step in a StackQL routine. Meta commands such as [`SHOW`](/language-spec/show) and [`DESCRIBE`](/language-spec/describe) can be run against a provider without authenticating, but [`SELECT`](/language-spec/select), [`INSERT`](/language-spec/insert) and [`EXEC`](/language-spec/exec) commands generally require an authenticated session.  

Authentication is performed using environment variables set on the system (or sourced as secrets in a CI system), each provider will have its own default unique variables used for authentication, so consult the documentation for your provider using the [StackQL Provider Registry documentation](/providers).  The variables can also be sourced from a dotenv-style file at startup using the [`--env.file`](/command-line-usage/global-flags) global flag.  

From `v1.2.1025`, a provider can instead be signed in to from the terminal with [`AUTH LOGIN`](/language-spec/auth) (OAuth, or AWS IAM Identity Center), and a CI job or Kubernetes pod can exchange its workload identity token for cloud credentials.  See [Sign-in and Federation](/getting-started/sign-in-and-federation).

:::tip

You can authenticate to multiple providers in the same interactive shell or non-interactive batch routine by setting the authentication variables of each provider, for example:  

```
export AWS_ACCESS_KEY_ID=YOURACCESSKEYID
export AWS_SECRET_ACCESS_KEY=YOURSECRETACCESSKEY
export DIGITALOCEAN_TOKEN=dop_v1_yourdigitaloceantoken
export STACKQL_GITHUB_USERNAME=yourghuser
export STACKQL_GITHUB_PASSWORD=ghp_yourgithubpersonalaccesstoken
```

This is especially useful when you are joining data between multiple providers in a single query.

:::

