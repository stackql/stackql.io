---
slug: recursive-ctes-now-available
title: "Recursive CTEs Now Available in StackQL"
hide_table_of_contents: false
authors:
  - jeffreyaven
image: "/img/blog/stackql-blog-post-featured-image.png"
description: "StackQL v1.2.1028 runs WITH RECURSIVE over provider data, so one query can walk Google Cloud folders or AWS Organizations units of any depth and join resources to every level it finds."
keywords: [stackql, recursive cte, with recursive, sql, google cloud, aws organizations, resource hierarchy, cloud inventory]
tags: [stackql, sql, cte, cloud inventory, release]
---

StackQL v1.2.1028 runs recursive common table expressions (`WITH RECURSIVE`).  The recursive term can join a provider resource, so a single query can walk a resource hierarchy whose depth is not known in advance, such as Google Cloud folders or AWS Organizations organizational units, and join other resources to every level it finds.  Earlier releases refused `WITH RECURSIVE`.

<!-- truncate -->

## Why recursion

Cloud resource hierarchies are trees.  A Google Cloud organization holds folders, which hold further folders (up to ten levels) and projects.  An AWS organization holds organizational units (OUs), which hold further OUs and accounts.  The APIs list one level at a time: listing folders returns the children of one parent.  Covering a whole organization means calling the API again for every child found, which until now meant a script around StackQL or one query per known level.

A recursive CTE expresses that loop in SQL.  The anchor gives the starting rows, and the recursive term runs again for the rows produced by its previous run, until a run produces no new rows.

## Every bucket in a Google Cloud organization

This query lists the Cloud Storage buckets in every project under an organization, at any folder depth:

```sql
SET org_id = '123456789012';

WITH RECURSIVE containers(parent_name) AS (
  SELECT 'organizations/' || $org_id AS parent_name
  UNION
  SELECT f.name
  FROM containers AS c
  JOIN google.cloudresourcemanager.folders AS f ON f.parent = c.parent_name
), project_inventory AS (
  SELECT c.parent_name, p.projectId
  FROM containers AS c
  JOIN google.cloudresourcemanager.projects AS p ON p.parent = c.parent_name
)
SELECT p.parent_name, p.projectId, b.name AS bucket_name, b.location AS bucket_location
FROM project_inventory AS p
JOIN google.storage.buckets AS b ON b.project = p.projectId;
```

The anchor seeds the walk with the organization.  Each iteration lists the folders under the containers found by the previous one, and the walk ends when an iteration finds no new folders.  `project_inventory` lists the projects in every container, and the main query lists the buckets in each project.  To cover a single folder subtree, seed the anchor with `'folders/<folder id>'` instead.

## Every account in an AWS organization

The same pattern walks AWS Organizations.  Here the anchor reads the organization root, so no ID is hard coded, and the main query lists the accounts in the root and in every OU below it:

```sql
WITH RECURSIVE org_units(ou_id, ou_name, depth) AS (
  SELECT id AS ou_id, name AS ou_name, 0 AS depth
  FROM aws.organizations.roots
  WHERE region = 'us-east-1'
  UNION ALL
  SELECT u.id, u.name, o.depth + 1
  FROM org_units AS o
  JOIN aws.organizations.organizational_units_for_parents AS u
    ON u.parent_id = o.ou_id
  WHERE u.region = 'us-east-1'
)
SELECT o.depth, o.ou_name, a.id AS account_id, a.name AS account_name, a.state
FROM org_units AS o
JOIN aws.organizations.accounts_for_parents AS a ON a.parent_id = o.ou_id
WHERE a.region = 'us-east-1'
ORDER BY o.depth, o.ou_name, a.name;
```

## How it runs

- **Streaming.**  The main query reads rows from the recursion while the recursion is still running.  In the Google example, the bucket requests for a project start as soon as the project is found, and with `--output jsonl` the first result rows are written before the folder walk has finished.  A recursive CTE that is read more than once is materialized first.
- **Duplicates and cycles.**  `UNION` removes rows already produced, so a walk over data that contains a cycle stops once no new rows appear.  `UNION ALL` keeps every row.
- **Limits.**  The recursive term runs at most 1,024 times and the recursion produces at most 100,000 rows; a query that needs more fails with an error naming the limit.  `LIMIT` in the main query does not end the recursion, so every recursive term needs its own end condition, such as a `WHERE` on a counter or a join that runs out of children.
- **All or nothing, if you want it.**  With `SET recursive_materialize = true;` the main query waits until the recursion has completed successfully, so a recursion that fails returns no partial rows.  The `recursiveRowsAhead` key of `--preview` changes the read-ahead between stages.
- **MCP.**  The MCP server classifies `WITH RECURSIVE` as `unknown`: `read_only` refuses it, `safe` and `delete_safe` ask for approval, and `full_access` runs it.

Several recursive CTEs can be defined in one `WITH` list, each read by later CTEs or by the main query.  Mutual recursion is not supported.  The rules, both examples above and the limits are documented in [Recursive CTEs](/language-spec/with#recursive-ctes).

## Also in v1.2.1028

- **Interactive sign-in.**  [`AUTH LOGIN`](/language-spec/auth) signs in to a provider from the terminal: an OAuth 2.0 authorization code flow for APIs that grant access to a signed-in user, or an AWS IAM Identity Center device login that needs no AWS CLI and is saved for later processes.
- **Workload federation.**  Identity tokens from GitHub Actions, GitLab, Bitbucket Pipelines, Kubernetes or Keycloak can be exchanged for AWS, Google Cloud or Microsoft Entra credentials, so CI jobs need no stored cloud keys.  See [Sign-in and Federation](/getting-started/sign-in-and-federation).
- **Pruning in native IaC.**  In the [native IaC](/getting-started/native-iac) preview, `prune = 1` on a converge or a preview deletes resources that the ledger records but the specification no longer declares.
- **Output.**  The new `--errfile` flag sets where diagnostics go, and `/dev/null` discards results or diagnostics on every platform, Windows included.  The `json`, `csv` and `text` formats now write each row as soon as it is complete.  See [Output Modes](/getting-started/output-modes).
- **MCP fixes.**  `row_limit` is enforced by every server type, and the `reverse_proxy` server type returns SQL `NULL` as JSON `null`.

To upgrade, follow [Installing StackQL](/installing-stackql).
