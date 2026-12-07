---
title: Natives IaC (Preview)
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - Infrastructure as Code
  - iac
  - Sollzustand
  - angleichen
  - Preview
description: "Cloud-Deployments aus einer Ressourcenspezifikation im Sollzustand mit SQL-Anweisungen auf stackql_preview.iac angleichen, als Vorschau prüfen, anwenden, abbauen und wiederherstellen (Preview-Funktion von StackQL)."
image: "/img/stackql-featured-image.png"
---

Siehe auch:  
[[ Transaktionen ]](/language-spec/transactions) [[ Provider-Sitzungen und Secrets ]](/getting-started/provider-sessions) [[` mcp `]](/command-line-usage/mcp) [[ Globale Flags ]](/command-line-usage/global-flags)

StackQL stellt eine Sollzustands-Engine als SQL-Relationen unter `stackql_preview.iac` bereit.  Eine benannte Sammlung von Ressourcen, deklariert in einer JSON-Ressourcenspezifikation oder aus einem eingebauten Blueprint gerendert, wird mit `INSERT` angeglichen, mit `SELECT` als Vorschau geprüft, mit `DELETE` abgebaut und mit `UPDATE` wiederhergestellt.  StackQL zeichnet in einem lokalen Ledger auf, welche Ressourcen es verwaltet, mit ihren Identitäten und Abhängigkeiten, und spätere Läufe gegen dieselbe Sammlung verwenden dieses Ledger, um dieselben Ressourcen zu aktualisieren oder zu entfernen.  Das Ledger hält Eigentümerschaft und Fortschritt fest, keine Kopie der Ressourcenattribute: Der Sollzustand wird bei jedem Lauf mit dem Live-Zustand beim Provider verglichen.

:::caution[Preview]

Natives IaC ist eine Preview-Funktion: Verhalten, Syntax und Ausgabe können sich zwischen Releases ohne Ankündigung ändern, verlassen Sie sich daher in der Produktion nicht darauf.  Die hier beschriebenen SQL-Verben sind in StackQL-Releases ab `v1.1.975` verfügbar.  Releases von `v1.0` bis `v1.1.959` verwendeten stattdessen `SELECT` auf `stackql_preview.iac.run` und `stackql_preview.iac.destroy`; keine der beiden Formen wird mehr akzeptiert.

:::

