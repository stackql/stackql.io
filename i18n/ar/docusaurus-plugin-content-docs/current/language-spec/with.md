---
title: WITH (CTE)
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - جرد الموارد السحابية
description: "WITH في StackQL: تعريف تعبيرات الجداول الشائعة (CTE)، وهي مجموعات نتائج مؤقتة مسماة يقتصر نطاقها على جملة SELECT التي تليها."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

تحدد تعبير جدول شائع (CTE) لاستخدامه في جملة `SELECT` التي تليه. تعمل تعبيرات CTE كمجموعات نتائج مؤقتة مسماة لا توجد إلا طوال مدة الاستعلام.

راجع أيضًا:
[[` SELECT `]](/language-spec/select)

* * *

## بناء الجملة {#syntax}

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

## الوسيطات {#arguments}

__*RECURSIVE*__  
كلمة أساسية اختيارية تتيح لتعبير CTE الإشارة إلى نفسه، للاستعلامات التي تجتاز بيانات هرمية مثل أشجار المجلدات أو الوحدات التنظيمية.  متاحة في StackQL من الإصدار `v1.2.1025` فصاعدًا؛ راجع [تعبيرات CTE العودية](#recursive-ctes).

__*cte_name*__  
الاسم المعين لتعبير CTE. يمكن الإشارة إلى هذا الاسم في الاستعلام الرئيسي كأنه جدول.

__*column_name*__  
اختياري. أسماء الأعمدة لمجموعة نتائج تعبير CTE. إذا لم تحددها، تؤخذ أسماء الأعمدة من جملة SELECT.

__*select_statement*__  
الاستعلام الذي يحدد مجموعة نتائج تعبير CTE.

## القيمة المرجعة {#return-values}

لا تعيد تعبيرات CTE أي قيم بشكل مباشر. بل تحدد مجموعات نتائج مؤقتة يمكن الإشارة إليها في الاستعلام الرئيسي.

* * *

## أمثلة {#examples}

### تعبير CTE أساسي لتنظيم الاستعلامات المعقدة {#basic-cte-for-organizing-complex-queries}

يمكن لتعبير CTE تبسيط الاستعلامات المعقدة بتقسيمها إلى مكونات منطقية مسماة.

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

### الجمع بين بيانات من مصادر متعددة باستخدام `UNION ALL` {#combining-data-from-multiple-sources-with-union-all}

تفيد تعبيرات CTE في الجمع بين البيانات من مصادر متعددة قبل إجراء التحليل.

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

### استخدام تعبيرات CTE مع دوال النافذة للترتيب {#using-ctes-with-window-functions-for-ranking}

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

### تعبيرات CTE متعددة في استعلام واحد {#multiple-ctes-in-a-single-query}

يمكنك تعريف عدة تعبيرات CTE مفصولة بفواصل.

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

## تعبيرات CTE العودية {#recursive-ctes}

يشير تعبير CTE العودي إلى نفسه، لذا يمكن لجملة واحدة اجتياز تسلسل هرمي لا يُعرف عمقه مسبقًا.  يمكن للجزء العودي ربط مورد موفر على عمود من الصفوف التي تم العثور عليها حتى الآن: يرسل كل تكرار طلبات للصفوف التي أنتجها التكرار السابق، حتى لا ينتج التكرار أي صفوف جديدة.  تعبيرات CTE العودية متاحة في StackQL من الإصدار `v1.2.1025` فصاعدًا؛ وكانت الإصدارات السابقة ترفض `WITH RECURSIVE`.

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

### القواعد {#recursive-cte-rules}

- يتكون تعبير CTE العودي من جملة `SELECT` واحدة لجزء الارتساء، ثم `UNION` أو `UNION ALL`، ثم جملة `SELECT` عودية واحدة.  مكان `ORDER BY` و`LIMIT` هو الاستعلام الرئيسي، لا تعريف تعبير CTE.
- لا يمكن لجزء الارتساء الإشارة إلى تعبير CTE، ويجب أن يشير إليه الجزء العودي مرة واحدة بالضبط.
- يزيل `UNION` الصفوف المكررة عبر التكرارات، لذا يتوقف اجتياز بيانات تحتوي على حلقة بمجرد توقف ظهور صفوف جديدة.  ويحتفظ `UNION ALL` بكل صف، بما في ذلك الصفوف المكررة.
- قائمة الأعمدة بعد اسم تعبير CTE اختيارية.  وعند وجودها، يجب أن يكون عدد أعمدتها مساويًا لعدد أعمدة جزء الارتساء.
- تنطبق الكلمة الأساسية `RECURSIVE` على قائمة `WITH` بأكملها.  يمكن تعريف عدة تعبيرات CTE عودية وتعبيرات CTE عادية معًا، ويمكن للتعريف قراءة تعبيرات CTE المعرفة قبله.  لا يُدعم تعبيرا CTE يشير كل منهما إلى الآخر (العودية المتبادلة)، ولا يمكن أن يحمل الجزء العودي عبارة `WITH` خاصة به.

### إنشاء سلسلة أرقام {#generating-a-series}

ينتج جزء الارتساء القيمة `1`، ويضيف الجزء العودي واحدًا إلى الصف السابق حتى يوقفه شرط `WHERE`.  لا يحتاج الاستعلام إلى موفر، وهو طريقة سريعة للتحقق من بناء الجملة:

```sql
WITH RECURSIVE nums(n) AS (
  SELECT 1 AS n
  UNION ALL
  SELECT n + 1 AS n FROM nums WHERE n < 4
)
SELECT n FROM nums;
```

النتيجة هي الصفوف الأربعة `1` و`2` و`3` و`4`.

### اجتياز التسلسل الهرمي لموارد Google Cloud {#walking-a-google-cloud-resource-hierarchy}

يمكن أن تتداخل المجلدات في Google Cloud حتى عشرة مستويات تحت المؤسسة.  يبدأ جزء الارتساء الاجتياز بالمؤسسة، ويسرد الجزء العودي المجلدات التي يكون الحقل `parent` فيها حاوية موارد تم العثور عليها في التكرار السابق.  يحسب العمود `depth` المستويات:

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

كل صف حاوية موارد يمكن أن تضم مشاريع:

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

يمكن لتعبير CTE لاحق وللاستعلام الرئيسي ربط موارد أخرى بحاويات الموارد.  يسرد هذا الاستعلام كل حاوية Cloud Storage في كل مشروع تحت المؤسسة، على أي عمق من المجلدات.  تبدأ طلبات حاويات Cloud Storage لمشروع ما بمجرد العثور على المشروع، بينما يستمر اجتياز المجلدات (راجع [البث والتجسيد](#streaming-and-materialization)):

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

استبدل معرف المؤسسة بمعرف مؤسستك، أو ابدأ جزء الارتساء بالقيمة `'folders/<folder id>'` لجرد الشجرة الفرعية لمجلد واحد.  تحتاج بيانات الاعتماد إلى إذن بسرد المجلدات والمشاريع والحاويات في ذلك النطاق.

بالنسبة إلى حاوية الموارد التي لا تحتوي على مجلدات فرعية، أو المشروع الذي لا يحتوي على حاويات، تعيد واجهة API استجابة بدون القائمة المتوقعة، ويكتب StackQL رسالة مثل `error processing response: unknown key folders` في تدفق التشخيص.  الصفوف مكتملة وحالة الخروج `0`.  لإبعاد هذه الرسائل عن خط الأنابيب، أرسل رسائل التشخيص إلى وجهة أخرى باستخدام [`--errfile`](/command-line-usage/global-flags)، على سبيل المثال:

```bash
stackql exec --output jsonl --errfile=/dev/null -i bucket-inventory.iql | jq .
```

### اجتياز AWS Organizations {#walking-aws-organizations}

تسرد واجهة AWS Organizations API الوحدات التنظيمية (OU) والحسابات الموجودة مباشرة تحت أصل واحد في كل مرة.  هنا يقرأ جزء الارتساء جذر المؤسسة، فلا حاجة إلى كتابة أي معرف بشكل ثابت، ويسرد الجزء العودي الوحدات التنظيمية الموجودة تحت كل وحدة تنظيمية تم العثور عليها حتى الآن.  ثم يسرد الاستعلام الرئيسي الحسابات الموجودة في الجذر وفي كل وحدة تنظيمية:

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

شغّله باستخدام بيانات اعتماد حساب الإدارة في المؤسسة أو حساب مسؤول مفوض.  يتم اختيار بيانات الاعتماد حسب اسم موفر العلاقة، لا حسب الصفوف: لا يؤدي معرف حساب يتم العثور عليه أثناء الاجتياز إلى تبديل بيانات الاعتماد.  لاجتياز مؤسستين في جملة واحدة، اربط كلًا منهما بـ [اسم مستعار لموفر](/getting-started/provider-sessions#provider-aliases) له بيانات اعتماده الخاصة، وخصص لكل اسم مستعار تعبير CTE عوديًا خاصًا به في قائمة `WITH` نفسها.

### الحدود {#recursive-cte-limits}

يمكن لتعبير CTE العودي تشغيل جزئه العودي 1,024 مرة على الأكثر، وإنتاج 100,000 صف على الأكثر، بما في ذلك الصفوف المكررة التي يزيلها `UNION` لاحقًا.  يفشل الاستعلام الذي يحتاج إلى أكثر من ذلك مع الخطأ `omnisdk: recursive iteration limit 1024 exceeded` أو `omnisdk: recursive row limit 100000 exceeded`.

لا يوقف `LIMIT` في الاستعلام الرئيسي العودية.  بدون شرط ينهي الجزء العودي، يعيد الاستعلام الموجود داخل كتلة التعليق أدناه صفوفه الخمسة ثم يفشل عندما تبلغ العودية حد التكرارات:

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

أعط كل جزء عودي شرطًا ينهيه: عبارة `WHERE` على عداد، أو عملية ربط لا تجد مزيدًا من العناصر الفرعية، كما في عمليات اجتياز التسلسل الهرمي أعلاه.

### البث والتجسيد {#streaming-and-materialization}

افتراضيًا، يقرأ الاستعلام الرئيسي صفوف تعبير CTE العودي بينما لا تزال العودية قيد التشغيل، مع قراءة مسبقة لصف واحد في كل مرحلة.  تبدأ الطلبات التي تعتمد على تلك الصفوف، مثل سرد الحاويات أعلاه، قبل اكتمال الاجتياز، ويكتب `--output jsonl` أول صفوف النتائج مبكرًا.  يغير المفتاح `recursiveRowsAhead` في العلامة [`--preview`](/command-line-usage/global-flags) القراءة المسبقة، على سبيل المثال `--preview '{"recursiveRowsAhead": 4}'`.

يتم تجسيد تعبير CTE العودي الذي تتم قراءته أكثر من مرة تلقائيًا، على سبيل المثال عند ربطه بنفسه في الاستعلام الرئيسي أو قراءته من تعبيري CTE لاحقين: تكتمل العودية قبل بدء عمليات القراءة تلك.

يجعل [متغير الجلسة](/getting-started/session-variables) `recursive_materialize` كل استعلام عودي ينتظر اكتمال عوديته بنجاح قبل بدء الاستعلام الرئيسي.  مع البث، تكون العودية التي تفشل في منتصفها قد مررت صفوفًا إلى الإخراج بالفعل؛ ومع تعيين `recursive_materialize`، لا تعيد العودية الفاشلة أي صفوف، بل الخطأ فقط:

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

لا يقبل المتغير إلا `true` أو `false`، ويُقرأ بالقيمة `false` عندما لا يكون معينًا، ويعود إلى `false` باستخدام `UNSET`.

### عبر خادم MCP {#recursive-ctes-through-the-mcp-server}

يصنف [خادم MCP](/command-line-usage/mcp) جملة `WITH RECURSIVE` على أنها `unknown`، لأنه لا يمكن تحديد أثر كل تكرار قبل تشغيله.  يرفضها الوضع `read_only`، ويطلب الوضعان `safe` و`delete_safe` الموافقة، ويشغلها الوضع `full_access`.

## أفضل الممارسات {#best-practices}

1. **استخدم تعبيرات CTE لتحسين قابلية القراءة**: قسّم الاستعلامات المعقدة إلى مكونات منطقية مسماة.
2. **اجمع بينها وبين دوال النافذة**: تعمل تعبيرات CTE جيدًا مع دوال النافذة في التحليلات المتقدمة.
3. **اربط عدة تعبيرات CTE في سلسلة**: أشر إلى تعبيرات CTE السابقة في التعبيرات اللاحقة لبناء منطق معقد خطوة بخطوة.
4. **ضع الأداء في الحسبان**: رغم أن تعبيرات CTE تحسن قابلية القراءة، فإن تعبيرات CTE الكبيرة جدًا قد تؤثر في الأداء. اختبر باستخدام أحجام بياناتك الفعلية.
5. **ضع نهاية لكل عودية**: أعط كل جزء عودي شرطًا أو عملية ربط لا تعيد في النهاية أي صفوف، وفضّل `UNION` عندما يمكن أن تحتوي البيانات على حلقات.

لمزيد من المعلومات حول تعبيرات CTE غير العودية، راجع [https://sqlite.org/lang_with.html](https://sqlite.org/lang_with.html).
