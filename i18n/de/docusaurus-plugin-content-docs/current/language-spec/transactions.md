---
title: Transaktionen
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - Transaktionen
  - begin
  - commit
  - rollback
  - Kompensation
description: "BEGIN, COMMIT und ROLLBACK in StackQL: INSERT-Anweisungen gegen Provider gruppieren, sodass ein Rollback die Ressourcen verwirft oder löscht, die sie erstellen würden, mit dauerhaften Journalen, Wiederherstellung und Konfiguration pro Sitzung."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

Gruppiert Provider-Anweisungen so, dass sie gemeinsam committet oder durch Löschen der von ihnen erstellten Ressourcen zurückgerollt werden.  Verfügbar in StackQL-Releases ab `v1.1.959`.

Siehe auch:  
[[` INSERT `]](/language-spec/insert) [[` SET `]](/language-spec/set) [[ Natives IaC (Preview) ]](/getting-started/native-iac) [[ Globale Flags ]](/command-line-usage/global-flags)

* * *

## Syntax {#syntax}

*beginStatement::=*

<RailroadDiagram
type="begin"
/>

*commitStatement::=*

<RailroadDiagram
type="commit"
/>

*rollbackStatement::=*

<RailroadDiagram
type="rollback"
/>

&nbsp;  
&nbsp;  

```sql
{ BEGIN | START TRANSACTION };
COMMIT;
ROLLBACK;
```

Cloud-APIs haben keine eigenen Transaktionen, daher implementiert StackQL eine Transaktion als Kompensation: Jede Provider-Mutation in der Transaktion wird in einem dauerhaften Journal aufgezeichnet, und `ROLLBACK` macht ausgeführte Mutationen rückgängig, indem es die Umkehroperation aufruft, die der Provider deklariert (für eine Erstellung das Löschen).  Das ist keine Datenbankisolation: Andere Clients sehen jede Änderung, sobald der Provider sie anwendet, und für das SQL-Backend wird keine Isolation emuliert.

Ab `v1.1.959` wird jede Transaktion von der `omnisdk`-Transaktionsunterstützung der Engine ausgeführt, ohne dass eine Konfiguration nötig ist.  Die früheren Transaktionskoordinatoren und das Flag `--acid` wurden in diesem Release entfernt.

## Verhalten {#behaviour}

Im standardmäßigen `lazy`-Modus wird eine Mutation innerhalb einer Transaktion in eine Warteschlange gestellt statt gesendet, und `ROLLBACK` verwirft die Warteschlange, sodass die folgenden Anweisungen nichts an den Provider senden:

```sql
BEGIN;
INSERT INTO google.compute.networks (project, data__name, data__autoCreateSubnetworks)
SELECT 'my-project', 'txn-network-01', false;
ROLLBACK;
```

```
transaction begun: Y2JI4I55B3LQLDIFFS2VUCYNT5
mutating statement queued
Rollback OK
```