Natives IaC ist getrennt von [stackql-deploy](https://stackql-deploy.io/), dem StackQL-Deployment-Framework, das gewöhnliche StackQL-Abfragen aus einem Manifest ausführt und keinen eigenen Zustand hält.

## Natives IaC aktivieren {#enabling-native-iac}

Die Relationen existieren nur, wenn StackQL mit dem Preview-Opt-in gestartet wird.  Ohne es schlägt eine Anweisung mit `could not locate table` fehl:

```bash
stackql shell --preview '{"unstable":true}'
```

Dasselbe Flag funktioniert mit `exec`, `srv` und `mcp`.  Der Schlüssel `iacStateRoot` von `--preview` verlegt das Ledger von seinem Standardort unter der Anwendungswurzel (siehe [Ledger und Speicherort des Zustands](#ledger-and-state-location)):

```bash
stackql shell --preview '{"unstable":true,"iacStateRoot":"/srv/stackql/iac"}'
```

Angleichung, Vorschau und Abbau benötigen außerdem Anmeldedaten für die Provider in der Spezifikation, die wie bei jeder anderen Abfrage aufgelöst werden.

## Relationen und Verben {#relations-and-verbs}

<div className="table-stack-mobile">

| Anweisung | Wirkung |
|--|--|
| `INSERT INTO stackql_preview.iac.run` | Gleicht eine Sammlung an den Sollzustand an: erstellt, aktualisiert oder belässt jede Ressource unverändert. |
| `DELETE FROM stackql_preview.iac.run` | Baut die Ressourcen der Sammlung ab und verwendet dabei die Identitäten und Abhängigkeiten im Ledger.  Abhängige Ressourcen werden zuerst gelöscht. |
| `SELECT ... FROM stackql_preview.iac.plan` | Zeigt eine Angleichung als Vorschau: eine Zeile pro Ressource mit ihrer geplanten Aktion und einem Änderungssatz.  Liest das Ledger und den Provider-Zustand; sendet keine Mutationen und schreibt nichts. |
| `INSERT INTO stackql_preview.iac.plan` | Wendet einen von einer Vorschau zurückgegebenen Änderungssatz an. |
| `UPDATE stackql_preview.iac.recover` | Zeichnet ein vom Betreiber geprüftes Ergebnis für einen ausstehenden Ledger-Eintrag auf.  Nur das lokale Ledger; keine Provider-Aufrufe. |
| `SELECT ... FROM stackql_preview.iac.ledger` | Liest Ressourcenidentitäten und Phasen.  Keine Sperren, Journale oder Provider-Aufrufe. |
| `INSERT INTO stackql_preview.iac.run (blueprint, ...)` | Gleicht ein eingebautes Blueprint wie `aws_vpc_subnet` an. |

</div>

<br/>

Jedes andere Verb wird mit einer Meldung abgelehnt, die die zu verwendende Anweisung nennt, zum Beispiel `SELECT` aus `run`:

```sql
/*
SELECT * FROM stackql_preview.iac.run WHERE collection = 'demo';
-- FAILS with use INSERT INTO stackql_preview.iac.run to converge or DELETE FROM stackql_preview.iac.run to destroy
*/
```

### Ermittlung {#discovery}

`SHOW` und `DESCRIBE` listen die Relationen und das, was sie akzeptieren, benötigen keine Sammlung und führen keine Provider-Aufrufe aus:

```sql
SHOW RESOURCES IN stackql_preview.iac;
```

```
|----------------|------------------------------------|
|      name      |                 id                 |
|----------------|------------------------------------|
| run            | stackql_preview.iac.run            |
|----------------|------------------------------------|
| recover        | stackql_preview.iac.recover        |
|----------------|------------------------------------|
| ledger         | stackql_preview.iac.ledger         |
|----------------|------------------------------------|
| plan           | stackql_preview.iac.plan           |
|----------------|------------------------------------|
| aws_vpc_subnet | stackql_preview.iac.aws_vpc_subnet |
|----------------|------------------------------------|
```

`SHOW METHODS` liefert die Verben und erforderlichen Eingaben einer Relation:

```sql
SHOW METHODS IN stackql_preview.iac.run;
```

```
|------------|------------------------------------|---------|
| MethodName |           RequiredParams           | SQLVerb |
|------------|------------------------------------|---------|
| run        | collection, one of                 | INSERT  |
|            | blueprint/resources/resources_file |         |
|------------|------------------------------------|---------|
| destroy    | collection                         | DELETE  |
|------------|------------------------------------|---------|
```

`SHOW METHODS IN stackql_preview.iac.plan` listet `preview` (`SELECT`, erfordert `collection` und `resources`) und `apply` (`INSERT`, erfordert `collection` und `change_set`).  `DESCRIBE stackql_preview.iac.plan` listet die fünf Vorschauspalten, und `DESCRIBE EXTENDED stackql_preview.iac.aws_vpc_subnet` listet die Eingaben eines Blueprints.  `DESCRIBE` auf `run`, `ledger` oder `recover` antwortet, dass die Relation eine Spezifikation statt Spalten entgegennimmt.

## Regeln für Anweisungen {#statement-rules}

- Verwenden Sie immer den vollqualifizierten Namen `stackql_preview.iac.<relation>`.
- Ein `INSERT` benötigt eine Spaltenliste und genau eine `VALUES`-Zeile.
- Jeder Wert ist ein String- oder numerisches Literal; Ausdrücke wie `concat(...)` werden abgelehnt.  JSON steht in einem SQL-String-Literal.  [Sitzungsvariablen](/getting-started/session-variables) (`$name`) werden zuerst zu Literalen aufgelöst und werden akzeptiert.
- `WHERE` akzeptiert nur Prädikate der Form `column = literal`, verknüpft mit `AND`; `LIKE`, `>`, `OR` und `ORDER BY` werden abgelehnt.
- Mit `RETURNING *` gibt eine Anweisung ihre Ergebniszeilen zurück.  Ohne es läuft eine Angleichung oder ein Abbau trotzdem vollständig durch, gibt keine Zeilen zurück und schlägt fehl, wenn eine Ressource fehlgeschlagen oder offen ist.
- Eine fehlgeschlagene, mit Fehler abgebrochene oder offene Ressource lässt die Anweisung fehlschlagen, und `stackql exec` beendet sich mit Status `1`; die Diagnosezeilen werden mit `RETURNING *` trotzdem zurückgegeben.

## Parameter {#parameters}

| Parameter | Verwendet von | Regel |
|--|--|--|
| `collection` | jeder Anweisung | Erforderlich.  Das Schlüsselpräfix im Ledger, der Geltungsbereich der Lease und die Art, wie spätere Läufe dieselben Ressourcen adressieren. |
| `resources` | `run` `INSERT`, `plan` `SELECT` | Eine [Ressourcenspezifikation](#resource-specification) als Inline-JSON.  Die einzige Quelle, die eine Vorschau akzeptiert. |
| `resources_file` | `run` `INSERT` | Pfad zu einer JSON-Spezifikationsdatei, die vom StackQL-Prozess gelesen wird. |
| `blueprint` | `run` `INSERT` | Ein Handle eines [Blueprints](#blueprints), zum Beispiel `aws_vpc_subnet`; seine Eingaben sind weitere Spalten. |
| `inputs` | `run` `INSERT`, `plan` | Ein JSON-Objekt mit Eingaben für die Bindungen.  JSON-Zahlen behalten ihre Genauigkeit; Strings sind literale Werte, kein SQL und keine Vorlagen. |
| `inputs_file` | `run` `INSERT`, `plan` | Pfad zu einer Datei mit demselben Objekt.  Geben Sie `inputs` oder `inputs_file` an, nicht beides. |
| `state` | jeder Anweisung | Optionaler Verzeichnisname, relativ zur und innerhalb der IaC-Zustandswurzel.  Standard: die Wurzel selbst. |
| `region` und jede andere Spalte | `run`, `plan` | Wird von StackQL nicht ausgewertet: als Ausführungsbereich des Laufs (Provider-Parameter) durchgereicht.  Von `ledger` und `recover` abgelehnt. |
| `run_id` | `run` | Optional.  StackQL versieht jede Ausführung mit einer eindeutigen ID der Form `<UTC timestamp>-<random>`, wenn sie fehlt; eine explizite ID muss innerhalb des Zustandsverzeichnisses eindeutig sein. |
| `prune` | `run` `INSERT`, `plan` `SELECT` | Optional, `0` (Standard) oder `1`.  Mit `1` werden Ressourcen gelöscht, die im Ledger der Sammlung aufgezeichnet sind, aber in der Spezifikation fehlen.  Siehe [Weggelassene Ressourcen bereinigen](#pruning-omitted-resources).  Ab `v1.2.1028`. |
| `change_set` | `plan` `INSERT` | Erforderlich.  Der `change_set`-String aus einer Vorschauzeile. |
| `keys` | `run` `DELETE` | Optional.  Ein nicht leeres JSON-Array von Ressourcenschlüsseln für einen teilweisen Abbau, zum Beispiel `'["aws/ec2/subnet"]'`. |
| `resource_key` | `ledger`, `recover` | Optionaler Filter bei `ledger`; erforderlich bei `recover`. |
| `version`, `outcome`, `identity` | `recover` | Siehe [Wiederherstellung](#recovery). |

<br/>

`INSERT INTO stackql_preview.iac.run` benötigt genau eines von `blueprint`, `resources` oder `resources_file`.  `SELECT FROM stackql_preview.iac.plan` erfordert `collection` und `resources`.  `ledger` akzeptiert nur `collection`, `state` und `resource_key`.  `recover` akzeptiert `collection`, `state`, `resource_key` und `version` in `WHERE` und nur `outcome` und `identity` in `SET`.

## Ressourcenspezifikation {#resource-specification}

Eine Spezifikation ist eine JSON-Liste von Ressourcen oder ein Objekt, dessen Member `resources` diese Liste ist.  Ressourcenschlüssel müssen eindeutig sein.  Jede Ressource nennt ihren Provider, die `service.resource`-Adresse, über die sie erstellt wird, das Antwortfeld mit ihrer Identität und den Anfrageparameter, der sie über diese Identität adressiert, zusammen mit ihren gewünschten Eigenschaften und ihren Abhängigkeiten von anderen Ressourcen.  Die folgende Spezifikation aus den [omnisdk-Beispielen](https://github.com/stackql-labs/omnisdk/tree/main/cicd/examples/aws-vpc-subnet) deklariert eine AWS-VPC und ein Subnetz, das von ihr abhängt:

```json
{
  "resources": [
    {
      "key": "aws/ec2/vpc",
      "provider": "aws",
      "address": "ec2.vpcs",
      "identity": "line_items.VpcId",
      "addressed_by": "VpcId",
      "write_once": {
        "TagSpecification.1.ResourceType": "vpc",
        "TagSpecification.1.Tag.1.Key": "resource-key"
      },
      "desired": {
        "CidrBlock": "10.42.0.0/16",
        "TagSpecification.1.Tag.1.Value": {"from": "self", "attribute": "key"}
      }
    },
    {
      "key": "aws/ec2/subnet",
      "provider": "aws",
      "address": "ec2.subnets",
      "identity": "line_items.SubnetId",
      "addressed_by": "SubnetId",
      "write_once": {
        "TagSpecification.1.ResourceType": "subnet",
        "TagSpecification.1.Tag.1.Key": "resource-key",
        "TagSpecification.1.Tag.1.Value": {"from": "self", "attribute": "key"}
      },
      "desired": {"CidrBlock": "10.42.1.0/24"},
      "inbound": [{"from": "aws/ec2/vpc", "as": "VpcId"}]
    }
  ]
}
```

| Feld | Bedeutung |
|--|--|
| `key` | Eindeutiger Ressourcenschlüssel innerhalb der Sammlung. |
| `provider`, `address` | Der Provider und die `service.resource`, über die die Ressource erstellt wird. |
| `identity` | Das Antwortfeld mit der ID der Ressource. |
| `addressed_by` | Der Anfrageparameter, der diese ID für Lese-, Aktualisierungs- und Löschvorgänge entgegennimmt. |
| `write_once` | Anfrageeingaben, die nur beim Erstellen der Ressource gesendet werden. |
| `desired` | Eigenschaften, die bei jeder Angleichung gepflegt werden.  Ein Wert kann eine typisierte Bindung wie `{"from": "self", "attribute": "key"}` sein, eine Eingabe, ein Umgebungswert oder ein Attribut einer anderen Ressource. |
| `inbound` | Abhängigkeiten: `[{"from": "<key>", "as": "<parameter>"}]` übergibt die Identität der Ressource `<key>` als `<parameter>` und legt die Reihenfolge der Ressourcen für Erstellung und Abbau fest. |

<br/>

Die nicht mehr unterstützten Felder `params` und `correlationParam` werden abgelehnt.  Das vollständige Format ist durch [omnisdk](https://github.com/stackql-labs/omnisdk) definiert.

## Angleichung {#converge}

Ein `INSERT` in `stackql_preview.iac.run` mit einer Spezifikationsdatei, dem Namen der Sammlung und dem Ausführungsbereich gleicht die Sammlung an:

```sql
INSERT INTO stackql_preview.iac.run (resources_file, collection, state, region)
VALUES ('/path/to/resources.json', 'my-collection', 'demo', 'ap-southeast-2')
RETURNING *;
```

Ergebniszeilen haben `key` (`<collection>/<resource_key>`), `status` und `identity`.  Dieselbe Anweisung erneut auszuführen prüft die Idempotenz: Die Identitäten dürfen sich nicht ändern, und nichts wird dupliziert.  `status = 'applied'` wird auch für eine Ressource gemeldet, die keine Änderung brauchte.  Gleichen Sie weiterhin mit dem neuesten Sollzustandsdokument an: Ein älteres Dokument erneut anzuwenden ist eine Änderung und kann das Entfernen von Feldern anfordern, die das ältere Dokument nicht deklariert.

### Blueprints {#blueprints}

Ein Blueprint rendert eine Spezifikation aus wenigen Eingaben.  `aws_vpc_subnet` ist eine VPC und ein Subnetz darin; `region`, `vpc_cidr` und `subnet_cidr` sind erforderlich, und `vpc_tags` und `subnet_tags` sind JSON-Objekte.  Seine CIDR-Blöcke sind unveränderlich, daher wird eine Änderung an ihnen abgelehnt, statt die Ressourcen zu ersetzen, und Tags werden beim Erstellen angewendet und nicht angeglichen:

```sql
INSERT INTO stackql_preview.iac.run (blueprint, collection, region, vpc_cidr, subnet_cidr)
VALUES ('aws_vpc_subnet', 'my-vpc', 'ap-southeast-2', '10.42.0.0/16', '10.42.1.0/24')
RETURNING *;
```

Eine fehlende Eingabe schlägt fehl, bevor etwas gesendet wird, zum Beispiel `omnisdk: vpc_cidr is required`.

## Vorschau und Anwenden {#preview-and-apply}

Ein `SELECT` auf `stackql_preview.iac.plan` mit einer Inline-Spezifikation zeigt die Angleichung als Vorschau, ohne etwas zu ändern:

```sql
SELECT resource_key, action, reason, depends_on, change_set
FROM stackql_preview.iac.plan
WHERE collection = 'my-collection' AND resources = '<inline JSON specification>';
```

`action` ist `create`, `update`, `replace`, `no-op` oder `unknown` (gemeldet zum Beispiel für eine Ressource, die von einer noch nicht erstellten abhängt).  `depends_on` ist ein JSON-Array.  Jede Zeile trägt denselben `change_set`, den ein `INSERT` in dieselbe Relation anwendet:

```sql
INSERT INTO stackql_preview.iac.plan (collection, change_set)
VALUES ('my-collection', '<change_set>')
RETURNING status;
```

- Verwenden Sie dieselben Werte für `collection` und `state`, dieselben Bereichsspalten und dieselben Eingaben wie bei der Vorschau.
- Das Anwenden prüft den Plan unter der Lease der Sammlung erneut und wird als veraltet abgelehnt, wenn sich der Zustand seit der Vorschau geändert hat; erstellen Sie dann eine neue Vorschau.
- Der Änderungssatz ist JSON in einem SQL-String-Literal, daher muss jedes `'` und jedes `\` darin verdoppelt werden.

## Abbau {#destroy}

Ein `DELETE` aus `stackql_preview.iac.run` mit derselben Sammlung, demselben Zustand und demselben Bereich wie bei der Angleichung baut die Sammlung ab, abhängige Ressourcen zuerst:

```sql
DELETE FROM stackql_preview.iac.run
WHERE collection = 'my-collection' AND state = 'demo' AND region = 'ap-southeast-2'
RETURNING *;
```

Ergebniszeilen haben `key`, `status` und, wenn eine Ressource nicht abgebaut wurde, `reason`.  Eine Zeile mit `status = 'outstanding'` bedeutet, dass die Ressource bestehen bleibt, und die Anweisung schlägt mit `IaC operation did not complete successfully for key <key> (status outstanding); inspect the journal` fehl.

Mit `keys` werden nur die genannten Ressourcen abgebaut.  Eine leere Auswahl ist ein Fehler, und eine Ressource, von der beibehaltene Ressourcen abhängen, wird nicht gelöscht:

```sql
DELETE FROM stackql_preview.iac.run
WHERE collection = 'my-collection' AND state = 'demo' AND region = 'ap-southeast-2'
  AND keys = '["aws/ec2/subnet"]'
RETURNING *;
```

Entfernen Sie nach einem teilweisen Abbau die gelöschten Deklarationen aus der Spezifikation, bevor Sie erneut angleichen: Ohne [Bereinigung](#pruning-omitted-resources) löscht das Weglassen einer Ressource diese nicht, und ihre Deklaration erneut anzuwenden erstellt sie neu.

## Weggelassene Ressourcen bereinigen {#pruning-omitted-resources}

Ab `v1.2.1028` kann eine Angleichung auch löschen, was die Spezifikation nicht mehr deklariert.  Übergeben Sie den vollständigen Sollzustand mit `prune = 1`.  Das Ledger liefert die Identität jeder weggelassenen Ressource; StackQL gleicht zuerst die beibehaltenen Ressourcen an und löscht dann die weggelassenen, abhängige Ressourcen zuerst:

```sql
INSERT INTO stackql_preview.iac.run (resources_file, collection, state, region, prune)
VALUES ('/path/to/smaller-collection.json', 'my-collection', 'demo', 'ap-southeast-2', 1)
RETURNING *;
```

Um die Löschungen vorher zu prüfen, ergänzen Sie die Vorschau um `prune = 1`.  Jede weggelassene Ressource wird mit `action = 'delete'` und `reason = 'Omitted from desired state'` zurückgegeben, und der zurückgegebene Änderungssatz enthält die Bereinigung, sodass sein Anwenden mit `INSERT INTO stackql_preview.iac.plan` genau das löscht, was die Vorschau gezeigt hat:

```sql
SELECT resource_key, action, reason, change_set
FROM stackql_preview.iac.plan
WHERE collection = 'my-collection' AND resources = '<inline JSON specification>' AND prune = 1;
```

Die Bereinigung wird in diesen Fällen abgelehnt, bevor etwas geändert wird:

- Die Spezifikation ist leer: `omnisdk: pruning requires a nonempty desired state; use Destroy to remove the whole collection`.  Verwenden Sie [`DELETE FROM stackql_preview.iac.run`](#destroy), um eine ganze Sammlung zu entfernen.
- Eine weggelassene Ressource hat keine bestätigte Identität im Ledger, zum Beispiel nach einem unterbrochenen Lauf: `omnisdk: cannot prune <key> without a confirmed identity`.  Klären Sie dies zuerst per [Wiederherstellung](#recovery).
- Eine beibehaltene Ressource hängt von einer weggelassenen ab: `omnisdk: cannot prune <key>: retained resource <key> depends on it`.

`prune` akzeptiert nur `0` oder `1`; jeder andere Wert schlägt mit `IaC prune must be 0 or 1` fehl.  Lassen Sie `prune` weg, um Ressourcen zu behalten, die in der Spezifikation fehlen.

## Ledger und Speicherort des Zustands {#ledger-and-state-location}

Die Zustandswurzel ist `<approot>/iac`, wobei die Anwendungswurzel standardmäßig `.stackql` unter dem Arbeitsverzeichnis des StackQL-Prozesses ist (oder der Wert von [`--approot`](/command-line-usage/global-flags)); `iacStateRoot` in `--preview` überschreibt sie.  Das Ledger liegt in `<root>/ledger/<collection>/` und die Lauf-Journale in `<root>/journal/`; mit `state = 'demo'` wandern sie nach `<root>/demo/ledger/<collection>/` und `<root>/demo/journal/`.  Ein `state`-Wert muss ein relativer Name innerhalb der Wurzel sein.  Bei aktivierter [Zugriffsverwaltung](/command-line-usage/access-management) wird die Wurzel zusätzlich nach dem `tenant`-Attribut oder der Principal-ID des Aufrufers aufgeteilt.  Dateipfade (`resources_file`, `inputs_file`, `@file`-Overlays) beziehen sich auf das Dateisystem des StackQL-Prozesses, bei einem MCP- oder PostgreSQL-Wire-Server also auf den Server-Host.

Die folgende Abfrage liest die Identität und Phase jeder Ressource in einer Sammlung:

```sql
SELECT resource_key, identity, phase, version
FROM stackql_preview.iac.ledger
WHERE collection = 'my-collection' AND state = 'demo';
```

Ledger-Spalten sind `address`, `addressed_by`, `collection`, `depends_on`, `identity`, `key`, `phase` (`live` oder `pending`), `provider`, `resource_key` und `version`.  Die `identity` einer `pending`-Zeile ist die vorherige festgeschriebene Identität, kein Beweis dafür, dass die ausstehende Operation stattgefunden hat.

Halten Sie `collection`, `state`, die Bereichsspalten, die Zustandswurzel und jedes [Dokument-Overlay](#provider-overlays) für jeden Lauf eines Deployments gleich: Ein anderer Ledger-Ort kann doppelte Ressourcen erzeugen.  Löschen, verschieben oder bearbeiten Sie niemals das Ledger oder die Journale, um einen Fehler zu umgehen, und wechseln Sie niemals zu einem neuen Sammlungsnamen, um einen Fehler zu umgehen; prüfen Sie zuerst die zurückgegebenen Zeilen und das Journal.

## Wiederherstellung {#recovery}

Eine unterbrochene oder fehlgeschlagene Operation kann einen Ledger-Eintrag im Zustand `pending` hinterlassen, zum Beispiel eine Erstellung mit unbekanntem Ergebnis oder eine Löschung, die der Provider nicht abgeschlossen hat.  Solange ein Eintrag aussteht, schlägt ein Abbau mit `<key> has unresolved intent; recover its outcome before destroying this collection` fehl, und eine Vorschau, die den Schlüssel enthält, schlägt mit `<key> has unresolved intent; recover it before planning` fehl.  Nichts wird automatisch wiederholt.

1. Lesen Sie den Eintrag und notieren Sie seine `version`:

   ```sql
   SELECT resource_key, identity, phase, version
   FROM stackql_preview.iac.ledger
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet';
   ```

2. Ermitteln Sie das tatsächliche Ergebnis beim Provider und bestätigen Sie, dass die Operation nicht mehr läuft.  Prüfen Sie Abschluss und Bereitschaft, nicht nur die Existenz; Tags sind kein Beweis.

3. Zeichnen Sie das Ergebnis mit der Version aus Schritt 1 auf (und mit `state`, wenn das Deployment einen verwendet).  `absent` bereinigt eine ungeklärte erste Erstellung:

   ```sql
   UPDATE stackql_preview.iac.recover SET outcome = 'absent'
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet' AND version = '1'
   RETURNING *;
   ```

   `applied` zeichnet eine abgeschlossene Operation mit ihrer geprüften Identität auf:

   ```sql
   UPDATE stackql_preview.iac.recover SET outcome = 'applied', identity = 'subnet-0123456789abcdef0'
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet' AND version = '3'
   RETURNING *;
   ```

4. Führen Sie die ursprüngliche Angleichung mit derselben Sammlung, demselben Zustand, denselben Eingaben und derselben Spezifikation erneut aus.

`absent` wird abgelehnt, sofern der Eintrag nicht eine erste Erstellung ohne vorherige Identität und ohne abhängige Ressourcen ist.  `applied` benötigt `identity` und kann keine vorherige Identität ersetzen.  Ergebniszeilen haben `key`, `identity` und `status` (`recovered_absent` oder `recovered_applied`).  Eine veraltete Version wird abgelehnt (`ledger: version conflict: recovery observed 2, current 1`), ebenso ein Eintrag, der nicht aussteht (`<collection>/<key> is not pending`).  Jede Wiederherstellung schreibt eine dauerhafte Zusicherung in das Journal.

## Provider-Overlays {#provider-overlays}

Ein Deployment, das Änderungen an Provider-Dokumenten braucht, etwa eine Update-Route, die dem veröffentlichten Provider fehlt, kann vor der Angleichung mit [`SET "$.document_merge"`](/getting-started/provider-sessions#document-merge) ein Overlay auf die Sicht der Sitzung auf die Provider-Dokumente anwenden:

```sql
SET "$.document_merge" = '@/absolute/path/merge.json';

INSERT INTO stackql_preview.iac.run (collection, region, resources_file, inputs_file)
VALUES ('my-collection', 'ap-southeast-2', '/path/to/resources.json', '/path/to/inputs.json')
RETURNING *;

UNSET "$.document_merge";
```

Das Overlay gilt nur für die Sitzung, daher braucht eine neu geöffnete Shell das `SET` erneut, bevor das Deployment fortgesetzt wird.

## Über den MCP-Server {#through-the-mcp-server}

Starten Sie den [MCP-Server](/command-line-usage/mcp) mit dem Preview-Opt-in, zum Beispiel `stackql mcp --mcp.server.type=stdio --preview '{"unstable":true}'`.  [`run_select_query`](/mcp/run_select_query) führt `SELECT` auf `plan` und `ledger`, `SHOW` und `DESCRIBE` aus; [`run_mutation_query`](/mcp/run_mutation_query) führt die Anweisungen `INSERT`, `DELETE` und `UPDATE` aus.  Jeder Tool-Aufruf ist eine neue Sitzung, setzen Sie daher ein `SET "$.document_merge" = ...;` und die Anweisung, die es braucht, in denselben `sql`-Batch.  Der Servermodus entscheidet über jeden Aufruf:

| Anweisung | Klasse | `read_only` | `safe` (Standard) | `delete_safe` | `full_access` |
|--|--|--|--|--|--|
| `SELECT` auf `plan` oder `ledger`, `SHOW`, `DESCRIBE` | `select` | erlaubt | erlaubt | erlaubt | erlaubt |
| `INSERT INTO` `run` oder `plan`, `UPDATE` `recover` | `mutation_create` | abgelehnt | Genehmigung | erlaubt | erlaubt |
| `DELETE FROM` `run`; `INSERT INTO` `run` mit einer Spalte `prune` (ab `v1.2.1028`) | `mutation_delete` | abgelehnt | Genehmigung | Genehmigung | erlaubt |
| Ein Batch mit `SET` oder `UNSET` | `unknown` | abgelehnt | Genehmigung | Genehmigung | erlaubt |

<br/>

Angleichung und Abbau können länger dauern als das `request_timeout` des Servers.  Ist die [Tasks-Erweiterung](/command-line-usage/mcp#tasks) auf dem Server aktiviert und vom Client deklariert, läuft ein einzelnes `INSERT` oder `DELETE` auf `stackql_preview.iac.run` oder `INSERT` auf `stackql_preview.iac.plan` als Task mit eigenem Timeout (Standard 30 Minuten); ein Batch, der zusätzlich `SET` enthält, läuft synchron.  Eine Angleichung oder ein Abbau mit Timeout kann bereits Ressourcen geändert haben; lesen Sie daher das Ledger, bevor Sie es erneut versuchen.  Ist die [Skills-Erweiterung](/command-line-usage/mcp#skills) aktiviert, stellt der Server dem Agenten außerdem einen Skill `stackql-iac` bereit, der diese Anweisungen beschreibt.

## Berechtigungen {#permissions}

Bei aktivierter [Zugriffsverwaltung](/command-line-usage/access-management) erfordert eine Angleichung `execute` auf `host/sql/insert` und `host/iac/run`, ein Abbau `host/sql/delete` und `host/iac/destroy` und eine Wiederherstellung `host/sql/update` und `host/iac/recover`, zusätzlich zu den Berechtigungen für Provider-Operationen und Anmeldedaten, die die Ressourcen benötigen.  Eine Angleichung mit `prune = 1` und ein `INSERT` in `plan`, das einen Änderungssatz mit Bereinigung anwendet, erfordern außerdem `execute` auf `host/iac/destroy`.

## Fehlerbehebung {#troubleshooting}

- `'state' must name a directory inside the iac state root`: Verwenden Sie einen relativen Namen ohne `..`.
- `ledger accepts collection, state and optional resource_key predicates`: Entfernen Sie `region` und andere Bereichsspalten aus Ledger-Abfragen.
- Anmeldedatenfehler beim Abbau: Die `--auth`-Konfiguration wird nur für den Provider der ersten Ressource einer Angleichung oder Vorschau übergeben.  Ein Abbau und die Provider nach dem ersten lösen Anmeldedaten aus den eigenen Einstellungen des Provider-Dokuments und aus Umgebungsvariablen auf.
- Ein fehlgeschlagener Lauf, der seine Ressourcen als kompensiert und keine als offen meldet, hinterlässt Tombstones für diese Schlüssel im Ledger.  Prüfen Sie beim Provider, dass die alten Ressourcen entfernt sind, bevor Sie erneut angleichen.
