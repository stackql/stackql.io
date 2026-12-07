---
title: WITH (CTE)
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventario de nube
description: "WITH en StackQL: definir expresiones de tabla comunes (CTE), conjuntos de resultados temporales con nombre limitados a la instrucción SELECT que les sigue."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

Define una expresión de tabla común (CTE) para usarla en la instrucción `SELECT` que le sigue. Las CTE actúan como conjuntos de resultados temporales con nombre que solo existen mientras dura la consulta.

Consulte también:
[[` SELECT `]](/language-spec/select)

* * *

## Sintaxis {#syntax}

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

## Argumentos {#arguments}

__*RECURSIVE*__  
Palabra clave opcional que permite que una CTE haga referencia a sí misma, para consultas que recorren datos jerárquicos como árboles de carpetas o unidades organizativas.  Disponible a partir de StackQL `v1.2.1028`; consulte [CTE recursivas](#recursive-ctes).

__*cte_name*__  
El nombre asignado a la CTE. Se puede hacer referencia a este nombre en la consulta principal como si fuera una tabla.

__*column_name*__  
Opcional. Nombres de columna para el conjunto de resultados de la CTE. Si no se especifican, los nombres de columna se derivan de la instrucción SELECT.

__*select_statement*__  
La consulta que define el conjunto de resultados de la CTE.

## Valor(es) devuelto(s) {#return-values}

Las CTE no devuelven valores directamente. Definen conjuntos de resultados temporales a los que se puede hacer referencia en la consulta principal.

* * *

## Ejemplos {#examples}

### CTE básica para organizar consultas complejas {#basic-cte-for-organizing-complex-queries}

Una CTE puede simplificar consultas complejas al dividirlas en componentes lógicos con nombre.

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

### Combinar datos de varios orígenes con `UNION ALL` {#combining-data-from-multiple-sources-with-union-all}

Las CTE resultan útiles para combinar datos de varios orígenes antes de realizar un análisis.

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

### Usar CTE con funciones de ventana para clasificar {#using-ctes-with-window-functions-for-ranking}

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

### Varias CTE en una sola consulta {#multiple-ctes-in-a-single-query}

Puede definir varias CTE separadas por comas.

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

## CTE recursivas {#recursive-ctes}

Una CTE recursiva hace referencia a sí misma, de modo que una sola instrucción puede recorrer una jerarquía cuya profundidad no se conoce de antemano.  El término recursivo puede hacer un join con un recurso de provider sobre una columna de las filas encontradas hasta el momento: cada iteración envía solicitudes para las filas que produjo la iteración anterior, hasta que una iteración no produce filas nuevas.  Las CTE recursivas están disponibles a partir de StackQL `v1.2.1028`; las versiones anteriores rechazaban `WITH RECURSIVE`.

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

### Reglas {#recursive-cte-rules}

- Una CTE recursiva consta de un `SELECT` ancla, después `UNION` o `UNION ALL` y después un `SELECT` recursivo.  `ORDER BY` y `LIMIT` van en la consulta principal, no en la definición de la CTE.
- El término ancla no puede hacer referencia a la CTE, y el término recursivo debe hacer referencia a ella exactamente una vez.
- `UNION` elimina las filas duplicadas entre iteraciones, de modo que un recorrido de datos que contienen un ciclo se detiene en cuanto no aparecen filas nuevas.  `UNION ALL` conserva todas las filas, incluidos los duplicados.
- La lista de columnas después del nombre de la CTE es opcional.  Si está presente, debe tener tantas columnas como el término ancla.
- `RECURSIVE` se aplica a toda la lista `WITH`.  Se pueden definir juntas varias CTE recursivas y CTE ordinarias, y una definición puede leer las CTE definidas antes que ella.  No se admiten dos CTE que se hacen referencia mutuamente (recursión mutua), y un término recursivo no puede llevar su propio `WITH`.

### Generar una serie {#generating-a-series}

El término ancla produce `1` y el término recursivo suma uno a la fila anterior hasta que la condición `WHERE` lo detiene.  La consulta no necesita ningún provider y es una forma rápida de comprobar la sintaxis:

```sql
WITH RECURSIVE nums(n) AS (
  SELECT 1 AS n
  UNION ALL
  SELECT n + 1 AS n FROM nums WHERE n < 4
)
SELECT n FROM nums;
```

El resultado son las cuatro filas `1`, `2`, `3` y `4`.

### Recorrer una jerarquía de recursos de Google Cloud {#walking-a-google-cloud-resource-hierarchy}

Las carpetas de Google Cloud se pueden anidar hasta diez niveles por debajo de una organización.  El término ancla inicia el recorrido con la organización, y el término recursivo enumera las carpetas cuyo `parent` es un contenedor encontrado en la iteración anterior.  `depth` cuenta los niveles:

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

Cada fila es un contenedor que puede contener proyectos:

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

Una CTE posterior y la consulta principal pueden hacer join de otros recursos con los contenedores.  Esta consulta enumera todos los buckets de Cloud Storage de todos los proyectos de la organización, a cualquier profundidad de carpetas.  Las solicitudes de buckets de un proyecto empiezan en cuanto se encuentra el proyecto, mientras continúa el recorrido de carpetas (consulte [Transmisión y materialización](#streaming-and-materialization)):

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

Sustituya el ID de organización por el suyo, o inicie el término ancla con `'folders/<folder id>'` para inventariar el subárbol de una sola carpeta.  La credencial necesita permiso para enumerar carpetas, proyectos y buckets en ese ámbito.

Para un contenedor sin subcarpetas, o un proyecto sin buckets, la API devuelve una respuesta sin la lista esperada, y StackQL escribe un mensaje como `error processing response: unknown key folders` en el flujo de diagnóstico.  Las filas están completas y el estado de salida es `0`.  Para que estos mensajes no lleguen a un pipeline, envíe los mensajes de diagnóstico a otro destino con [`--errfile`](/command-line-usage/global-flags), por ejemplo:

```bash
stackql exec --output jsonl --errfile=/dev/null -i bucket-inventory.iql | jq .
```

### Recorrer AWS Organizations {#walking-aws-organizations}

La API de AWS Organizations enumera, para un solo elemento principal cada vez, las unidades organizativas (OU) y las cuentas que dependen directamente de él.  Aquí el término ancla lee la raíz de la organización, de modo que no hay ningún ID fijado en el código, y el término recursivo enumera las OU que hay bajo cada OU encontrada hasta el momento.  Después, la consulta principal enumera las cuentas de la raíz y de cada OU:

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

Ejecútela con credenciales de la cuenta de administración de la organización o de un administrador delegado.  La credencial se elige por el nombre de provider de la relación, no por las filas: un ID de cuenta encontrado durante el recorrido no cambia las credenciales.  Para recorrer dos organizaciones en una sola instrucción, vincule cada una a un [alias de provider](/getting-started/provider-sessions#provider-aliases) con sus propias credenciales y dé a cada alias su propia CTE recursiva en la misma lista `WITH`.

### Límites {#recursive-cte-limits}

Una CTE recursiva puede ejecutar su término recursivo como máximo 1,024 veces y puede producir como máximo 100,000 filas, contando los duplicados que `UNION` elimina después.  Una consulta que necesita más falla con `omnisdk: recursive iteration limit 1024 exceeded` o `omnisdk: recursive row limit 100000 exceeded`.

`LIMIT` en la consulta principal no detiene la recursión.  Sin una condición que termine el término recursivo, la consulta comentada que aparece a continuación devuelve sus cinco filas y después falla cuando la recursión alcanza el límite de iteraciones:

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

Dé a cada término recursivo una condición que lo termine: un `WHERE` sobre un contador, o un join que ya no encuentre más hijos, como en los recorridos de jerarquías anteriores.

### Transmisión y materialización {#streaming-and-materialization}

De forma predeterminada, la consulta principal lee las filas de la CTE recursiva mientras la recursión sigue en ejecución, con una fila de lectura anticipada en cada etapa.  Las solicitudes que dependen de esas filas, como la enumeración de buckets anterior, empiezan antes de que el recorrido esté completo, y `--output jsonl` escribe pronto las primeras filas del resultado.  La clave `recursiveRowsAhead` de [`--preview`](/command-line-usage/global-flags) cambia la lectura anticipada, por ejemplo `--preview '{"recursiveRowsAhead": 4}'`.

Una CTE recursiva que se lee más de una vez, por ejemplo con un join consigo misma en la consulta principal o leída por dos CTE posteriores, se materializa automáticamente: la recursión termina antes de que empiecen esas lecturas.

La [variable de sesión](/getting-started/session-variables) `recursive_materialize` hace que toda consulta recursiva espere a que su recursión termine correctamente antes de que empiece la consulta principal.  Con la transmisión, una recursión que falla a mitad ya ha pasado filas a la salida; con `recursive_materialize` establecida, una recursión fallida no devuelve filas, solo el error:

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

La variable solo acepta `true` o `false`, se lee como `false` cuando no se ha establecido y vuelve a `false` con `UNSET`.

### A través del servidor MCP {#recursive-ctes-through-the-mcp-server}

El [servidor MCP](/command-line-usage/mcp) clasifica una instrucción `WITH RECURSIVE` como `unknown`, porque el efecto de cada iteración no se puede establecer antes de que se ejecute.  `read_only` la rechaza, `safe` y `delete_safe` solicitan aprobación, y `full_access` la ejecuta.

## Prácticas recomendadas {#best-practices}

1. **Use CTE para mejorar la legibilidad**: divida las consultas complejas en componentes lógicos con nombre.
2. **Combínelas con funciones de ventana**: las CTE funcionan bien con las funciones de ventana para análisis avanzados.
3. **Encadene varias CTE**: haga referencia a CTE anteriores en las posteriores para construir lógica compleja paso a paso.
4. **Tenga en cuenta el rendimiento**: aunque las CTE mejoran la legibilidad, las CTE muy grandes pueden afectar al rendimiento. Haga pruebas con sus volúmenes de datos reales.
5. **Termine toda recursión**: dé a cada término recursivo una condición o un join que acabe por no devolver filas, y prefiera `UNION` cuando los datos puedan contener ciclos.

Para obtener más información sobre las CTE no recursivas, consulte [https://sqlite.org/lang_with.html](https://sqlite.org/lang_with.html).