- `BEGIN` gibt `transaction begun: <id>` aus, eine in die Warteschlange gestellte Mutation gibt `mutating statement queued` aus, `COMMIT` gibt `transaction committed` aus und `ROLLBACK` gibt `Rollback OK` aus.
- Nur Erstellungen können committet werden: ein `INSERT` über eine Provider-Methode, deren `inverse`-Deklaration die Löschmethode und das Antwortfeld nennt, das die erstellte Ressource identifiziert.  `UPDATE`, `DELETE`, `REPLACE` und andere Mutationen sowie ein `INSERT` über eine Methode ohne deklarierte Umkehroperation schlagen fehl, bevor etwas an den Provider gesendet wird, im `lazy`-Modus bei `COMMIT` oder im `eager`-Modus bei der Ausführung.  Deklarationen von Umkehroperationen sind neu, und die meisten veröffentlichten Provider-Methoden haben noch keine; prüfen Sie daher einen Provider, bevor Sie sich für ihn auf eine Transaktion verlassen.  Provider-Autoren deklarieren sie wie unter [StackQL-Provider entwickeln](/developers/developing-stackql-providers#transaction-inverses) beschrieben.
- Im `lazy`-Modus werden Mutationen aus der Warteschlange bei `COMMIT` gesendet.  Ein Lesezugriff oder eine Anweisung mit `RETURNING` sendet zuerst die Mutationen aus der Warteschlange, damit sie deren Wirkung sieht.  Im `eager`-Modus wird jede Mutation bei ihrer Ausführung gesendet, und `ROLLBACK` löscht die bereits erstellten Ressourcen.  Der Modus wird über [`$.transaction`](#transaction-configuration) gesetzt oder über `rollback_type` im Flag [`--session`](/command-line-usage/global-flags) (`nop`, der Standard, wählt `lazy`; `eager` wählt `eager`).
- Innerhalb einer Transaktion beendet die erste fehlschlagende Anweisung den Batch.  Ein Syntaxfehler oder eine lokale DDL-Anweisung (`CREATE TABLE`, `CREATE VIEW`, `CREATE MATERIALIZED VIEW`) wird abgelehnt und bricht die Transaktion ab; `COMMIT` wird dann bis zu einem `ROLLBACK` verweigert.  Außerhalb einer Transaktion verhält sich lokale DDL wie bisher.
- `SET`, `UNSET` und andere Anweisungen, die keine Lesezugriffe oder Erstellungen bei Providern sind, werden innerhalb einer Transaktion mit `statement cannot execute inside a provider transaction` abgelehnt.  Konfigurieren Sie die Sitzung vor `BEGIN`.
- Verschachtelte Transaktionen werden abgelehnt, und `COMMIT` oder `ROLLBACK` ohne offene Transaktion schlägt mit `no active provider transaction` fehl.
- `stackql exec` beendet sich mit Status `1`, wenn eine Anweisung in einer Transaktion fehlschlägt.
- Lese-Cursor müssen vor `COMMIT` oder `ROLLBACK` vollständig gelesen werden.  PostgreSQL-Clients, die Transaktionen implizit öffnen (SQLAlchemy, psycopg), brauchen eine `AUTOCOMMIT`-Verbindung, um lokale DDL auszuführen.

Das Journal und die Transaktionsdatensätze werden zusammen mit dem Zustand des [nativen IaC](/getting-started/native-iac#ledger-and-state-location) unter `<approot>/iac` gehalten: Transaktionsdatensätze in `ledger/<collection>/.transactions/` und Journale in `journal/txn-<id>.jsonl`.

## Transaktionsstatus {#transaction-status}

`stackql_preview.txn.status` gibt `id`, `status`, `version` und die ausstehenden Mutationen `pending` (ein JSON-Array) der offenen Transaktion zurück und nimmt keine Prädikate entgegen:

```sql
BEGIN;
SELECT * FROM stackql_preview.txn.status;
ROLLBACK;
```

```
transaction begun: SHFQN2KCDNFPWNN6XXWPC22KX4
|----------------------------|--------|---------|---------|
|             id             | status | version | pending |
|----------------------------|--------|---------|---------|
| SHFQN2KCDNFPWNN6XXWPC22KX4 | active |       4 | null    |
|----------------------------|--------|---------|---------|
Rollback OK
```

## Transaktionskonfiguration {#transaction-configuration}

Standardmäßig verwendet eine Transaktion die Sammlung `sql` in der IaC-Zustandswurzel.  `SET "$.transaction"` ersetzt die Konfiguration für die nächste Transaktion der Sitzung; sie muss ein vollständiges JSON-Objekt sein, benötigt eine `collection` und kann nicht geändert werden, solange eine Transaktion offen ist:

```sql
SET "$.transaction" = '{"collection": "demo", "mode": "lazy"}';
BEGIN;
SELECT * FROM stackql_preview.txn.status;
COMMIT;
```

| Schlüssel | Beschreibung |
|--|--|
| `collection` | Erforderlich.  Ledger-Sammlung, in der die Transaktion ihre Ressourcen aufzeichnet. |
| `state` | Optionales Verzeichnis unter der IaC-Zustandswurzel, wie beim nativen IaC. |
| `mode` | `lazy` oder `eager`; überschreibt `rollback_type`. |
| `keys`, `targets` | Explizite Ressourcenadressierung.  `targets` ordnet einer Relation ihren Ressourcenschlüssel, ihr Identitätsfeld und ihren Adressierungsparameter zu, zum Beispiel `{"aws.ec2.vpcs": {"key": "vpc", "identity": "VpcId", "addressed_by": "VpcId"}}`.  Nur nötig, wenn sich die Identität einer Erstellung nicht aus der deklarierten Umkehroperation des Providers ableiten lässt. |
| `lease_seconds` | Lease, die auf der Sammlung gehalten wird.  Standard `300`. |
| `timeout_seconds` | Maximale Ausführungsdauer.  Standard `900`. |
| `resume_id` | ID einer früheren Transaktion, die fortgesetzt werden soll; siehe [Wiederherstellung](#recovery). |

<br/>

`UNSET "$.transaction"` stellt die Standardwerte wieder her.  Provider-Aliasse (`$.providers`) können innerhalb einer Transaktion nicht verwendet werden.

## Wiederherstellung {#recovery}

Ein Prozess, der sich mit einer offenen Transaktion beendet, hinterlässt sie im Journal, und ihre Lease läuft nach `lease_seconds` ab.  Um sie abzuschließen, verbinden Sie sich erneut, setzen dieselbe Sammlung und denselben Zustand mit `resume_id` und führen dann `BEGIN` aus; lesen Sie vor allem anderen den Status und führen Sie dann `COMMIT` oder `ROLLBACK` aus:

```sql
SET "$.transaction" = '{"collection": "demo", "resume_id": "SHFQN2KCDNFPWNN6XXWPC22KX4"}';
BEGIN;
SELECT * FROM stackql_preview.txn.status;
ROLLBACK;
```

Stoppen oder isolieren Sie zuerst den vorherigen Prozess: Eine Lease kann Provider-Anfragen, die bereits unterwegs sind, nicht abschotten.  Eine abgeschlossene Transaktions-ID kann nicht fortgesetzt werden.

Ist das Ergebnis einer Mutation ungewiss, prüfen Sie den Zustand beim Provider und zeichnen Sie ihn dann mit `stackql_preview.txn.recover` auf.  Übergeben Sie dabei die `version` der Transaktion aus dem Status, ein JSON-Array `resources` aus `key`, `outcome` (`applied` oder `absent`), der beobachteten `version` der Ressource und, für eine angewendete Erstellung, der geprüften `identity`, sowie `continue`: `'true'` bestätigt, dass die Anweisung abgeschlossen wurde, `'false'` bricht sie für einen nachfolgenden Rollback ab.  Die Wiederherstellung sendet keine Anfrage an den Provider:

```sql
SELECT * FROM stackql_preview.txn.recover
WHERE version = '7'
  AND resources = '[{"key": "item", "outcome": "applied", "version": "2", "identity": "id-0123"}]'
  AND continue = 'false';
ROLLBACK;
```

## Berechtigungen {#permissions}

Bei aktivierter [Zugriffsverwaltung](/command-line-usage/access-management) erfordern `BEGIN`, `COMMIT` und `ROLLBACK` jeweils `execute` auf `host/sql/begin`, `host/sql/commit` und `host/sql/rollback`, und Prüfungen von Eigentümerschaft und Berechtigungen gelten für jede Operation in der Transaktion.  Ohne sie ist eine offene Transaktion an ihre Sitzung gebunden, aber eine dauerhafte Transaktions-ID begründet keine Eigentümerschaft durch einen Benutzer.
