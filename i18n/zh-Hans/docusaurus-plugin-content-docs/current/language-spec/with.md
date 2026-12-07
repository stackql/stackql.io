---
title: WITH (CTEs)
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 云资源清单
description: "StackQL 中的 WITH：定义公用表表达式（CTE），即作用范围限于其后紧跟的 SELECT 语句的临时命名结果集。"
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

定义公用表表达式（CTE），供其后紧跟的 `SELECT` 语句使用。CTE 充当临时的命名结果集，仅在查询执行期间存在。

另请参阅：
[[` SELECT `]](/language-spec/select)

* * *

## 语法 {#syntax}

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

## 参数 {#arguments}

__*RECURSIVE*__  
可选关键字，允许 CTE 引用自身，用于遍历文件夹树或组织单位等层次结构数据的查询。在 `v1.2.1028` 及之后的 StackQL 发布版本中可用；参阅[递归 CTE](#recursive-ctes)。

__*cte_name*__  
为 CTE 指定的名称。在主查询中可以像引用表一样引用该名称。

__*column_name*__  
可选。CTE 结果集的列名。如果未指定，列名将从 SELECT 语句推导得出。

__*select_statement*__  
定义 CTE 结果集的查询。

## 返回值 {#return-values}

CTE 不直接返回值。它们定义可在主查询中引用的临时结果集。

* * *

## 示例 {#examples}

### 用于组织复杂查询的基本 CTE {#basic-cte-for-organizing-complex-queries}

CTE 可以将复杂查询拆分为具名的逻辑组成部分，从而简化查询。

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

### 使用 `UNION ALL` 合并多个来源的数据 {#combining-data-from-multiple-sources-with-union-all}

CTE 适合在执行分析之前合并多个来源的数据。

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

### 将 CTE 与窗口函数结合用于排名 {#using-ctes-with-window-functions-for-ranking}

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

### 在单个查询中使用多个 CTE {#multiple-ctes-in-a-single-query}

可以定义多个 CTE，以逗号分隔。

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

## 递归 CTE {#recursive-ctes}

递归 CTE 会引用自身，因此一条语句即可遍历深度事先未知的层次结构。递归项可以按目前已找到的行中的某一列连接 Provider 资源：每次迭代都会针对上一次迭代产生的行发送请求，直到某次迭代不再产生新行为止。递归 CTE 在 `v1.2.1028` 及之后的 StackQL 发布版本中可用；更早的发布版本会拒绝 `WITH RECURSIVE`。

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

### 规则 {#recursive-cte-rules}

- 递归 CTE 由一个锚点 `SELECT`、随后的 `UNION` 或 `UNION ALL` 以及一个递归 `SELECT` 组成。`ORDER BY` 和 `LIMIT` 应放在主查询中，而不是 CTE 定义中。
- 锚点不能引用该 CTE，递归项必须恰好引用它一次。
- `UNION` 会在各次迭代之间去除重复行，因此对包含环的数据进行遍历时，一旦不再出现新行就会停止。`UNION ALL` 保留所有行，包括重复行。
- CTE 名称后的列列表是可选的。如果提供，其列数必须与锚点相同。
- `RECURSIVE` 作用于整个 `WITH` 列表。可以同时定义多个递归 CTE 和普通 CTE，并且一个定义可以读取在它之前定义的 CTE。不支持两个相互引用的 CTE（相互递归），递归项也不能带有自己的 `WITH`。

### 生成序列 {#generating-a-series}

锚点产生 `1`，递归项在上一行的基础上加一，直到 `WHERE` 条件使其停止。该查询不需要 Provider，可用于快速检查语法：

```sql
WITH RECURSIVE nums(n) AS (
  SELECT 1 AS n
  UNION ALL
  SELECT n + 1 AS n FROM nums WHERE n < 4
)
SELECT n FROM nums;
```

结果为 `1`、`2`、`3` 和 `4` 这 4 行。

### 遍历 Google Cloud 资源层次结构 {#walking-a-google-cloud-resource-hierarchy}

Google Cloud 文件夹在组织之下最多可以嵌套 10 层。锚点以组织作为遍历的起点，递归项列出 `parent` 为上一次迭代中找到的容器的文件夹。`depth` 记录层级：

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

每一行都是一个可以包含项目的容器：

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

后续的 CTE 和主查询可以将更多资源连接到这些容器。以下查询列出该组织下每个项目中的每个 Cloud Storage 存储桶，无论文件夹深度如何。一旦找到某个项目，针对该项目的存储桶请求就会开始，同时文件夹遍历仍在继续（参阅[流式处理与物化](#streaming-and-materialization)）：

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

将组织 ID 替换为你自己的 ID，或者以 `'folders/<folder id>'` 作为锚点的起点，以清点一个文件夹子树。凭据需要具有在该范围内列出文件夹、项目和存储桶的权限。

对于没有子文件夹的容器或没有存储桶的项目，API 返回的响应中不含预期的列表，StackQL 会向诊断流写入一条消息，例如 `error processing response: unknown key folders`。返回的行是完整的，退出状态为 `0`。如需让这些消息不进入管道，可使用 [`--errfile`](/command-line-usage/global-flags) 将诊断信息发送到其他位置，例如：

```bash
stackql exec --output jsonl --errfile=/dev/null -i bucket-inventory.iql | jq .
```

### 遍历 AWS Organizations {#walking-aws-organizations}

AWS Organizations API 每次只列出一个父级下直接包含的组织单位（OU）和账号。这里的锚点读取组织的根，因此无需硬编码任何 ID，递归项列出目前已找到的每个 OU 之下的 OU。然后，主查询列出根和每个 OU 中的账号：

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

使用组织管理账号或委派管理员的凭据运行该查询。凭据由关系的 Provider 名称决定，而不是由行决定：遍历过程中找到的账号 ID 不会切换凭据。如需在一条语句中遍历两个组织，可将每个组织绑定到一个使用各自凭据的 [Provider 别名](/getting-started/provider-sessions#provider-aliases)，并在同一个 `WITH` 列表中为每个别名提供各自的递归 CTE。

### 限制 {#recursive-cte-limits}

递归 CTE 最多可以运行其递归项 1,024 次，最多可以产生 100,000 行，其中包括之后被 `UNION` 去除的重复行。需要更多次数或行数的查询会失败并报错 `omnisdk: recursive iteration limit 1024 exceeded` 或 `omnisdk: recursive row limit 100000 exceeded`。

主查询中的 `LIMIT` 不会停止递归。如果没有结束递归项的条件，下面被注释掉的查询会先返回 5 行，然后在递归达到迭代上限时失败：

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

应为每个递归项提供结束条件：对计数器使用 `WHERE`，或者使用不再找到子项的连接，如上面的层次结构遍历所示。

### 流式处理与物化 {#streaming-and-materialization}

默认情况下，主查询在递归仍在运行时读取递归 CTE 的行，每个阶段预读一行。依赖这些行的请求（例如上面的存储桶列表请求）会在遍历完成之前开始，`--output jsonl` 也会提前写出最初的结果行。[`--preview`](/command-line-usage/global-flags) 的 `recursiveRowsAhead` 键可以更改预读行数，例如 `--preview '{"recursiveRowsAhead": 4}'`。

被读取多次的递归 CTE（例如在主查询中与自身连接，或被后续两个 CTE 读取）会自动物化：递归在这些读取开始之前完成。

`recursive_materialize` [会话变量](/getting-started/session-variables)使每个递归查询都等待其递归成功完成后再开始主查询。在流式处理下，中途失败的递归已经将部分行传递到输出；设置 `recursive_materialize` 后，失败的递归不返回任何行，只返回错误：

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

该变量只接受 `true` 或 `false`，未设置时读取为 `false`，执行 `UNSET` 后恢复为 `false`。

### 通过 MCP 服务器 {#recursive-ctes-through-the-mcp-server}

[MCP 服务器](/command-line-usage/mcp)将 `WITH RECURSIVE` 语句分类为 `unknown`，因为在运行之前无法确定每次迭代的效果。`read_only` 拒绝该语句，`safe` 和 `delete_safe` 请求审批，`full_access` 运行该语句。

## 最佳实践 {#best-practices}

1. **使用 CTE 提高可读性**：将复杂查询拆分为具名的逻辑组成部分。
2. **与窗口函数结合使用**：CTE 与窗口函数配合良好，适用于高级分析。
3. **串联多个 CTE**：在后面的 CTE 中引用前面的 CTE，逐步构建复杂逻辑。
4. **考虑性能**：虽然 CTE 能提高可读性，但非常大的 CTE 可能影响性能。请使用实际的数据量进行测试。
5. **确保每个递归都会结束**：为每个递归项提供最终不再返回行的条件或连接；如果数据可能包含环，优先使用 `UNION`。

有关非递归 CTE 的更多信息，请参阅 [https://sqlite.org/lang_with.html](https://sqlite.org/lang_with.html)。
