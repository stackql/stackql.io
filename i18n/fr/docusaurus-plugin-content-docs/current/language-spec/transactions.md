---
title: Transactions
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - transactions
  - begin
  - commit
  - rollback
  - compensation
description: "BEGIN, COMMIT et ROLLBACK dans StackQL : regrouper des instructions INSERT de provider pour qu'une annulation abandonne ou supprime les ressources qu'elles créeraient, avec journaux durables, récupération et configuration par session."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

Regroupe des instructions de provider afin qu'elles soient validées ensemble, ou annulées en supprimant les ressources qu'elles ont créées.  Disponible à partir de StackQL `v1.1.959`.

Voir aussi :  
[[` INSERT `]](/language-spec/insert) [[` SET `]](/language-spec/set) [[ IaC native (préversion) ]](/getting-started/native-iac) [[ Options globales ]](/command-line-usage/global-flags)

* * *

## Syntaxe {#syntax}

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

Les API cloud n'ont pas de transactions propres ; StackQL implémente donc une transaction sous forme de compensation : chaque mutation de provider de la transaction est enregistrée dans un journal durable, et `ROLLBACK` annule les mutations exécutées en appelant l'opération inverse que déclare le provider (pour une création, la suppression).  Il ne s'agit pas d'une isolation de base de données : les autres clients voient chaque modification dès que le provider l'applique, et aucune isolation n'est émulée pour le backend SQL.

À partir de `v1.1.959`, chaque transaction est exécutée par la prise en charge des transactions `omnisdk` du moteur, sans aucune configuration nécessaire.  Les anciens coordinateurs de transactions et l'option `--acid` ont été supprimés dans cette version.

## Comportement {#behaviour}

Dans le mode différé (`lazy`) par défaut, une mutation à l'intérieur d'une transaction est mise en file d'attente au lieu d'être envoyée, et `ROLLBACK` abandonne la file d'attente ; les instructions suivantes n'envoient donc rien au provider :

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

- `BEGIN` affiche `transaction begun: <id>`, une mutation mise en file d'attente affiche `mutating statement queued`, `COMMIT` affiche `transaction committed` et `ROLLBACK` affiche `Rollback OK`.
- Seules les créations peuvent être validées : un `INSERT` via une méthode de provider dont la déclaration `inverse` nomme la méthode de suppression et le champ de réponse qui identifie la ressource créée.  `UPDATE`, `DELETE`, `REPLACE` et les autres mutations, ainsi qu'un `INSERT` via une méthode sans opération inverse déclarée, échouent avant tout envoi au provider, au `COMMIT` en mode `lazy` ou à leur exécution en mode `eager`.  Les déclarations d'opérations inverses sont nouvelles, et la plupart des méthodes de providers publiées n'en ont pas encore ; vérifiez donc un provider avant de compter sur une transaction pour lui.  Les auteurs de providers les déclarent comme décrit dans [Développer des providers StackQL](/developers/developing-stackql-providers#transaction-inverses).
- En mode `lazy`, les mutations en file d'attente sont envoyées au `COMMIT`.  Une lecture, ou une instruction avec `RETURNING`, envoie d'abord les mutations en file d'attente afin de voir leur effet.  En mode `eager`, chaque mutation est envoyée lors de son exécution, et `ROLLBACK` supprime les ressources déjà créées.  Le mode est défini par [`$.transaction`](#transaction-configuration), ou par `rollback_type` dans l'option [`--session`](/command-line-usage/global-flags) (`nop`, la valeur par défaut, sélectionne `lazy` ; `eager` sélectionne `eager`).
- Dans une transaction, la première instruction en échec met fin au lot.  Une erreur de syntaxe ou une instruction DDL locale (`CREATE TABLE`, `CREATE VIEW`, `CREATE MATERIALIZED VIEW`) est rejetée et abandonne la transaction ; `COMMIT` est alors refusé jusqu'au `ROLLBACK`.  En dehors d'une transaction, le DDL local se comporte comme auparavant.
- `SET`, `UNSET` et les autres instructions qui ne sont ni des lectures ni des créations de provider sont refusées dans une transaction avec `statement cannot execute inside a provider transaction`.  Configurez la session avant `BEGIN`.
- Les transactions imbriquées sont rejetées, et `COMMIT` ou `ROLLBACK` sans transaction ouverte échoue avec `no active provider transaction`.
- `stackql exec` se termine avec le code `1` lorsqu'une instruction d'une transaction échoue.
- Les curseurs de lecture doivent être consommés avant `COMMIT` ou `ROLLBACK`.  Les clients PostgreSQL qui ouvrent des transactions implicitement (SQLAlchemy, psycopg) nécessitent une connexion `AUTOCOMMIT` pour exécuter du DDL local.

