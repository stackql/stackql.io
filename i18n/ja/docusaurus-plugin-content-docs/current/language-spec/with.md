---
title: WITH (CTEs)
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - クラウドインベントリ
description: "StackQL の WITH：直後に続く SELECT 文をスコープとする、名前付きの一時的な結果セットである共通テーブル式（CTE）を定義します。"
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

直後に続く `SELECT` 文で使用する共通テーブル式（CTE）を定義します。CTE は、クエリの実行中にのみ存在する、名前付きの一時的な結果セットとして機能します。

関連項目：
[[` SELECT `]](/language-spec/select)

* * *

## 構文 {#syntax}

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

## 引数 {#arguments}

__*RECURSIVE*__  
CTE が自身を参照できるようにする省略可能なキーワードです。フォルダーツリーや組織単位などの階層データを走査するクエリに使用します。StackQL `v1.2.1025` 以降で利用できます。[再帰 CTE](#recursive-ctes) を参照してください。

__*cte_name*__  
CTE に割り当てる名前です。この名前は、メインクエリでテーブルと同じように参照できます。

__*column_name*__  
省略可能。CTE の結果セットの列名です。指定しない場合、列名は SELECT 文から導出されます。

__*select_statement*__  
CTE の結果セットを定義するクエリです。

## 戻り値 {#return-values}

CTE は値を直接返しません。メインクエリで参照できる一時的な結果セットを定義します。

* * *

## 例 {#examples}

### 複雑なクエリを整理するための基本的な CTE {#basic-cte-for-organizing-complex-queries}

CTE を使用すると、複雑なクエリを名前付きの論理的な構成要素に分割して簡素化できます。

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

### `UNION ALL` で複数のソースのデータを組み合わせる {#combining-data-from-multiple-sources-with-union-all}

CTE は、分析を行う前に複数のソースのデータを組み合わせる場合に便利です。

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

### ウィンドウ関数と CTE を使用した順位付け {#using-ctes-with-window-functions-for-ranking}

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

### 1 つのクエリ内の複数の CTE {#multiple-ctes-in-a-single-query}

複数の CTE をカンマで区切って定義できます。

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

## 再帰 CTE {#recursive-ctes}

再帰 CTE は自身を参照するため、深さが事前にわからない階層を 1 つの文でたどることができます。再帰項では、それまでに見つかった行の列でプロバイダーのリソースを結合できます。各反復は、前の反復で生成された行に対するリクエストを送信し、新しい行を生成しない反復に達するまで続きます。再帰 CTE は StackQL `v1.2.1025` 以降で利用できます。それより前のリリースでは `WITH RECURSIVE` は拒否されていました。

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

### ルール {#recursive-cte-rules}

- 再帰 CTE は、1 つのアンカーの `SELECT`、`UNION` または `UNION ALL`、1 つの再帰の `SELECT` の順で構成されます。`ORDER BY` と `LIMIT` は CTE の定義ではなく、メインクエリに記述します。
- アンカーは CTE を参照できず、再帰項は CTE をちょうど 1 回参照する必要があります。
- `UNION` は反復をまたいで重複行を取り除くため、循環を含むデータをたどる場合も、新しい行が現れなくなった時点で停止します。`UNION ALL` は重複を含むすべての行を保持します。
- CTE 名の後の列リストは省略可能です。指定する場合は、アンカーと同じ数の列が必要です。
- `RECURSIVE` は `WITH` リスト全体に適用されます。複数の再帰 CTE と通常の CTE を一緒に定義でき、各定義はそれより前に定義された CTE を読み取れます。互いを参照する 2 つの CTE（相互再帰）はサポートされておらず、再帰項は独自の `WITH` を持つことができません。

### 連番の生成 {#generating-a-series}

アンカーは `1` を生成し、再帰項は `WHERE` 条件によって停止するまで前の行に 1 を加えます。このクエリはプロバイダーを必要としないため、構文を手早く確認できます：

```sql
WITH RECURSIVE nums(n) AS (
  SELECT 1 AS n
  UNION ALL
  SELECT n + 1 AS n FROM nums WHERE n < 4
)
SELECT n FROM nums;
```

結果は `1`、`2`、`3`、`4` の 4 行です。

### Google Cloud のリソース階層の走査 {#walking-a-google-cloud-resource-hierarchy}

Google Cloud のフォルダーは、組織の下に最大 10 階層までネストできます。アンカーは組織を起点として走査を開始し、再帰項は、前の反復で見つかったコンテナーを `parent` に持つフォルダーを一覧表示します。`depth` は階層の深さを数えます：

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

各行は、プロジェクトを格納できるコンテナーです：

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

後続の CTE とメインクエリでは、コンテナーにさらにリソースを結合できます。次のクエリは、フォルダーの深さにかかわらず、組織配下のすべてのプロジェクトにあるすべての Cloud Storage バケットを一覧表示します。プロジェクトのバケットに対するリクエストは、フォルダーの走査が続いている間も、そのプロジェクトが見つかるとすぐに開始されます（[ストリーミングとマテリアライズ](#streaming-and-materialization)を参照）：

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

組織 ID は実際の ID に置き換えてください。1 つのフォルダーのサブツリーのインベントリを作成するには、アンカーの起点に `'folders/<folder id>'` を指定します。認証情報には、そのスコープでフォルダー、プロジェクト、バケットを一覧表示する権限が必要です。

サブフォルダーのないコンテナーやバケットのないプロジェクトに対しては、API は想定されるリストを含まないレスポンスを返します。その場合、StackQL は `error processing response: unknown key folders` などのメッセージを診断ストリームに書き込みます。行は完全で、終了ステータスは `0` です。これらのメッセージをパイプラインに含めないようにするには、[`--errfile`](/command-line-usage/global-flags) で診断情報を別の出力先に送ります。たとえば次のようにします：

```bash
stackql exec --output jsonl --errfile=/dev/null -i bucket-inventory.iql | jq .
```

### AWS Organizations の走査 {#walking-aws-organizations}

AWS Organizations の API は、一度に 1 つの親の直下にある組織単位（OU）とアカウントを一覧表示します。ここでは、アンカーが組織のルートを読み取るため、ID をハードコードする必要はありません。再帰項は、それまでに見つかった各 OU の下にある OU を一覧表示します。続いてメインクエリが、ルートとすべての OU にあるアカウントを一覧表示します：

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

このクエリは、組織の管理アカウントまたは委任管理者の認証情報で実行してください。認証情報は行ではなくリレーションのプロバイダー名によって選択されます。走査中に見つかったアカウント ID によって認証情報が切り替わることはありません。1 つの文で 2 つの組織をたどるには、それぞれを独自の認証情報を持つ[プロバイダーエイリアス](/getting-started/provider-sessions#provider-aliases)にバインドし、同じ `WITH` リスト内で各エイリアスに独自の再帰 CTE を割り当てます。

### 制限 {#recursive-cte-limits}

再帰 CTE が再帰項を実行できるのは最大 1,024 回で、生成できる行は、後で `UNION` によって取り除かれる重複を含めて最大 100,000 行です。それ以上を必要とするクエリは、`omnisdk: recursive iteration limit 1024 exceeded` または `omnisdk: recursive row limit 100000 exceeded` で失敗します。

メインクエリの `LIMIT` では再帰は停止しません。再帰項を終了させる条件がない場合、次のコメントアウトされたクエリは 5 行を返した後、再帰が反復の上限に達した時点で失敗します：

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

すべての再帰項には、再帰を終了させる条件を指定してください。カウンターに対する `WHERE`、または上記の階層の走査のように、それ以上子が見つからなくなる結合です。

### ストリーミングとマテリアライズ {#streaming-and-materialization}

デフォルトでは、メインクエリは再帰の実行中に再帰 CTE の行を読み取り、各段階で 1 行を先読みします。上記のバケットの一覧表示など、これらの行に依存するリクエストは走査の完了前に開始され、`--output jsonl` は最初の結果行を早い段階で書き込みます。[`--preview`](/command-line-usage/global-flags) の `recursiveRowsAhead` キーで先読みの量を変更できます。たとえば `--preview '{"recursiveRowsAhead": 4}'` のように指定します。

メインクエリで自身と結合される場合や、後続の 2 つの CTE から読み取られる場合など、複数回読み取られる再帰 CTE は自動的にマテリアライズされます。つまり、それらの読み取りが始まる前に再帰が完了します。

`recursive_materialize` [セッション変数](/getting-started/session-variables)を設定すると、すべての再帰クエリは、再帰が正常に完了するのを待ってからメインクエリを開始します。ストリーミングでは、途中で失敗した再帰はすでに行を出力に渡しています。`recursive_materialize` を設定すると、失敗した再帰は行を返さず、エラーのみを返します：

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

この変数が受け付ける値は `true` または `false` のみです。設定されていない場合は `false` として読み取られ、`UNSET` で `false` に戻ります。

### MCP サーバー経由での使用 {#recursive-ctes-through-the-mcp-server}

[MCP サーバー](/command-line-usage/mcp)は、`WITH RECURSIVE` 文を `unknown` に分類します。各反復の効果を実行前に確定できないためです。`read_only` はこれを拒否し、`safe` と `delete_safe` は承認を求め、`full_access` は実行します。

## ベストプラクティス {#best-practices}

1. **読みやすさのために CTE を使用する**：複雑なクエリを名前付きの論理的な構成要素に分割します。
2. **ウィンドウ関数と組み合わせる**：CTE はウィンドウ関数と相性がよく、高度な分析に役立ちます。
3. **複数の CTE を連鎖させる**：後の CTE で前の CTE を参照し、複雑なロジックを段階的に組み立てます。
4. **パフォーマンスを考慮する**：CTE は読みやすさを向上させますが、非常に大きな CTE はパフォーマンスに影響する場合があります。実際のデータ量でテストしてください。
5. **すべての再帰を終了させる**：各再帰項には、最終的に行を返さなくなる条件または結合を指定し、データに循環が含まれる可能性がある場合は `UNION` を優先します。

再帰でない CTE の詳細については、[https://sqlite.org/lang_with.html](https://sqlite.org/lang_with.html) を参照してください。
