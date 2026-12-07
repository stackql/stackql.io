---
title: WITH (CTE)
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaire cloud
description: "WITH dans StackQL : définir des expressions de table communes (CTE), jeux de résultats nommés temporaires limités à l'instruction SELECT qui les suit."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

Définit une expression de table commune (CTE) à utiliser dans l'instruction `SELECT` qui la suit. Les CTE se comportent comme des jeux de résultats nommés temporaires qui n'existent que pendant la durée de la requête.

Voir aussi :
[[` SELECT `]](/language-spec/select)

* * *

## Syntaxe {#syntax}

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
Mot-clé facultatif qui permet à une CTE de se référencer elle-même, pour des requêtes qui parcourent des données hiérarchiques telles que des arborescences de dossiers ou des unités d'organisation. Disponible à partir de StackQL `v1.2.1025` ; consultez [CTE récursives](#recursive-ctes).

__*cte_name*__  
Nom attribué à la CTE. Ce nom peut être référencé dans la requête principale comme s'il s'agissait d'une table.

__*column_name*__  
Facultatif. Noms des colonnes du jeu de résultats de la CTE. S'ils ne sont pas indiqués, les noms de colonnes sont dérivés de l'instruction SELECT.

__*select_statement*__  
Requête qui définit le jeu de résultats de la CTE.

## Valeur(s) renvoyée(s) {#return-values}

Les CTE ne renvoient pas de valeurs directement. Elles définissent des jeux de résultats temporaires qui peuvent être référencés dans la requête principale.

* * *

## Exemples {#examples}

### CTE de base pour organiser des requêtes complexes {#basic-cte-for-organizing-complex-queries}

Une CTE peut simplifier des requêtes complexes en les décomposant en composants logiques nommés.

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

### Combiner des données de plusieurs sources avec `UNION ALL` {#combining-data-from-multiple-sources-with-union-all}

Les CTE sont utiles pour combiner des données de plusieurs sources avant d'effectuer une analyse.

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

### Utiliser des CTE avec des fonctions de fenêtrage pour le classement {#using-ctes-with-window-functions-for-ranking}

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

### Plusieurs CTE dans une seule requête {#multiple-ctes-in-a-single-query}

Vous pouvez définir plusieurs CTE séparées par des virgules.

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

## CTE récursives {#recursive-ctes}

Une CTE récursive se référence elle-même : une seule instruction peut ainsi parcourir une hiérarchie dont la profondeur n'est pas connue à l'avance. Le terme récursif peut joindre une ressource de provider sur une colonne des lignes trouvées jusque-là : chaque itération envoie des appels d'API pour les lignes produites par l'itération précédente, jusqu'à ce qu'une itération ne produise plus de nouvelles lignes. Les CTE récursives sont disponibles à partir de StackQL `v1.2.1025` ; les versions antérieures refusaient `WITH RECURSIVE`.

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

### Règles {#recursive-cte-rules}

- Une CTE récursive se compose d'un `SELECT` d'ancrage, puis de `UNION` ou `UNION ALL`, puis d'un `SELECT` récursif. `ORDER BY` et `LIMIT` se placent dans la requête principale, pas dans la définition de la CTE.
- Le membre d'ancrage ne peut pas référencer la CTE, et le terme récursif doit la référencer exactement une fois.
- `UNION` supprime les lignes en double d'une itération à l'autre : un parcours de données qui contiennent un cycle s'arrête donc dès qu'aucune nouvelle ligne n'apparaît. `UNION ALL` conserve toutes les lignes, y compris les doublons.
- Une liste de colonnes après le nom de la CTE est facultative. Lorsqu'elle est présente, elle doit comporter autant de colonnes que le membre d'ancrage.
- `RECURSIVE` s'applique à toute la liste `WITH`. Plusieurs CTE récursives et CTE ordinaires peuvent être définies ensemble, et une définition peut lire les CTE définies avant elle. Deux CTE qui se référencent mutuellement (récursion mutuelle) ne sont pas prises en charge, et un terme récursif ne peut pas porter son propre `WITH`.

### Générer une série {#generating-a-series}

Le membre d'ancrage produit `1` et le terme récursif ajoute un à la ligne précédente jusqu'à ce que la condition `WHERE` l'arrête. La requête ne nécessite aucun provider et permet de vérifier rapidement la syntaxe :

```sql
WITH RECURSIVE nums(n) AS (
  SELECT 1 AS n
  UNION ALL
  SELECT n + 1 AS n FROM nums WHERE n < 4
)
SELECT n FROM nums;
```

Le résultat est constitué des quatre lignes `1`, `2`, `3` et `4`.

### Parcourir une hiérarchie de ressources Google Cloud {#walking-a-google-cloud-resource-hierarchy}

Les dossiers Google Cloud peuvent être imbriqués jusqu'à dix niveaux sous une organisation. Le membre d'ancrage amorce le parcours avec l'organisation, et le terme récursif liste les dossiers dont le `parent` est un conteneur trouvé lors de l'itération précédente. `depth` compte les niveaux :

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

Chaque ligne est un conteneur qui peut contenir des projets :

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

