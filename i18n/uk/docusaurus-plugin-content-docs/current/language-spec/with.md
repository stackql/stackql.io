---
title: WITH (CTE)
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - інвентаризація хмарних ресурсів
description: "WITH у StackQL: визначення загальних табличних виразів (CTE) - тимчасових іменованих наборів результатів, що діють у межах наступної за ними інструкції SELECT."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

Визначає загальний табличний вираз (CTE) для використання в інструкції `SELECT`, що йде за ним. CTE діють як тимчасові іменовані набори результатів, які існують лише протягом виконання запиту.

Див. також:
[[` SELECT `]](/language-spec/select)

* * *

## Синтаксис {#syntax}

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

## Аргументи {#arguments}

__*RECURSIVE*__  
Необов'язкове ключове слово, що дає змогу CTE посилатися на самого себе в запитах, які обходять ієрархічні дані, як-от дерева папок або організаційні підрозділи.  Доступно в StackQL `v1.2.1028` і новіших версіях; див. [Рекурсивні CTE](#recursive-ctes).

__*cte_name*__  
Ім'я, присвоєне CTE. На це ім'я можна посилатися в основному запиті так, ніби це таблиця.

__*column_name*__  
Необов'язковий. Імена стовпців для набору результатів CTE. Якщо їх не вказано, імена стовпців визначаються з інструкції SELECT.

__*select_statement*__  
Запит, що визначає набір результатів CTE.

## Значення, що повертається {#return-values}

CTE не повертають значень безпосередньо. Вони визначають тимчасові набори результатів, на які можна посилатися в основному запиті.

* * *

## Приклади {#examples}

### Простий CTE для впорядкування складних запитів {#basic-cte-for-organizing-complex-queries}

CTE може спростити складні запити, розбиваючи їх на логічні іменовані компоненти.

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

### Об'єднання даних із кількох джерел за допомогою `UNION ALL` {#combining-data-from-multiple-sources-with-union-all}

CTE корисні для об'єднання даних із кількох джерел перед виконанням аналізу.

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

### Використання CTE з віконними функціями для ранжування {#using-ctes-with-window-functions-for-ranking}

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

### Кілька CTE в одному запиті {#multiple-ctes-in-a-single-query}

Ви можете визначити кілька CTE, розділених комами.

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

## Рекурсивні CTE {#recursive-ctes}

Рекурсивний CTE посилається на самого себе, тож одна інструкція може обійти ієрархію, глибина якої заздалегідь невідома.  Рекурсивна частина може з'єднувати ресурс провайдера за стовпцем уже знайдених рядків: кожна ітерація надсилає запити для рядків, отриманих на попередній ітерації, доки ітерація не перестане давати нові рядки.  Рекурсивні CTE доступні в StackQL `v1.2.1028` і новіших версіях; попередні випуски відхиляли `WITH RECURSIVE`.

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

### Правила {#recursive-cte-rules}

- Рекурсивний CTE - це одна початкова інструкція `SELECT`, потім `UNION` або `UNION ALL` і потім одна рекурсивна інструкція `SELECT`.  `ORDER BY` і `LIMIT` належать до основного запиту, а не до визначення CTE.
- Початкова частина не може посилатися на CTE, а рекурсивна частина має посилатися на нього рівно один раз.
- `UNION` вилучає рядки, що повторюються в різних ітераціях, тому обхід даних, які містять цикл, зупиняється, щойно нові рядки перестають з'являтися.  `UNION ALL` зберігає всі рядки, зокрема дублікати.
- Список стовпців після імені CTE необов'язковий.  Якщо його вказано, він має містити стільки ж стовпців, скільки повертає початкова частина.
- `RECURSIVE` застосовується до всього списку `WITH`.  Кілька рекурсивних і звичайних CTE можна визначити разом, і визначення може читати CTE, визначені перед ним.  Два CTE, що посилаються один на одного (взаємна рекурсія), не підтримуються, а рекурсивна частина не може мати власного `WITH`.

### Генерування послідовності {#generating-a-series}

Початкова частина повертає `1`, а рекурсивна частина додає одиницю до попереднього рядка, доки її не зупинить умова `WHERE`.  Запит не потребує провайдера й дає змогу швидко перевірити синтаксис:

```sql
WITH RECURSIVE nums(n) AS (
  SELECT 1 AS n
  UNION ALL
  SELECT n + 1 AS n FROM nums WHERE n < 4
)
SELECT n FROM nums;
```

Результат - чотири рядки: `1`, `2`, `3` і `4`.

### Обхід ієрархії ресурсів Google Cloud {#walking-a-google-cloud-resource-hierarchy}

Папки Google Cloud можуть бути вкладені на глибину до десяти рівнів під організацією.  Початкова частина починає обхід з організації, а рекурсивна частина перелічує папки, `parent` яких - контейнер, знайдений на попередній ітерації.  `depth` рахує рівні:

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

Кожен рядок - це контейнер, який може містити проєкти:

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

Наступний CTE та основний запит можуть з'єднувати з контейнерами інші ресурси.  Цей запит перелічує всі бакети Cloud Storage в усіх проєктах організації на будь-якій глибині вкладеності папок.  Запити бакетів для проєкту починаються, щойно проєкт знайдено, поки обхід папок триває (див. [Потокова передача й матеріалізація](#streaming-and-materialization)):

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

