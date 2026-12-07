---
title: WITH (CTE)
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - инвентаризация облачных ресурсов
description: "WITH в StackQL: определение обобщенных табличных выражений (CTE) - временных именованных результирующих наборов, действующих в следующей за ними инструкции SELECT."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

Определяет обобщенное табличное выражение (CTE) для использования в следующей за ним инструкции `SELECT`. CTE работают как временные именованные результирующие наборы, которые существуют только во время выполнения запроса.

См. также:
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

## Аргументы {#arguments}

__*RECURSIVE*__  
Необязательное ключевое слово, которое позволяет CTE ссылаться на само себя, для запросов, обходящих иерархические данные, например деревья папок или организационные единицы.  Доступно в StackQL `v1.2.1028` и более поздних версиях; см. [Рекурсивные CTE](#recursive-ctes).

__*cte_name*__  
Имя, назначенное CTE. На это имя можно ссылаться в основном запросе так, как если бы это была таблица.

__*column_name*__  
Необязательный. Имена столбцов результирующего набора CTE. Если они не указаны, имена столбцов берутся из инструкции SELECT.

__*select_statement*__  
Запрос, определяющий результирующий набор CTE.

## Возвращаемое значение {#return-values}

CTE не возвращают значения напрямую. Они определяют временные результирующие наборы, на которые можно ссылаться в основном запросе.

* * *

## Примеры {#examples}

### Простое CTE для организации сложных запросов {#basic-cte-for-organizing-complex-queries}

CTE может упростить сложные запросы, разбивая их на логические именованные компоненты.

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

### Объединение данных из нескольких источников с помощью `UNION ALL` {#combining-data-from-multiple-sources-with-union-all}

CTE удобны для объединения данных из нескольких источников перед анализом.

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

### Использование CTE с оконными функциями для ранжирования {#using-ctes-with-window-functions-for-ranking}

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

### Несколько CTE в одном запросе {#multiple-ctes-in-a-single-query}

Можно определить несколько CTE через запятую.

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

## Рекурсивные CTE {#recursive-ctes}

Рекурсивное CTE ссылается на само себя, поэтому одна инструкция может обойти иерархию, глубина которой заранее неизвестна.  Рекурсивная часть может соединять ресурс провайдера по столбцу уже найденных строк: каждая итерация отправляет запросы для строк, полученных на предыдущей итерации, пока очередная итерация не перестанет давать новые строки.  Рекурсивные CTE доступны в StackQL `v1.2.1028` и более поздних версиях; более ранние выпуски отклоняли `WITH RECURSIVE`.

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

- Рекурсивное CTE состоит из одной начальной инструкции `SELECT` (anchor), за которой следуют `UNION` или `UNION ALL` и одна рекурсивная инструкция `SELECT`.  `ORDER BY` и `LIMIT` указываются в основном запросе, а не в определении CTE.
- Начальная часть не может ссылаться на CTE, а рекурсивная часть должна ссылаться на него ровно один раз.
- `UNION` удаляет повторяющиеся строки во всех итерациях, поэтому обход данных, содержащих цикл, останавливается, как только перестают появляться новые строки.  `UNION ALL` сохраняет все строки, включая повторяющиеся.
- Список столбцов после имени CTE необязателен.  Если он указан, в нем должно быть столько же столбцов, сколько в начальной части.
- `RECURSIVE` относится ко всему списку `WITH`.  Несколько рекурсивных и обычных CTE можно определить вместе, и определение может читать CTE, определенные перед ним.  Два CTE, ссылающихся друг на друга (взаимная рекурсия), не поддерживаются, а рекурсивная часть не может содержать собственное предложение `WITH`.

### Генерация последовательности {#generating-a-series}

Начальная часть возвращает `1`, а рекурсивная часть прибавляет единицу к предыдущей строке, пока ее не остановит условие `WHERE`.  Запросу не нужен провайдер, поэтому он позволяет быстро проверить синтаксис:

```sql
WITH RECURSIVE nums(n) AS (
  SELECT 1 AS n
  UNION ALL
  SELECT n + 1 AS n FROM nums WHERE n < 4
)
SELECT n FROM nums;
```

Результат - четыре строки: `1`, `2`, `3` и `4`.

### Обход иерархии ресурсов Google Cloud {#walking-a-google-cloud-resource-hierarchy}

Папки Google Cloud могут быть вложены на глубину до десяти уровней ниже организации.  Начальная часть начинает обход с организации, а рекурсивная часть выводит список папок, у которых `parent` - контейнер, найденный на предыдущей итерации.  `depth` считает уровни:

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

Каждая строка - это контейнер, который может содержать проекты:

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

Последующее CTE и основной запрос могут соединять с контейнерами другие ресурсы.  Следующий запрос выводит список всех бакетов Cloud Storage во всех проектах организации на любой глубине папок.  Запросы бакетов проекта начинаются, как только проект найден, пока обход папок продолжается (см. [Потоковая передача и материализация](#streaming-and-materialization)):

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

Замените идентификатор организации своим или задайте в начальной части `'folders/<folder id>'`, чтобы провести инвентаризацию одного поддерева папок.  Учетным данным нужно разрешение на вывод списка папок, проектов и бакетов в этой области.

Для контейнера без вложенных папок или проекта без бакетов API возвращает ответ без ожидаемого списка, и StackQL записывает в поток диагностических сообщений сообщение, например `error processing response: unknown key folders`.  Строки при этом полные, а код завершения - `0`.  Чтобы эти сообщения не попадали в конвейер, перенаправьте диагностические сообщения с помощью [`--errfile`](/command-line-usage/global-flags), например:

```bash
stackql exec --output jsonl --errfile=/dev/null -i bucket-inventory.iql | jq .
```

### Обход AWS Organizations {#walking-aws-organizations}

API AWS Organizations за один раз выводит список организационных единиц (OU) и учетных записей непосредственно под одним родителем.  Здесь начальная часть читает корень организации, поэтому никакой идентификатор не задается жестко, а рекурсивная часть выводит список OU под каждой уже найденной OU.  Затем основной запрос выводит список учетных записей в корне и в каждой OU:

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

Выполняйте его с учетными данными учетной записи управления организации или делегированного администратора.  Учетные данные выбираются по имени провайдера отношения, а не по строкам: идентификатор учетной записи, найденный во время обхода, не переключает учетные данные.  Чтобы обойти две организации в одной инструкции, привяжите каждую к [псевдониму провайдера](/getting-started/provider-sessions#provider-aliases) с собственными учетными данными и задайте для каждого псевдонима собственное рекурсивное CTE в том же списке `WITH`.

### Ограничения {#recursive-cte-limits}

Рекурсивное CTE может выполнить свою рекурсивную часть не более 1024 раз и вернуть не более 100 000 строк, включая повторяющиеся строки, которые позднее удаляет `UNION`.  Запрос, которому нужно больше, завершается ошибкой `omnisdk: recursive iteration limit 1024 exceeded` или `omnisdk: recursive row limit 100000 exceeded`.

`LIMIT` в основном запросе не останавливает рекурсию.  Без условия, завершающего рекурсивную часть, приведенный ниже закомментированный запрос возвращает свои пять строк, а затем завершается ошибкой, когда рекурсия достигает ограничения на число итераций:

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

Задавайте для каждой рекурсивной части условие, которое ее завершает: `WHERE` по счетчику или соединение, которое перестает находить дочерние элементы, как в примерах обхода иерархий выше.

### Потоковая передача и материализация {#streaming-and-materialization}

По умолчанию основной запрос читает строки рекурсивного CTE, пока рекурсия еще выполняется, с упреждающим чтением одной строки на каждом этапе.  Запросы, которые зависят от этих строк, например получение списка бакетов выше, начинаются до завершения обхода, а `--output jsonl` выводит первые строки результата раньше.  Ключ `recursiveRowsAhead` флага [`--preview`](/command-line-usage/global-flags) изменяет объем упреждающего чтения, например `--preview '{"recursiveRowsAhead": 4}'`.

Рекурсивное CTE, которое читается более одного раза, например соединяется само с собой в основном запросе или читается двумя последующими CTE, материализуется автоматически: рекурсия завершается до начала этих операций чтения.

[Переменная сеанса](/getting-started/session-variables) `recursive_materialize` заставляет каждый рекурсивный запрос ожидать успешного завершения рекурсии, прежде чем начнется основной запрос.  При потоковой передаче рекурсия, завершившаяся ошибкой на полпути, уже успела передать строки в вывод; если задана переменная `recursive_materialize`, рекурсия, завершившаяся ошибкой, не возвращает строк, только ошибку:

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

Переменная принимает только `true` или `false`, считается равной `false`, если не задана, и возвращается к `false` после `UNSET`.

### Через MCP-сервер {#recursive-ctes-through-the-mcp-server}

[MCP-сервер](/command-line-usage/mcp) классифицирует инструкцию `WITH RECURSIVE` как `unknown`, так как действие каждой итерации невозможно установить до ее выполнения.  Режим `read_only` ее отклоняет, режимы `safe` и `delete_safe` запрашивают подтверждение, а `full_access` ее выполняет.

## Рекомендации {#best-practices}

1. **Используйте CTE для удобочитаемости**: разбивайте сложные запросы на логические именованные компоненты.
2. **Сочетайте с оконными функциями**: CTE хорошо работают с оконными функциями при расширенной аналитике.
3. **Выстраивайте цепочки из нескольких CTE**: ссылайтесь на предыдущие CTE в последующих, чтобы поэтапно строить сложную логику.
4. **Учитывайте производительность**: хотя CTE улучшают удобочитаемость, очень большие CTE могут снижать производительность. Проверяйте на ваших реальных объемах данных.
5. **Завершайте каждую рекурсию**: задавайте для каждой рекурсивной части условие или соединение, которое в итоге не возвращает строк, и отдавайте предпочтение `UNION`, если данные могут содержать циклы.

Подробнее о нерекурсивных CTE см. [https://sqlite.org/lang_with.html](https://sqlite.org/lang_with.html).