Une CTE ultérieure et la requête principale peuvent joindre d'autres ressources aux conteneurs. La requête suivante liste chaque bucket Cloud Storage de chaque projet de l'organisation, quelle que soit la profondeur des dossiers. Les appels d'API sur les buckets d'un projet démarrent dès que le projet est trouvé, pendant que le parcours des dossiers se poursuit (consultez [Diffusion en continu et matérialisation](#streaming-and-materialization)) :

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

Remplacez l'ID d'organisation par le vôtre, ou amorcez le membre d'ancrage avec `'folders/<folder id>'` pour inventorier une seule sous-arborescence de dossiers. Les identifiants doivent disposer de la permission de lister les dossiers, les projets et les buckets dans cette portée.

Pour un conteneur sans sous-dossier, ou un projet sans bucket, l'API renvoie une réponse sans la liste attendue, et StackQL écrit un message tel que `error processing response: unknown key folders` sur le flux de diagnostic. Les lignes sont complètes et le code de sortie est `0`. Pour tenir ces messages à l'écart d'un pipeline, envoyez les diagnostics ailleurs avec [`--errfile`](/command-line-usage/global-flags), par exemple :

```bash
stackql exec --output jsonl --errfile=/dev/null -i bucket-inventory.iql | jq .
```

### Parcourir AWS Organizations {#walking-aws-organizations}

L'API AWS Organizations liste les unités d'organisation (UO) et les comptes situés directement sous un parent, un parent à la fois. Ici, le membre d'ancrage lit la racine de l'organisation, de sorte qu'aucun ID n'est codé en dur, et le terme récursif liste les UO situées sous chaque UO trouvée jusque-là. La requête principale liste ensuite les comptes de la racine et de chaque UO :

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

Exécutez-la avec les identifiants du compte de gestion de l'organisation ou d'un administrateur délégué. Les identifiants sont choisis d'après le nom de provider de la relation, pas d'après les lignes : un ID de compte trouvé pendant le parcours ne change pas les identifiants utilisés. Pour parcourir deux organisations dans une même instruction, liez chacune à un [alias de provider](/getting-started/provider-sessions#provider-aliases) doté de ses propres identifiants et donnez à chaque alias sa propre CTE récursive dans la même liste `WITH`.

### Limites {#recursive-cte-limits}

Une CTE récursive peut exécuter son terme récursif au plus 1 024 fois et produire au plus 100 000 lignes, en comptant les doublons que `UNION` supprime ensuite. Une requête qui en demande davantage échoue avec `omnisdk: recursive iteration limit 1024 exceeded` ou `omnisdk: recursive row limit 100000 exceeded`.

`LIMIT` dans la requête principale n'arrête pas la récursion. Sans condition qui met fin au terme récursif, la requête mise en commentaire ci-dessous renvoie ses cinq lignes puis échoue lorsque la récursion atteint la limite d'itérations :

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

Donnez à chaque terme récursif une condition qui y met fin : un `WHERE` sur un compteur, ou une jointure qui ne trouve plus d'enfants, comme dans les parcours de hiérarchie ci-dessus.

### Diffusion en continu et matérialisation {#streaming-and-materialization}

Par défaut, la requête principale lit les lignes de la CTE récursive pendant que la récursion est encore en cours, avec une ligne de lecture anticipée à chaque étape. Les appels d'API qui dépendent de ces lignes, comme la liste des buckets ci-dessus, démarrent avant la fin du parcours, et `--output jsonl` écrit tôt les premières lignes de résultat. La clé `recursiveRowsAhead` de [`--preview`](/command-line-usage/global-flags) modifie la lecture anticipée, par exemple `--preview '{"recursiveRowsAhead": 4}'`.

Une CTE récursive lue plus d'une fois, par exemple jointe à elle-même dans la requête principale ou lue par deux CTE ultérieures, est matérialisée automatiquement : la récursion se termine avant que ces lectures ne commencent.

La [variable de session](/getting-started/session-variables) `recursive_materialize` fait attendre à chaque requête récursive que sa récursion se termine avec succès avant le démarrage de la requête principale. En diffusion en continu, une récursion qui échoue en cours de route a déjà transmis des lignes à la sortie ; lorsque `recursive_materialize` est définie, une récursion en échec ne renvoie aucune ligne, seulement l'erreur :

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

La variable n'accepte que `true` ou `false`, vaut `false` lorsqu'elle n'a pas été définie, et revient à `false` avec `UNSET`.

### Via le serveur MCP {#recursive-ctes-through-the-mcp-server}

Le [serveur MCP](/command-line-usage/mcp) classe une instruction `WITH RECURSIVE` comme `unknown`, car l'effet de chaque itération ne peut pas être établi avant son exécution. `read_only` la refuse, `safe` et `delete_safe` demandent une approbation, et `full_access` l'exécute.

## Bonnes pratiques {#best-practices}

1. **Utilisez des CTE pour la lisibilité** : décomposez les requêtes complexes en composants logiques nommés.
2. **Combinez-les avec des fonctions de fenêtrage** : les CTE fonctionnent bien avec les fonctions de fenêtrage pour l'analyse avancée.
3. **Enchaînez plusieurs CTE** : référencez des CTE précédentes dans les suivantes pour construire une logique complexe étape par étape.
4. **Tenez compte des performances** : si les CTE améliorent la lisibilité, des CTE très volumineuses peuvent dégrader les performances. Testez avec vos volumes de données réels.
5. **Terminez chaque récursion** : donnez à chaque terme récursif une condition ou une jointure qui finit par ne renvoyer aucune ligne, et préférez `UNION` lorsque les données peuvent contenir des cycles.

Pour plus d'informations sur les CTE non récursives, consultez [https://sqlite.org/lang_with.html](https://sqlite.org/lang_with.html).
