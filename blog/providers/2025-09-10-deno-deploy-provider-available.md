---
slug: deno-deploy-provider-available
title: Deno Deploy Provider Available
hide_table_of_contents: true
authors:	
  - jeffreyaven
image: "/img/blog/stackql-deno-provider-featured-image.png"
description: Query and interact with Deno Deploy resources using SQL.
keywords: [stackql, deno, deno deploy, iac, analytics]
tags: [stackql, deno, deno deploy, iac, analytics]
---

import Tabs from '@theme/Tabs';
import TabItem from '@theme/TabItem';

The new `deno` provider for StackQL is now available, enabling developers to query and manage Deno Deploy resources using familiar SQL syntax. This provider allows you to interact with the Deno Deploy API, giving you control over your apps, revisions (deployments), layers, domains and databases through a consistent SQL interface.  

<!-- truncate -->

The Deno Deploy provider covers the Deno Deploy API (v2), organized into services that mirror Deno's resource structure:

| Service | Description |
|---------|-------------|
| `apps` | Create and manage apps, their configuration and environment variables, with usage analytics and runtime logs |
| `revisions` | Deploy and manage revisions (deployments), with their build logs, build progress and timelines |
| `layers` | Manage layers, configuration such as environment variables shared across apps |
| `domains` | Register and verify custom domains and manage their TLS certificates |
| `databases` | Create database instances (Deno KV, Postgres, Prisma) for your apps |

:::note

The `organization`, `project` and `deployment` services of the original release were built on the earlier Deno Deploy API; the current provider replaces them with `apps`, `revisions` and `layers`.

:::

With the `deno` provider for StackQL, you can now include Deno Deploy in your infrastructure-as-code workflows, analytics dashboards, and cross-cloud orchestration processes using the same SQL syntax you use for other cloud providers.  

For more information on the Deno Deploy provider for StackQL, see the [__Deno Deploy Provider Docs__](https://deno-provider.stackql.io/) which provides detailed documentation for every resource and method, along with ready-to-use SQL examples.  

## Getting Started

Create an organization access token in the Deno Deploy console (under __Settings > Access Tokens__) and export it:

```bash
export DENO_DEPLOY_TOKEN="your_deno_api_token"
```

The token is scoped to one organization, so no organization id is needed in queries. Then pull the provider from the StackQL registry:

```sql
registry pull deno;
```

Then you can begin querying your Deno Deploy resources:

<Tabs
  defaultValue="apps"
  values={[
    { label: 'Apps', value: 'apps', },
    { label: 'Revisions', value: 'revisions', },
  ]
}>
<TabItem value="apps">

```sql
-- List all apps in the organization
SELECT 
  id,
  slug,
  labels,
  created_at,
  updated_at
FROM deno.apps.apps
ORDER BY created_at DESC;
```

</TabItem>
<TabItem value="revisions">

```sql
-- List the revisions (deployments) of an app, newest first
SELECT
  id,
  status,
  failure_reason,
  created_at,
  build_finished_at
FROM deno.revisions.revisions
WHERE app = 'my-app'
ORDER BY created_at DESC;
```

</TabItem>
</Tabs>

⭐ us on [__GitHub__](https://github.com/stackql/stackql) and join our community!