Замініть ідентифікатор організації своїм або вкажіть у початковій частині `'folders/<folder id>'`, щоб провести інвентаризацію одного піддерева папок.  Облікові дані потребують дозволу на перелічення папок, проєктів і бакетів у цій області.

Для контейнера без вкладених папок або для проєкту без бакетів API повертає відповідь без очікуваного списку, і StackQL записує в потік діагностичних повідомлень повідомлення на кшталт `error processing response: unknown key folders`.  Рядки повні, а код завершення - `0`.  Щоб ці повідомлення не потрапляли в конвеєр, спрямуйте діагностичні повідомлення в інше місце за допомогою [`--errfile`](/command-line-usage/global-flags), наприклад:

```bash
stackql exec --output jsonl --errfile=/dev/null -i bucket-inventory.iql | jq .
```

### Обхід AWS Organizations {#walking-aws-organizations}

API AWS Organizations за один раз перелічує організаційні підрозділи (OU) та облікові записи, розташовані безпосередньо під одним батьківським елементом.  Тут початкова частина читає корінь організації, тому жоден ідентифікатор не потрібно прописувати в коді, а рекурсивна частина перелічує OU під кожним уже знайденим OU.  Потім основний запит перелічує облікові записи в корені та в кожному OU:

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

Виконуйте його з обліковими даними облікового запису керування організації або делегованого адміністратора.  Облікові дані вибираються за іменем провайдера відношення, а не за рядками: ідентифікатор облікового запису, знайдений під час обходу, не перемикає облікові дані.  Щоб обійти дві організації в одній інструкції, прив'яжіть кожну до [псевдоніма провайдера](/getting-started/provider-sessions#provider-aliases) з власними обліковими даними й дайте кожному псевдоніму власний рекурсивний CTE в тому самому списку `WITH`.

### Обмеження {#recursive-cte-limits}

Рекурсивний CTE може виконати свою рекурсивну частину щонайбільше 1024 рази й повернути щонайбільше 100 000 рядків, враховуючи дублікати, які потім вилучає `UNION`.  Запит, якому потрібно більше, завершується помилкою `omnisdk: recursive iteration limit 1024 exceeded` або `omnisdk: recursive row limit 100000 exceeded`.

`LIMIT` в основному запиті не зупиняє рекурсію.  Без умови, що завершує рекурсивну частину, наведений нижче закоментований запит повертає свої п'ять рядків, а потім завершується помилкою, коли рекурсія досягає обмеження кількості ітерацій:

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

Додавайте до кожної рекурсивної частини умову, що її завершує: `WHERE` для лічильника або з'єднання, яке більше не знаходить дочірніх елементів, як в обходах ієрархій вище.

### Потокова передача й матеріалізація {#streaming-and-materialization}

За замовчуванням основний запит читає рядки рекурсивного CTE, поки рекурсія ще виконується, з попереднім читанням одного рядка на кожному етапі.  Запити, що залежать від цих рядків, як-от перелічення бакетів вище, починаються до завершення обходу, а `--output jsonl` виводить перші рядки результату раніше.  Ключ `recursiveRowsAhead` прапорця [`--preview`](/command-line-usage/global-flags) змінює обсяг попереднього читання, наприклад `--preview '{"recursiveRowsAhead": 4}'`.

Рекурсивний CTE, який читається більше одного разу, наприклад з'єднується сам із собою в основному запиті або читається двома наступними CTE, матеріалізується автоматично: рекурсія завершується до початку цих операцій читання.

[Змінна сеансу](/getting-started/session-variables) `recursive_materialize` змушує кожен рекурсивний запит чекати на успішне завершення рекурсії, перш ніж почнеться основний запит.  Під час потокової передачі рекурсія, що завершилася збоєм на півдорозі, уже передала рядки у вивід; якщо встановлено `recursive_materialize`, невдала рекурсія не повертає рядків, а лише помилку:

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

Змінна приймає лише `true` або `false`, має значення `false`, якщо її не встановлено, і повертається до `false` після `UNSET`.

### Через сервер MCP {#recursive-ctes-through-the-mcp-server}

[Сервер MCP](/command-line-usage/mcp) класифікує інструкцію `WITH RECURSIVE` як `unknown`, оскільки ефект кожної ітерації неможливо встановити до її виконання.  `read_only` її відхиляє, `safe` і `delete_safe` запитують схвалення, а `full_access` її виконує.

## Найкращі практики {#best-practices}

1. **Використовуйте CTE для читабельності**: розбивайте складні запити на логічні іменовані компоненти.
2. **Поєднуйте з віконними функціями**: CTE добре працюють із віконними функціями для розширеної аналітики.
3. **Об'єднуйте кілька CTE в ланцюжок**: посилайтеся на попередні CTE в наступних, щоб крок за кроком будувати складну логіку.
4. **Зважайте на продуктивність**: хоча CTE покращують читабельність, дуже великі CTE можуть впливати на продуктивність. Тестуйте на реальних обсягах ваших даних.
5. **Завершуйте кожну рекурсію**: додавайте до кожної рекурсивної частини умову або з'єднання, які зрештою не повертають рядків, і віддавайте перевагу `UNION`, якщо дані можуть містити цикли.

Докладніше про нерекурсивні CTE див. [https://sqlite.org/lang_with.html](https://sqlite.org/lang_with.html).
