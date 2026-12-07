---
title: WITH (CTEs)
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 클라우드 인벤토리
description: "StackQL의 WITH: 뒤에 이어지는 SELECT 문으로 범위가 한정된 이름 있는 임시 결과 집합인 공통 테이블 식(CTE)을 정의합니다."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

뒤에 이어지는 `SELECT` 문에서 사용할 공통 테이블 식(CTE)을 정의합니다. CTE는 쿼리가 실행되는 동안에만 존재하는, 이름이 지정된 임시 결과 집합 역할을 합니다.

참고 항목:
[[` SELECT `]](/language-spec/select)

* * *

## 구문 {#syntax}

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

## 인수 {#arguments}

__*RECURSIVE*__  
CTE가 자기 자신을 참조할 수 있게 하는 선택적 키워드로, 폴더 트리나 조직 단위 같은 계층적 데이터를 순회하는 쿼리에 사용합니다. StackQL `v1.2.1025` 이상에서 사용할 수 있습니다. [재귀 CTE](#recursive-ctes)를 참조하세요.

__*cte_name*__  
CTE에 할당되는 이름입니다. 이 이름은 주 쿼리에서 테이블처럼 참조할 수 있습니다.

__*column_name*__  
선택 사항입니다. CTE 결과 집합의 열 이름입니다. 지정하지 않으면 열 이름은 SELECT 문에서 파생됩니다.

__*select_statement*__  
CTE의 결과 집합을 정의하는 쿼리입니다.

## 반환 값 {#return-values}

CTE는 값을 직접 반환하지 않습니다. 주 쿼리에서 참조할 수 있는 임시 결과 집합을 정의합니다.

* * *

## 예제 {#examples}

### 복잡한 쿼리 구성을 위한 기본 CTE {#basic-cte-for-organizing-complex-queries}

CTE를 사용하면 복잡한 쿼리를 이름이 지정된 논리적 구성 요소로 나누어 단순화할 수 있습니다.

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

### `UNION ALL` 연산자를 사용한 여러 소스의 데이터 결합 {#combining-data-from-multiple-sources-with-union-all}

CTE는 분석을 수행하기 전에 여러 소스의 데이터를 결합하는 데 유용합니다.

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

### 순위 지정을 위한 CTE와 윈도우 함수 사용 {#using-ctes-with-window-functions-for-ranking}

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

### 단일 쿼리의 여러 CTE {#multiple-ctes-in-a-single-query}

쉼표로 구분하여 여러 CTE를 정의할 수 있습니다.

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

## 재귀 CTE {#recursive-ctes}

재귀 CTE는 자기 자신을 참조하므로, 하나의 문으로 깊이를 미리 알 수 없는 계층 구조를 순회할 수 있습니다. 재귀 항은 지금까지 찾은 행의 열을 기준으로 프로바이더 리소스를 조인할 수 있습니다. 각 반복은 이전 반복에서 생성된 행에 대한 요청을 보내며, 이 과정은 반복에서 새 행이 생성되지 않을 때까지 계속됩니다. 재귀 CTE는 StackQL `v1.2.1025` 이상에서 사용할 수 있으며, 이전 릴리스는 `WITH RECURSIVE` 문을 거부했습니다.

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

### 규칙 {#recursive-cte-rules}

- 재귀 CTE는 하나의 앵커 `SELECT` 문, `UNION` 또는 `UNION ALL` 연산자, 하나의 재귀 `SELECT` 문 순서로 구성됩니다. `ORDER BY` 절과 `LIMIT` 절은 CTE 정의가 아니라 주 쿼리에 넣습니다.
- 앵커는 CTE를 참조할 수 없으며, 재귀 항은 CTE를 정확히 한 번 참조해야 합니다.
- `UNION` 연산자는 여러 반복에 걸쳐 중복 행을 제거하므로, 순환이 포함된 데이터를 순회할 때 새 행이 더 이상 나타나지 않으면 순회가 멈춥니다. `UNION ALL` 연산자는 중복 행을 포함한 모든 행을 유지합니다.
- CTE 이름 뒤의 열 목록은 선택 사항입니다. 열 목록을 지정하는 경우 앵커와 같은 수의 열이 있어야 합니다.
- `RECURSIVE` 키워드는 `WITH` 목록 전체에 적용됩니다. 여러 재귀 CTE와 일반 CTE를 함께 정의할 수 있으며, 각 정의는 그 앞에 정의된 CTE를 읽을 수 있습니다. 서로를 참조하는 두 CTE(상호 재귀)는 지원되지 않으며, 재귀 항에는 자체 `WITH` 절을 포함할 수 없습니다.

### 수열 생성 {#generating-a-series}

앵커는 `1` 값을 생성하고, 재귀 항은 `WHERE` 조건이 중지할 때까지 이전 행에 1을 더합니다. 이 쿼리는 프로바이더가 필요 없으므로 구문을 빠르게 확인하는 데 사용할 수 있습니다.

```sql
WITH RECURSIVE nums(n) AS (
  SELECT 1 AS n
  UNION ALL
  SELECT n + 1 AS n FROM nums WHERE n < 4
)
SELECT n FROM nums;
```

결과는 `1`, `2`, `3`, `4`의 4개 행입니다.

### Google Cloud 리소스 계층 구조 순회 {#walking-a-google-cloud-resource-hierarchy}

Google Cloud 폴더는 조직 아래에 최대 10단계까지 중첩할 수 있습니다. 앵커는 조직을 순회의 시작점으로 지정하고, 재귀 항은 `parent` 값이 이전 반복에서 찾은 컨테이너인 폴더를 나열합니다. `depth` 열은 단계 수를 셉니다.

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

각 행은 프로젝트를 포함할 수 있는 컨테이너입니다.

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

뒤의 CTE와 주 쿼리는 컨테이너에 다른 리소스를 추가로 조인할 수 있습니다. 다음 쿼리는 폴더 깊이에 관계없이 조직 아래의 모든 프로젝트에 있는 모든 Cloud Storage 버킷을 나열합니다. 프로젝트에 대한 버킷 요청은 폴더 순회가 계속되는 동안 프로젝트를 찾는 즉시 시작됩니다([스트리밍 및 구체화](#streaming-and-materialization) 참조).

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

조직 ID를 사용자의 조직 ID로 바꾸거나, 하나의 폴더 하위 트리에 대한 인벤토리를 만들려면 앵커의 시작 값으로 `'folders/<folder id>'` 값을 지정하세요. 자격 증명에는 해당 범위에서 폴더, 프로젝트, 버킷을 나열할 권한이 필요합니다.

하위 폴더가 없는 컨테이너나 버킷이 없는 프로젝트에 대해서는 API가 예상한 목록이 없는 응답을 반환하며, StackQL은 `error processing response: unknown key folders` 같은 메시지를 진단 스트림에 기록합니다. 행은 완전하며 종료 상태는 `0`입니다. 이러한 메시지가 파이프라인에 섞이지 않게 하려면 [`--errfile`](/command-line-usage/global-flags) 플래그로 진단 메시지를 다른 곳으로 보내세요. 예를 들면 다음과 같습니다.

```bash
stackql exec --output jsonl --errfile=/dev/null -i bucket-inventory.iql | jq .
```

### AWS Organizations 순회 {#walking-aws-organizations}

AWS Organizations API는 한 번에 하나의 상위 항목 바로 아래에 있는 조직 단위(OU)와 계정을 나열합니다. 여기서 앵커는 조직 루트를 읽으므로 ID를 하드 코딩하지 않으며, 재귀 항은 지금까지 찾은 각 OU 아래의 OU를 나열합니다. 그런 다음 주 쿼리는 루트와 모든 OU에 있는 계정을 나열합니다.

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

이 쿼리는 조직의 관리 계정 또는 위임된 관리자의 자격 증명으로 실행하세요. 자격 증명은 행이 아니라 관계의 프로바이더 이름으로 선택됩니다. 순회 중에 찾은 계정 ID로 자격 증명이 전환되지는 않습니다. 하나의 문에서 두 조직을 순회하려면 각 조직을 자체 자격 증명이 있는 [프로바이더 별칭](/getting-started/provider-sessions#provider-aliases)에 바인딩하고, 같은 `WITH` 목록에서 각 별칭에 별도의 재귀 CTE를 지정하세요.

### 제한 {#recursive-cte-limits}

재귀 CTE는 재귀 항을 최대 1,024회 실행할 수 있으며, 나중에 `UNION` 연산자가 제거하는 중복 행을 포함하여 최대 100,000개 행을 생성할 수 있습니다. 이보다 많이 필요한 쿼리는 `omnisdk: recursive iteration limit 1024 exceeded` 또는 `omnisdk: recursive row limit 100000 exceeded` 오류로 실패합니다.

주 쿼리의 `LIMIT` 절은 재귀를 중지하지 않습니다. 재귀 항을 끝내는 조건이 없으면, 아래의 주석 처리된 쿼리는 5개 행을 반환한 다음 재귀가 반복 제한에 도달할 때 실패합니다.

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

모든 재귀 항에 재귀를 끝내는 조건을 지정하세요. 카운터에 대한 `WHERE` 조건이나, 위의 계층 구조 순회처럼 더 이상 하위 항목을 찾지 못하는 조인을 사용합니다.

### 스트리밍 및 구체화 {#streaming-and-materialization}

기본적으로 주 쿼리는 재귀가 아직 실행되는 동안 각 단계에서 1행씩 미리 읽으면서 재귀 CTE의 행을 읽습니다. 위의 버킷 나열처럼 이 행에 의존하는 요청은 순회가 완료되기 전에 시작되며, `--output jsonl` 플래그를 사용하면 첫 번째 결과 행이 일찍 기록됩니다. [`--preview`](/command-line-usage/global-flags) 플래그의 `recursiveRowsAhead` 키로 미리 읽기 양을 변경할 수 있습니다(예: `--preview '{"recursiveRowsAhead": 4}'`).

주 쿼리에서 자기 자신과 조인되거나 뒤의 두 CTE에서 읽히는 경우처럼 두 번 이상 읽히는 재귀 CTE는 자동으로 구체화됩니다. 즉, 이러한 읽기가 시작되기 전에 재귀가 완료됩니다.

`recursive_materialize` [세션 변수](/getting-started/session-variables)를 설정하면 모든 재귀 쿼리는 주 쿼리가 시작되기 전에 재귀가 성공적으로 완료될 때까지 기다립니다. 스트리밍에서는 중간에 실패한 재귀가 이미 출력에 행을 전달한 상태입니다. `recursive_materialize` 변수를 설정하면 실패한 재귀는 행 없이 오류만 반환합니다.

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

이 변수는 `true` 또는 `false` 값만 사용하며, 설정되지 않은 경우 `false`로 읽히고, `UNSET` 문을 실행하면 `false`로 돌아갑니다.

### MCP 서버를 통한 사용 {#recursive-ctes-through-the-mcp-server}

[MCP 서버](/command-line-usage/mcp)는 모든 반복의 효과를 실행 전에 확정할 수 없으므로 `WITH RECURSIVE` 문을 `unknown`으로 분류합니다. `read_only` 모드는 이 문을 거부하고, `safe` 모드와 `delete_safe` 모드는 승인을 요청하며, `full_access` 모드는 이 문을 실행합니다.

## 모범 사례 {#best-practices}

1. **가독성을 위한 CTE 사용**: 복잡한 쿼리를 이름이 지정된 논리적 구성 요소로 나눕니다.
2. **윈도우 함수와 결합**: CTE는 윈도우 함수와 함께 사용하면 고급 분석에 효과적입니다.
3. **여러 CTE 연결**: 뒤의 CTE에서 앞의 CTE를 참조하여 복잡한 로직을 단계별로 구성합니다.
4. **성능 고려**: CTE는 가독성을 높이지만 매우 큰 CTE는 성능에 영향을 줄 수 있습니다. 실제 데이터 양으로 테스트하세요.
5. **모든 재귀 종료**: 각 재귀 항에 결국 행을 반환하지 않게 되는 조건이나 조인을 지정하고, 데이터에 순환이 포함될 수 있으면 `UNION` 연산자를 우선 사용합니다.

비재귀 CTE에 대한 자세한 내용은 [https://sqlite.org/lang_with.html](https://sqlite.org/lang_with.html) 문서를 참조하세요.
