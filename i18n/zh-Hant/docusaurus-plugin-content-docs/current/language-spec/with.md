---
title: WITH (CTEs)
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 雲端資源清單
description: "StackQL 中的 WITH：定義通用資料表運算式（CTE），即範圍限於其後 SELECT 陳述式的暫時具名結果集。"
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

定義通用資料表運算式（CTE），供其後的 `SELECT` 陳述式使用。CTE 的作用如同暫時的具名結果集，只在查詢執行期間存在。

另請參閱：
[[` SELECT `]](/language-spec/select)

* * *

## 語法 {#syntax}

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

## 引數 {#arguments}

__*RECURSIVE*__  
選用的關鍵字，可讓 CTE 參照自身，用於走訪資料夾樹狀結構或組織單位等階層式資料的查詢。StackQL `v1.2.1025` 及更新的發行版本提供此功能；請參閱[遞迴 CTE](#recursive-ctes)。

__*cte_name*__  
指派給 CTE 的名稱。在主查詢中可以像參照資料表一樣參照此名稱。

__*column_name*__  
選用。CTE 結果集的資料行名稱。若未指定，資料行名稱會從 SELECT 陳述式衍生。

__*select_statement*__  
定義 CTE 結果集的查詢。

## 傳回值 {#return-values}

CTE 不會直接傳回值。CTE 定義的是可在主查詢中參照的暫時結果集。

* * *

## 範例 {#examples}

### 使用基本 CTE 組織複雜查詢 {#basic-cte-for-organizing-complex-queries}

CTE 可以將複雜查詢拆分為合乎邏輯的具名元件，藉此簡化查詢。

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

### 使用 `UNION ALL` 合併多個來源的資料 {#combining-data-from-multiple-sources-with-union-all}

CTE 適合在執行分析之前合併多個來源的資料。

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

### 搭配視窗函式使用 CTE 進行排名 {#using-ctes-with-window-functions-for-ranking}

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

### 在單一查詢中使用多個 CTE {#multiple-ctes-in-a-single-query}

您可以定義多個 CTE，並以逗號分隔。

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

## 遞迴 CTE {#recursive-ctes}

遞迴 CTE 會參照自身，因此單一陳述式就能走訪事先不知道深度的階層。遞迴項可以依據目前已找到之資料列的某個資料行聯結 Provider 資源：每次反覆運算都會為前一次反覆運算產生的資料列傳送要求，直到某次反覆運算不再產生新的資料列為止。StackQL `v1.2.1025` 及更新的發行版本提供遞迴 CTE；較早的發行版本會拒絕 `WITH RECURSIVE`。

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

### 規則 {#recursive-cte-rules}

- 遞迴 CTE 由一個錨點 `SELECT`、接著 `UNION` 或 `UNION ALL`、再接著一個遞迴 `SELECT` 組成。`ORDER BY` 和 `LIMIT` 應放在主查詢中，而不是 CTE 定義中。
- 錨點不能參照該 CTE，而遞迴項必須恰好參照它一次。
- `UNION` 會移除各次反覆運算之間的重複資料列，因此走訪含有循環的資料時，一旦不再出現新的資料列就會停止。`UNION ALL` 會保留每個資料列，包括重複的資料列。
- CTE 名稱後的資料行清單為選用。若有提供，其資料行數必須與錨點相同。
- `RECURSIVE` 適用於整個 `WITH` 清單。可以同時定義多個遞迴 CTE 和一般 CTE，且定義可以讀取在它之前定義的 CTE。不支援兩個互相參照的 CTE（相互遞迴），遞迴項也不能帶有自己的 `WITH`。

### 產生數列 {#generating-a-series}

錨點產生 `1`，遞迴項則將前一個資料列加一，直到 `WHERE` 條件使其停止。此查詢不需要任何 Provider，可用來快速檢查語法：

```sql
WITH RECURSIVE nums(n) AS (
  SELECT 1 AS n
  UNION ALL
  SELECT n + 1 AS n FROM nums WHERE n < 4
)
SELECT n FROM nums;
```

結果是 `1`、`2`、`3` 和 `4` 四個資料列。

### 走訪 Google Cloud 資源階層 {#walking-a-google-cloud-resource-hierarchy}

Google Cloud 資料夾最多可以在組織之下巢狀十層。錨點以組織作為走訪的起點，遞迴項則列出 `parent` 為前一次反覆運算所找到之容器的資料夾。`depth` 用來計算層數：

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

每個資料列都是可以容納專案的容器：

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

後續的 CTE 和主查詢可以將更多資源聯結到這些容器。此查詢會列出組織下每個專案中的每個 Cloud Storage 儲存貯體，不論資料夾深度為何。一旦找到某個專案，就會開始傳送該專案的儲存貯體要求，同時資料夾走訪仍會繼續（請參閱[串流與具體化](#streaming-and-materialization)）：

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

請將組織 ID 取代為您自己的 ID，或以 `'folders/<folder id>'` 作為錨點的起點，以建立單一資料夾子樹的資源清單。憑證需要在該範圍內列出資料夾、專案和儲存貯體的權限。

對於沒有子資料夾的容器或沒有儲存貯體的專案，API 會傳回不含預期清單的回應，而 StackQL 會將 `error processing response: unknown key folders` 之類的訊息寫入診斷串流。資料列是完整的，結束狀態為 `0`。若要讓這些訊息不進入管線，請使用 [`--errfile`](/command-line-usage/global-flags) 將診斷資訊傳送到其他位置，例如：

```bash
stackql exec --output jsonl --errfile=/dev/null -i bucket-inventory.iql | jq .
```

### 走訪 AWS Organizations {#walking-aws-organizations}

AWS Organizations API 一次只會列出單一父項正下方的組織單位（OU）和帳戶。此處的錨點會讀取組織根，因此不需要硬式編碼任何 ID，而遞迴項會列出目前已找到之每個 OU 下的 OU。接著，主查詢會列出根和每個 OU 中的帳戶：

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

請使用組織管理帳戶或委派管理員的憑證執行此查詢。憑證是依據關聯的 Provider 名稱選擇，而不是依據資料列：走訪期間找到的帳戶 ID 不會切換憑證。若要在一個陳述式中走訪兩個組織，請將每個組織繫結到具有自己憑證的 [Provider 別名](/getting-started/provider-sessions#provider-aliases)，並在同一個 `WITH` 清單中為每個別名提供各自的遞迴 CTE。

### 限制 {#recursive-cte-limits}

遞迴 CTE 最多可執行其遞迴項 1,024 次，最多可產生 100,000 個資料列（包括之後由 `UNION` 移除的重複資料列）。需要更多的查詢會以 `omnisdk: recursive iteration limit 1024 exceeded` 或 `omnisdk: recursive row limit 100000 exceeded` 失敗。

主查詢中的 `LIMIT` 不會停止遞迴。如果沒有結束遞迴項的條件，下方註解掉的查詢會傳回其五個資料列，然後在遞迴達到反覆運算限制時失敗：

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

請為每個遞迴項提供結束它的條件：對計數器使用 `WHERE`，或使用找不到更多子項的聯結，如上方的階層走訪範例。

### 串流與具體化 {#streaming-and-materialization}

根據預設，主查詢會在遞迴仍在執行時讀取遞迴 CTE 的資料列，每個階段預先讀取一個資料列。相依於這些資料列的要求（例如上方的儲存貯體清單）會在走訪完成之前開始，而 `--output jsonl` 會提早寫出第一批結果資料列。[`--preview`](/command-line-usage/global-flags) 的 `recursiveRowsAhead` 鍵可變更預先讀取量，例如 `--preview '{"recursiveRowsAhead": 4}'`。

讀取超過一次的遞迴 CTE（例如在主查詢中與自身聯結，或由兩個後續的 CTE 讀取）會自動具體化：遞迴會在這些讀取開始之前完成。

`recursive_materialize` [工作階段變數](/getting-started/session-variables)會讓每個遞迴查詢等待其遞迴成功完成後，才開始主查詢。使用串流時，中途失敗的遞迴已將資料列傳遞到輸出；設定 `recursive_materialize` 時，失敗的遞迴不會傳回任何資料列，只會傳回錯誤：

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

此變數只接受 `true` 或 `false`，未設定時讀取為 `false`，並會以 `UNSET` 回到 `false`。

### 透過 MCP 伺服器 {#recursive-ctes-through-the-mcp-server}

[MCP 伺服器](/command-line-usage/mcp)會將 `WITH RECURSIVE` 陳述式分類為 `unknown`，因為無法在執行之前確定每次反覆運算的效果。`read_only` 會拒絕它，`safe` 和 `delete_safe` 會要求核准，`full_access` 則會執行它。

## 最佳做法 {#best-practices}

1. **使用 CTE 提升可讀性**：將複雜查詢拆分為合乎邏輯的具名元件。
2. **與視窗函式結合**：CTE 與視窗函式搭配良好，適合進行進階分析。
3. **串接多個 CTE**：在後面的 CTE 中參照前面的 CTE，逐步建構複雜的邏輯。
4. **考量效能**：雖然 CTE 能提升可讀性，但非常大的 CTE 可能影響效能。請以您實際的資料量進行測試。
5. **結束每個遞迴**：為每個遞迴項提供最終不會傳回任何資料列的條件或聯結，並在資料可能包含循環時優先使用 `UNION`。

如需非遞迴 CTE 的詳細資訊，請參閱 [https://sqlite.org/lang_with.html](https://sqlite.org/lang_with.html)。
