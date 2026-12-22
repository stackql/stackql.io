---
slug: github-provider-for-stackql-released
title: GitHub Provider for StackQL Released
authors:	
  - jeffreyaven
image: "/img/blog/stackql-provider-for-github-released.png"
description: The StackQL provider for GitHub is now available, you can use this provider to query public and protected resources in GitHub.
keywords: [github, stackql, stackql provider registry, multicloud, asset management, cloud security]
tags: [github, stackql, stackql provider registry, multicloud, asset management, cloud security]
---

The __GitHub provider for StackQL__ is now generally available.  This can be used to query resources in GitHub Cloud or GitHub Enterprise, including orgs, teams, users, repositories, branches, pull requests, issues, workflows/actions and much more!  

<!-- truncate -->

### See available providers

You can see the versions of GitHub Provider (and other providers) available using:  

`stackql registry list`  

or from the StackQL Command Shell (`stackql shell`) using:  

`REGISTRY LIST;`  

this would return a list of all the providers that are currently available, for example:  

```
+----------+--------------+
| provider |   version    |
+----------+--------------+
| github   | v26.08.00448 |
| google   | v26.12.00503 |
| okta     | v26.12.00507 |
| ...      | ...          |
+----------+--------------+
```

### Pull the `github` provider

To pull the latest version of the `github` provider use:  

`stackql registry pull github`  

or  

`REGISTRY PULL github;`  

To pin a specific version, add it to the command, for example `REGISTRY PULL github v26.08.00448;`  

to see what providers are installed use:  

`SHOW PROVIDERS;`  

this would return something like...  

```
+--------+
|  name  |
+--------+
| github |
+--------+
```

### Explore the `github` provider and query public resources

The provider and public objects can be queried without authentication as shown here:  

```
AUTH='{"github": { "type": "null_auth" }}'
stackql shell --auth="${AUTH}"
```

you can now enumerate services, resources, attributes and methods in the `github` provider using the `SHOW` and `DESCRIBE` meta commands, for instance:  

`show services in github` from either the StackQL command shell or via `stackql exec` would return something like...  

```
+-----------------------+----------+--------------+
|          id           |   name   |    title     |
+-----------------------+----------+--------------+
| actions:v26.08.00448  | actions  | actions API  |
| activity:v26.08.00448 | activity | activity API |
| repos:v26.08.00448    | repos    | repos API    |
| ...                   | ...      | ...          |
+-----------------------+----------+--------------+
```

:::tip

Use the  __`EXTENDED`__ operator with the `SHOW` or `DESCRIBE` commands to get additional information about services, resources, attributes and methods, e.g. `DESCRIBE EXTENDED github.repos.repos`

:::

`show resources in github.repos` would return something like...  

```
+----------------+-----------------------------+
|      name      |              id             |
+----------------+-----------------------------+
| branches       | github.repos.branches       |
| commits        | github.repos.commits        |
| deployments    | github.repos.deployments    |
| environments   | github.repos.environments   |
| forks          | github.repos.forks          |
| releases       | github.repos.releases       |
| repos          | github.repos.repos          |
| status_commits | github.repos.status_commits |
| view_traffic   | github.repos.view_traffic   |
| ...            | ...                         |
+----------------+-----------------------------+
```

to see fields in a resource (which can be queried or updated) use `DESCRIBE` for example  `DESCRIBE github.repos.commits` would return something like...  

```
+--------------+--------+
|     name     |  type  |
+--------------+--------+
| files        | array  |
| stats        | object |
| commit       | object |
| url          | string |
| html_url     | string |
| parents      | array  |
| node_id      | string |
| comments_url | string |
| committer    | object |
| sha          | string |
| author       | object |
+--------------+--------+
```

to see methods available in a resource use the `SHOW METHODS` command for example `SHOW METHODS IN github.repos.commits` would return something like...  

```
+-----------------+-----------------------+---------+
|   MethodName    |    RequiredParams     | SQLVerb |
+-----------------+-----------------------+---------+
| compare_commits | basehead, owner, repo | SELECT  |
| get_commit      | owner, ref, repo      | SELECT  |
| list_commits    | owner, repo           | SELECT  |
+-----------------+-----------------------+---------+
```

:::tip

Methods beginning with `list` or `get` can usually be accessed via `SELECT` statements.  For example, 

```sql
SELECT sha 
FROM github.repos.commits 
WHERE owner='${owner}' AND repo='${repo}';
```

Other methods can be accessed using the `EXEC` command (for more information see [__`EXEC`__](/language-spec/exec))


:::

### Query protected resources

Accessing protected resources requires authentication using a Personal Access token, which the provider reads from two environment variables by default:  

```
export STACKQL_GITHUB_USERNAME=yourgithubusername
export STACKQL_GITHUB_PASSWORD=ghp_YOURPERSONALACCESSTOKEN
stackql shell
```

Now you are able to access protected resources, for example:  

```sql
select id, name, private 
from github.repos.repos 
where org = 'stackql';
```

which would return something like...  

```
+-----------+-------------------------+---------+
|    id     |          name           | private |
+-----------+-------------------------+---------+
| 443987542 | stackql                 | false   |
| 441087132 | stackqlproviderregistry | false   |
| 409393414 | fullstackchronicles.io  | false   |
| 435085734 | stackql.io              | true    |
| 443979486 | releases.stackql.io     | true    |
| 447890554 | stackqldevel            | true    |
|       ... | ...                     | ...     |
+-----------+-------------------------+---------+
```

Welcome your feedback by getting in touch or raising issues at [__stackql/stackql-provider-registry__](https://github.com/stackql/stackql-provider-registry), ⭐️ us while you are there!