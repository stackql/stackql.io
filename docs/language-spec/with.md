---
title: WITH (CTEs)
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - cloud inventory
description: "WITH in StackQL: define common table expressions (CTEs), temporary named result sets scoped to the SELECT statement that follows them."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

Defines a Common Table Expression (CTE) for use in the `SELECT` statement that follows it. CTEs act as temporary named result sets that exist only for the duration of the query.

See also:
[[` SELECT `]](/language-spec/select)

* * *

## Syntax {#syntax}

*withClause::=*

<RailroadDiagram
type="withClause"
/>

*cteDefinition::=*

<RailroadDiagram
type="cteDefinition"
/>

&nbsp;
&nbsp;

```sql
WITH [RECURSIVE] cte_name [(column_name, ...)] AS (
    select_statement
)
[, cte_name [(column_name, ...)] AS (
    select_statement
)]
SELECT ... FROM cte_name ...;
```

## Arguments {#arguments}

__*RECURSIVE*__  
Optional keyword that lets a CTE reference itself, for queries that traverse hierarchical data such as folder trees or organizational units.  Available in StackQL releases from `v1.2.1028`; see [Recursive CTEs](#recursive-ctes).

__*cte_name*__  
The name assigned to the CTE. This name can be referenced in the main query as if it were a table.

__*column_name*__  
Optional. Column names for the CTE result set. If not specified, column names are derived from the SELECT statement.

__*select_statement*__  
The query that defines the CTE's result set.

## Return Value(s) {#return-values}

CTEs do not return values directly. They define temporary result sets that can be referenced in the main query.

* * *

## Examples {#examples}

### Basic CTE for organizing complex queries {#basic-cte-for-organizing-complex-queries}

A CTE can simplify complex queries by breaking them into logical, named components.

```sql
-- Calculate moving average of commit activity
WITH weekly_totals AS (
    SELECT
        week,
        SUM(json_each.value) as commits_this_week
    FROM github.repos.stats_commit_activity, JSON_EACH(days)
    WHERE owner = 'stackql'
      AND repo = 'stackql'
    GROUP BY week
)
SELECT
    week,
    commits_this_week,
    ROUND(AVG(commits_this_week) OVER (ORDER BY week ROWS BETWEEN 3 PRECEDING AND CURRENT ROW), 1) as four_week_moving_avg,
    SUM(commits_this_week) OVER (ORDER BY week) as cumulative_commits
FROM weekly_totals
ORDER BY week;
```

### Combining data from multiple sources with `UNION ALL` {#combining-data-from-multiple-sources-with-union-all}

CTEs are useful for combining data from multiple sources before performing analysis.

```sql
-- Rank total contributions across multiple repos
WITH all_contributors AS (
    SELECT login, contributions, html_url
    FROM github.repos.contributors
    WHERE owner = 'stackql' AND repo = 'stackql'
    UNION ALL
    SELECT login, contributions, html_url
    FROM github.repos.contributors
    WHERE owner = 'stackql' AND repo = 'stackql-deploy'
    UNION ALL
    SELECT login, contributions, html_url
    FROM github.repos.contributors
    WHERE owner = 'stackql' AND repo = 'stackql-provider-registry'
)
SELECT
    DENSE_RANK() OVER (ORDER BY SUM(contributions) DESC) as rank,
    login,
    SUM(contributions) as total_contributions,
    MAX(html_url) as html_url
FROM all_contributors
GROUP BY login
ORDER BY total_contributions DESC;
```

### Using CTEs with window functions for ranking {#using-ctes-with-window-functions-for-ranking}

```sql
-- Rank contributors within each repo using CTE and window functions
WITH repo_contributors AS (
    SELECT
        repo,
        login,
        contributions,
        RANK() OVER (PARTITION BY repo ORDER BY contributions DESC) as rank_in_repo,
        SUM(contributions) OVER (PARTITION BY repo) as repo_total_contributions
    FROM (
        SELECT 'stackql' as repo, login, contributions
        FROM github.repos.contributors
        WHERE owner = 'stackql' AND repo = 'stackql'
        UNION ALL
        SELECT 'stackql-provider-registry' as repo, login, contributions
        FROM github.repos.contributors
        WHERE owner = 'stackql' AND repo = 'stackql-provider-registry'
    ) t
)
SELECT
    repo,
    login,
    contributions,
    rank_in_repo
FROM repo_contributors
ORDER BY repo, rank_in_repo;
```

### Multiple CTEs in a single query {#multiple-ctes-in-a-single-query}

You can define multiple CTEs separated by commas.

```sql
-- Analyze issues and releases together
WITH open_issues AS (
    SELECT number, title, created_at
    FROM github.issues.issues
    WHERE owner = 'stackql'
      AND repo = 'stackql'
      AND state = 'open'
),
recent_releases AS (
    SELECT tag_name, published_at
    FROM github.repos.releases
    WHERE owner = 'stackql'
      AND repo = 'stackql'
    ORDER BY published_at DESC
    LIMIT 5
)
SELECT
    'Open Issues' as category,
    COUNT(*) as count
FROM open_issues
UNION ALL
SELECT
    'Recent Releases' as category,
    COUNT(*) as count
FROM recent_releases;
```

## Recursive CTEs {#recursive-ctes}

A recursive CTE references itself, so one statement can walk a hierarchy whose depth is not known in advance.  The recursive term can join a provider resource on a column of the rows found so far: each iteration sends requests for the rows the previous iteration produced, until an iteration produces no new rows.  Recursive CTEs are available in StackQL releases from `v1.2.1028`; earlier releases refused `WITH RECURSIVE`.

```sql
WITH RECURSIVE cte_name (columns) AS (
    -- anchor: the starting rows, must not reference cte_name
    SELECT ...
    UNION [ALL]
    -- recursive term: references cte_name exactly once
    SELECT ... FROM cte_name JOIN ... WHERE ...
)
SELECT ... FROM cte_name;
```

### Rules {#recursive-cte-rules}

- A recursive CTE is one anchor `SELECT`, then `UNION` or `UNION ALL`, then one recursive `SELECT`.  `ORDER BY` and `LIMIT` belong in the main query, not in the CTE definition.
- The anchor cannot reference the CTE, and the recursive term must reference it exactly once.
- `UNION` removes duplicate rows across iterations, so a walk over data that contains a cycle stops once no new rows appear.  `UNION ALL` keeps every row, including duplicates.
- A column list after the CTE name is optional.  When present, it must have as many columns as the anchor.
- `RECURSIVE` applies to the whole `WITH` list.  Several recursive CTEs and ordinary CTEs can be defined together, and a definition can read the CTEs defined before it.  Two CTEs that reference each other (mutual recursion) are not supported, and a recursive term cannot carry its own `WITH`.

### Generating a series {#generating-a-series}

The anchor produces `1` and the recursive term adds one to the previous row until the `WHERE` condition stops it.  The query needs no provider and is a quick way to check the syntax:

```sql
WITH RECURSIVE nums(n) AS (
  SELECT 1 AS n
  UNION ALL
  SELECT n + 1 AS n FROM nums WHERE n < 4
)
SELECT n FROM nums;
```

The result is the four rows `1`, `2`, `3` and `4`.

### Walking a Google Cloud resource hierarchy {#walking-a-google-cloud-resource-hierarchy}

Google Cloud folders can be nested up to ten levels below an organization.  The anchor seeds the walk with the organization, and the recursive term lists the folders whose `parent` is a container found in the previous iteration.  `depth` counts the levels:

```sql
SET org_id = '123456789012';

WITH RECURSIVE containers(parent_name, depth) AS (
  SELECT 'organizations/' || $org_id AS parent_name, 0 AS depth
  UNION ALL
  SELECT f.name, c.depth + 1
  FROM containers AS c
  JOIN google.cloudresourcemanager.folders AS f ON f.parent = c.parent_name
)
SELECT parent_name, depth FROM containers;
```

Each row is a container that can hold projects:

```
|----------------------------|-------|
|        parent_name         | depth |
|----------------------------|-------|
| organizations/123456789012 |     0 |
|----------------------------|-------|
| folders/111111111111       |     1 |
|----------------------------|-------|
| folders/222222222222       |     1 |
|----------------------------|-------|
| folders/333333333333       |     2 |
|----------------------------|-------|
```

A later CTE and the main query can join further resources to the containers.  This query lists every Cloud Storage bucket in every project under the organization, at any folder depth.  The bucket requests for a project start as soon as the project is found, while the folder walk continues (see [Streaming and materialization](#streaming-and-materialization)):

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

Replace the organization ID with your own, or seed the anchor with `'folders/<folder id>'` to inventory one folder subtree.  The credential needs permission to list folders, projects and buckets in that scope.

For a container with no subfolders, or a project with no buckets, the API returns a response without the expected list, and StackQL writes a message such as `error processing response: unknown key folders` to the diagnostic stream.  The rows are complete and the exit status is `0`.  To keep these messages out of a pipeline, send diagnostics elsewhere with [`--errfile`](/command-line-usage/global-flags), for example:

```bash
stackql exec --output jsonl --errfile=/dev/null -i bucket-inventory.iql | jq .
```

### Walking AWS Organizations {#walking-aws-organizations}

The AWS Organizations API lists the organizational units (OUs) and accounts directly under one parent at a time.  Here the anchor reads the organization root, so no ID is hard coded, and the recursive term lists the OUs under each OU found so far.  The main query then lists the accounts in the root and in every OU:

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

Run it with credentials for the organization's management account or a delegated administrator.  The credential is chosen by the relation's provider name, not by the rows: an account ID found during the walk does not switch credentials.  To walk two organizations in one statement, bind each to a [provider alias](/getting-started/provider-sessions#provider-aliases) with its own credentials and give each alias its own recursive CTE in the same `WITH` list.

### Limits {#recursive-cte-limits}

A recursive CTE can run its recursive term at most 1,024 times and can produce at most 100,000 rows, counting duplicates that `UNION` later removes.  A query that needs more fails with `omnisdk: recursive iteration limit 1024 exceeded` or `omnisdk: recursive row limit 100000 exceeded`.

`LIMIT` in the main query does not stop the recursion.  Without a condition that ends the recursive term, the commented-out query below returns its five rows and then fails when the recursion reaches the iteration limit:

```sql
/*
WITH RECURSIVE nums(n) AS (
  SELECT 1 AS n
  UNION ALL
  SELECT n + 1 AS n FROM nums
)
SELECT n FROM nums LIMIT 5;
-- FAILS with omnisdk: recursive iteration limit 1024 exceeded
*/
```

Give every recursive term a condition that ends it: a `WHERE` on a counter, or a join that finds no more children, as in the hierarchy walks above.

### Streaming and materialization {#streaming-and-materialization}

By default the main query reads the recursive CTE's rows while the recursion is still running, with one row of read-ahead at each stage.  Requests that depend on those rows, such as the bucket listing above, start before the walk is complete, and `--output jsonl` writes the first result rows early.  The `recursiveRowsAhead` key of [`--preview`](/command-line-usage/global-flags) changes the read-ahead, for example `--preview '{"recursiveRowsAhead": 4}'`.

A recursive CTE that is read more than once, for example joined to itself in the main query or read by two later CTEs, is materialized automatically: the recursion completes before those reads start.

The `recursive_materialize` [session variable](/getting-started/session-variables) makes every recursive query wait for its recursion to complete successfully before the main query starts.  With streaming, a recursion that fails partway has already passed rows to the output; with `recursive_materialize` set, a failed recursion returns no rows, only the error:

```sql
SET recursive_materialize = true;

WITH RECURSIVE nums(n) AS (
  SELECT 1 AS n
  UNION ALL
  SELECT n + 1 AS n FROM nums WHERE n < 4
)
SELECT n FROM nums;

SELECT $recursive_materialize AS enabled;
UNSET recursive_materialize;
```

The variable takes `true` or `false` only, reads as `false` when it has not been set, and returns to `false` with `UNSET`.

### Through the MCP server {#recursive-ctes-through-the-mcp-server}

The [MCP server](/command-line-usage/mcp) classifies a `WITH RECURSIVE` statement as `unknown`, because the effect of every iteration cannot be established before it runs.  `read_only` refuses it, `safe` and `delete_safe` ask for approval, and `full_access` runs it.

## Best Practices {#best-practices}

1. **Use CTEs for readability**: Break complex queries into logical, named components.
2. **Combine with window functions**: CTEs work well with window functions for advanced analytics.
3. **Chain multiple CTEs**: Reference earlier CTEs in later ones to build up complex logic step by step.
4. **Consider performance**: While CTEs improve readability, very large CTEs may impact performance. Test with your actual data volumes.
5. **End every recursion**: Give each recursive term a condition or join that eventually returns no rows, and prefer `UNION` when the data can contain cycles.

For more information on non-recursive CTEs, see [https://sqlite.org/lang_with.html](https://sqlite.org/lang_with.html).
