---
title: WITH (CTEs)
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - Cloud-Inventar
description: "WITH in StackQL: Common Table Expressions (CTEs) definieren, temporäre benannte Ergebnismengen, die auf die nachfolgende SELECT-Anweisung beschränkt sind."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

Definiert eine Common Table Expression (CTE) zur Verwendung in der nachfolgenden `SELECT`-Anweisung. CTEs wirken als temporäre benannte Ergebnismengen, die nur für die Dauer der Abfrage existieren.

Siehe auch:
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

## Argumente {#arguments}

__*RECURSIVE*__  
Optionales Schlüsselwort, mit dem eine CTE auf sich selbst verweisen kann, für Abfragen, die hierarchische Daten wie Ordnerbäume oder Organisationseinheiten durchlaufen.  Verfügbar in StackQL-Releases ab `v1.2.1028`; siehe [Rekursive CTEs](#recursive-ctes).

__*cte_name*__  
Der der CTE zugewiesene Name. Auf diesen Namen kann in der Hauptabfrage wie auf eine Tabelle verwiesen werden.

__*column_name*__  
Optional. Spaltennamen für die Ergebnismenge der CTE. Werden sie nicht angegeben, werden die Spaltennamen aus der SELECT-Anweisung abgeleitet.

__*select_statement*__  
Die Abfrage, die die Ergebnismenge der CTE definiert.

## Rückgabewert(e) {#return-values}

CTEs geben keine Werte direkt zurück. Sie definieren temporäre Ergebnismengen, auf die in der Hauptabfrage verwiesen werden kann.

* * *

## Beispiele {#examples}

### Einfache CTE zur Strukturierung komplexer Abfragen {#basic-cte-for-organizing-complex-queries}

Eine CTE kann komplexe Abfragen vereinfachen, indem sie diese in logische, benannte Komponenten zerlegt.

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

### Daten aus mehreren Quellen mit `UNION ALL` kombinieren {#combining-data-from-multiple-sources-with-union-all}

CTEs sind nützlich, um Daten aus mehreren Quellen zu kombinieren, bevor eine Analyse durchgeführt wird.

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

### CTEs mit Fensterfunktionen für Rangfolgen verwenden {#using-ctes-with-window-functions-for-ranking}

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

### Mehrere CTEs in einer Abfrage {#multiple-ctes-in-a-single-query}

Sie können mehrere CTEs durch Kommas getrennt definieren.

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

## Rekursive CTEs {#recursive-ctes}

Eine rekursive CTE verweist auf sich selbst, sodass eine einzige Anweisung eine Hierarchie durchlaufen kann, deren Tiefe vorab nicht bekannt ist.  Der rekursive Term kann eine Provider-Ressource über eine Spalte der bisher gefundenen Zeilen per Join verknüpfen: Jede Iteration sendet Anfragen für die Zeilen, die die vorherige Iteration erzeugt hat, bis eine Iteration keine neuen Zeilen mehr erzeugt.  Rekursive CTEs sind in StackQL-Releases ab `v1.2.1028` verfügbar; frühere Releases lehnten `WITH RECURSIVE` ab.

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

### Regeln {#recursive-cte-rules}

- Eine rekursive CTE besteht aus einem `SELECT` als Ankerelement, dann `UNION` oder `UNION ALL`, dann einem rekursiven `SELECT`.  `ORDER BY` und `LIMIT` gehören in die Hauptabfrage, nicht in die CTE-Definition.
- Das Ankerelement darf nicht auf die CTE verweisen, und der rekursive Term muss genau einmal auf sie verweisen.
- `UNION` entfernt doppelte Zeilen über alle Iterationen hinweg, sodass ein Durchlauf über Daten mit einem Zyklus endet, sobald keine neuen Zeilen mehr erscheinen.  `UNION ALL` behält jede Zeile, auch Duplikate.
- Eine Spaltenliste nach dem CTE-Namen ist optional.  Ist sie vorhanden, muss sie so viele Spalten haben wie das Ankerelement.
- `RECURSIVE` gilt für die gesamte `WITH`-Liste.  Mehrere rekursive und gewöhnliche CTEs können zusammen definiert werden, und eine Definition kann die vor ihr definierten CTEs lesen.  Zwei CTEs, die gegenseitig aufeinander verweisen (wechselseitige Rekursion), werden nicht unterstützt, und ein rekursiver Term kann kein eigenes `WITH` enthalten.

### Eine Zahlenfolge erzeugen {#generating-a-series}

Das Ankerelement liefert `1`, und der rekursive Term addiert eins zur vorherigen Zeile, bis die `WHERE`-Bedingung ihn stoppt.  Die Abfrage benötigt keinen Provider und eignet sich, um die Syntax schnell zu prüfen:

```sql
WITH RECURSIVE nums(n) AS (
  SELECT 1 AS n
  UNION ALL
  SELECT n + 1 AS n FROM nums WHERE n < 4
)
SELECT n FROM nums;
```

Das Ergebnis sind die vier Zeilen `1`, `2`, `3` und `4`.

### Eine Google-Cloud-Ressourcenhierarchie durchlaufen {#walking-a-google-cloud-resource-hierarchy}

Google-Cloud-Ordner können bis zu zehn Ebenen unterhalb einer Organisation verschachtelt sein.  Das Ankerelement startet den Durchlauf mit der Organisation, und der rekursive Term listet die Ordner auf, deren `parent` ein in der vorherigen Iteration gefundener Container ist.  `depth` zählt die Ebenen:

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

Jede Zeile ist ein Container, der Projekte enthalten kann:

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

Eine spätere CTE und die Hauptabfrage können weitere Ressourcen per Join mit den Containern verknüpfen.  Diese Abfrage listet jeden Cloud-Storage-Bucket in jedem Projekt unter der Organisation auf, in beliebiger Ordnertiefe.  Die Bucket-Anfragen für ein Projekt starten, sobald das Projekt gefunden ist, während der Ordnerdurchlauf weiterläuft (siehe [Streaming und Materialisierung](#streaming-and-materialization)):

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

Ersetzen Sie die Organisations-ID durch Ihre eigene, oder starten Sie das Ankerelement mit `'folders/<folder id>'`, um einen einzelnen Ordner-Teilbaum zu inventarisieren.  Die Anmeldedaten benötigen in diesem Bereich die Berechtigung, Ordner, Projekte und Buckets aufzulisten.

Für einen Container ohne Unterordner oder ein Projekt ohne Buckets liefert die API eine Antwort ohne die erwartete Liste, und StackQL schreibt eine Meldung wie `error processing response: unknown key folders` in die Diagnoseausgabe.  Die Zeilen sind vollständig, und der Exit-Status ist `0`.  Um diese Meldungen aus einer Pipeline herauszuhalten, leiten Sie Diagnosemeldungen mit [`--errfile`](/command-line-usage/global-flags) an ein anderes Ziel, zum Beispiel:

```bash
stackql exec --output jsonl --errfile=/dev/null -i bucket-inventory.iql | jq .
```

### AWS Organizations durchlaufen {#walking-aws-organizations}

Die AWS-Organizations-API listet die Organisationseinheiten (OUs) und Konten jeweils direkt unter einem einzigen übergeordneten Element auf.  Hier liest das Ankerelement den Stamm der Organisation, sodass keine ID fest codiert ist, und der rekursive Term listet die OUs unter jeder bisher gefundenen OU auf.  Die Hauptabfrage listet dann die Konten im Stamm und in jeder OU auf:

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

Führen Sie sie mit Anmeldedaten für das Verwaltungskonto der Organisation oder einen delegierten Administrator aus.  Die Anmeldedaten werden anhand des Provider-Namens der Relation gewählt, nicht anhand der Zeilen: Eine während des Durchlaufs gefundene Konto-ID wechselt die Anmeldedaten nicht.  Um zwei Organisationen in einer Anweisung zu durchlaufen, binden Sie jede an einen [Provider-Alias](/getting-started/provider-sessions#provider-aliases) mit eigenen Anmeldedaten und geben Sie jedem Alias eine eigene rekursive CTE in derselben `WITH`-Liste.

### Grenzen {#recursive-cte-limits}

Eine rekursive CTE kann ihren rekursiven Term höchstens 1024-mal ausführen und höchstens 100.000 Zeilen erzeugen, einschließlich der Duplikate, die `UNION` später entfernt.  Eine Abfrage, die mehr benötigt, schlägt mit `omnisdk: recursive iteration limit 1024 exceeded` oder `omnisdk: recursive row limit 100000 exceeded` fehl.

`LIMIT` in der Hauptabfrage stoppt die Rekursion nicht.  Ohne eine Bedingung, die den rekursiven Term beendet, gibt die unten auskommentierte Abfrage ihre fünf Zeilen zurück und schlägt dann fehl, wenn die Rekursion das Iterationslimit erreicht:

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

Geben Sie jedem rekursiven Term eine Bedingung, die ihn beendet: ein `WHERE` auf einen Zähler oder einen Join, der keine weiteren untergeordneten Elemente findet, wie in den Hierarchiedurchläufen oben.

### Streaming und Materialisierung {#streaming-and-materialization}

Standardmäßig liest die Hauptabfrage die Zeilen der rekursiven CTE, während die Rekursion noch läuft, mit einer Zeile Vorauslesen auf jeder Stufe.  Anfragen, die von diesen Zeilen abhängen, wie die Bucket-Auflistung oben, starten, bevor der Durchlauf abgeschlossen ist, und `--output jsonl` schreibt die ersten Ergebniszeilen frühzeitig.  Der Schlüssel `recursiveRowsAhead` von [`--preview`](/command-line-usage/global-flags) ändert das Vorauslesen, zum Beispiel `--preview '{"recursiveRowsAhead": 4}'`.

Eine rekursive CTE, die mehr als einmal gelesen wird, zum Beispiel in der Hauptabfrage mit sich selbst verknüpft oder von zwei späteren CTEs gelesen, wird automatisch materialisiert: Die Rekursion wird abgeschlossen, bevor diese Lesevorgänge beginnen.

Die [Sitzungsvariable](/getting-started/session-variables) `recursive_materialize` lässt jede rekursive Abfrage warten, bis ihre Rekursion erfolgreich abgeschlossen ist, bevor die Hauptabfrage startet.  Beim Streaming hat eine Rekursion, die mittendrin fehlschlägt, bereits Zeilen an die Ausgabe weitergegeben; ist `recursive_materialize` gesetzt, gibt eine fehlgeschlagene Rekursion keine Zeilen zurück, nur den Fehler:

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

Die Variable akzeptiert nur `true` oder `false`, wird als `false` gelesen, wenn sie nicht gesetzt wurde, und kehrt mit `UNSET` zu `false` zurück.

### Über den MCP-Server {#recursive-ctes-through-the-mcp-server}

Der [MCP-Server](/command-line-usage/mcp) klassifiziert eine `WITH RECURSIVE`-Anweisung als `unknown`, weil sich die Wirkung jeder Iteration nicht feststellen lässt, bevor sie läuft.  `read_only` lehnt sie ab, `safe` und `delete_safe` fragen nach einer Genehmigung, und `full_access` führt sie aus.

## Best Practices {#best-practices}

1. **CTEs für Lesbarkeit verwenden**: Zerlegen Sie komplexe Abfragen in logische, benannte Komponenten.
2. **Mit Fensterfunktionen kombinieren**: CTEs eignen sich gut in Verbindung mit Fensterfunktionen für fortgeschrittene Analysen.
3. **Mehrere CTEs verketten**: Verweisen Sie in späteren CTEs auf frühere, um komplexe Logik Schritt für Schritt aufzubauen.
4. **Leistung berücksichtigen**: CTEs verbessern zwar die Lesbarkeit, sehr große CTEs können sich jedoch auf die Leistung auswirken. Testen Sie mit Ihren tatsächlichen Datenmengen.
5. **Jede Rekursion beenden**: Geben Sie jedem rekursiven Term eine Bedingung oder einen Join, die bzw. der schließlich keine Zeilen mehr liefert, und bevorzugen Sie `UNION`, wenn die Daten Zyklen enthalten können.

Weitere Informationen zu nicht rekursiven CTEs finden Sie unter [https://sqlite.org/lang_with.html](https://sqlite.org/lang_with.html).