Le journal et les enregistrements de transaction sont conservés avec l'état de l'[IaC native](/getting-started/native-iac#ledger-and-state-location) sous `<approot>/iac` : les enregistrements de transaction dans `ledger/<collection>/.transactions/` et les journaux dans `journal/txn-<id>.jsonl`.

## Statut de la transaction {#transaction-status}

`stackql_preview.txn.status` renvoie l'`id`, le `status`, la `version` et les mutations `pending` (un tableau JSON) de la transaction ouverte, et n'accepte aucun prédicat :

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

## Configuration des transactions {#transaction-configuration}

Par défaut, une transaction utilise la collection `sql` dans la racine d'état IaC.  `SET "$.transaction"` remplace la configuration de la prochaine transaction de la session ; la valeur doit être un objet JSON complet, nécessite une `collection` et ne peut pas changer tant qu'une transaction est ouverte :

```sql
SET "$.transaction" = '{"collection": "demo", "mode": "lazy"}';
BEGIN;
SELECT * FROM stackql_preview.txn.status;
COMMIT;
```

| Clé | Description |
|--|--|
| `collection` | Obligatoire.  Collection du grand livre dans laquelle la transaction enregistre ses ressources. |
| `state` | Répertoire facultatif sous la racine d'état IaC, comme pour l'IaC native. |
| `mode` | `lazy` ou `eager`, qui remplace `rollback_type`. |
| `keys`, `targets` | Adressage explicite des ressources.  `targets` associe une relation à sa clé de ressource, à son champ d'identité et à son paramètre d'adressage, par exemple `{"aws.ec2.vpcs": {"key": "vpc", "identity": "VpcId", "addressed_by": "VpcId"}}`.  Nécessaire uniquement lorsque l'identité d'une création ne peut pas être déduite de l'opération inverse déclarée par le provider. |
| `lease_seconds` | Bail détenu sur la collection.  Valeur par défaut : `300`. |
| `timeout_seconds` | Durée de vie maximale de l'exécution.  Valeur par défaut : `900`. |
| `resume_id` | ID d'une transaction antérieure à reprendre ; consultez [Récupération](#recovery). |

<br/>

`UNSET "$.transaction"` rétablit les valeurs par défaut.  Les alias de provider (`$.providers`) ne peuvent pas être utilisés dans une transaction.

## Récupération {#recovery}

Un processus qui se termine avec une transaction ouverte la laisse dans le journal, et son bail expire après `lease_seconds`.  Pour la terminer, reconnectez-vous, définissez la même collection et le même état avec `resume_id`, puis exécutez `BEGIN` ; lisez le statut avant toute autre chose, puis exécutez `COMMIT` ou `ROLLBACK` :

```sql
SET "$.transaction" = '{"collection": "demo", "resume_id": "SHFQN2KCDNFPWNN6XXWPC22KX4"}';
BEGIN;
SELECT * FROM stackql_preview.txn.status;
ROLLBACK;
```

Arrêtez ou isolez d'abord le processus précédent : un bail ne peut pas faire barrière aux requêtes de provider déjà en cours.  Un ID de transaction fermée ne peut pas être repris.

Lorsque le résultat d'une mutation est incertain, vérifiez l'état du provider, puis enregistrez-le avec `stackql_preview.txn.recover`, en passant la `version` de la transaction lue dans le statut, un tableau JSON `resources` composé de `key`, `outcome` (`applied` ou `absent`), la `version` observée de la ressource et, pour une création appliquée, l'`identity` vérifiée, ainsi que `continue` : `'true'` atteste que l'instruction s'est achevée, `'false'` l'abandonne en vue d'une annulation ultérieure.  La récupération n'envoie aucune requête au provider :

```sql
SELECT * FROM stackql_preview.txn.recover
WHERE version = '7'
  AND resources = '[{"key": "item", "outcome": "applied", "version": "2", "identity": "id-0123"}]'
  AND continue = 'false';
ROLLBACK;
```

## Permissions {#permissions}

Lorsque la [gestion des accès](/command-line-usage/access-management) est activée, `BEGIN`, `COMMIT` et `ROLLBACK` exigent `execute` sur `host/sql/begin`, `host/sql/commit` et `host/sql/rollback`, et les vérifications de propriété et de permission s'appliquent à chaque opération de la transaction.  Sans elle, une transaction ouverte est liée à sa session, mais un ID de transaction durable n'établit pas la propriété par un utilisateur.
