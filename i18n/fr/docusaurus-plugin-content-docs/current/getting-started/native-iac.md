---
title: "IaC native (préversion)"
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure as code
  - iac
  - état souhaité
  - convergence
  - préversion
description: "Faire converger, prévisualiser, appliquer, détruire et récupérer des déploiements cloud depuis une spécification d'état souhaité, en SQL sur les relations stackql_preview.iac (fonctionnalité en préversion)."
image: "/img/stackql-featured-image.png"
---

Voir aussi :  
[[ Transactions ]](/language-spec/transactions) [[ Sessions de provider et secrets ]](/getting-started/provider-sessions) [[` mcp `]](/command-line-usage/mcp) [[ Options globales ]](/command-line-usage/global-flags)

StackQL expose un moteur d'état souhaité sous forme de relations SQL sous `stackql_preview.iac`.  `INSERT` fait converger une collection nommée de ressources, déclarée dans une spécification de ressources JSON ou générée à partir d'un blueprint intégré ; `SELECT` la prévisualise, `DELETE` la détruit et `UPDATE` la récupère.  StackQL enregistre dans un grand livre local les ressources qu'il gère, avec leurs identités et leurs dépendances, et les exécutions ultérieures sur la même collection utilisent ce grand livre pour mettre à jour ou supprimer les mêmes ressources.  Le grand livre contient la propriété et l'avancement, pas une copie des attributs des ressources : l'état souhaité est comparé à l'état réel du provider à chaque exécution.

:::caution[Préversion]

L'IaC native est une fonctionnalité en préversion : le comportement, la syntaxe et la sortie peuvent changer d'une version à l'autre sans préavis, ne vous y fiez donc pas en production.  Les verbes SQL décrits ici sont disponibles à partir de StackQL `v1.1.975`.  Les versions `v1.0` à `v1.1.959` utilisaient à la place `SELECT` sur `stackql_preview.iac.run` et `stackql_preview.iac.destroy` ; aucune de ces deux formes n'est plus acceptée.

:::

L'IaC native est distincte de [stackql-deploy](https://stackql-deploy.io/), le framework de déploiement de StackQL, qui exécute des requêtes StackQL ordinaires à partir d'un manifeste et ne conserve aucun état propre.

## Activer l'IaC native {#enabling-native-iac}

Les relations n'existent que lorsque StackQL est démarré avec l'activation explicite de la préversion.  Sans elle, une instruction échoue avec `could not locate table` :

```bash
stackql shell --preview '{"unstable":true}'
```

La même option fonctionne avec `exec`, `srv` et `mcp`.  La clé `iacStateRoot` de `--preview` déplace le grand livre de son emplacement par défaut sous la racine de l'application (consultez [Grand livre et emplacement de l'état](#ledger-and-state-location)) :

```bash
stackql shell --preview '{"unstable":true,"iacStateRoot":"/srv/stackql/iac"}'
```

La convergence, la prévisualisation et la destruction nécessitent aussi des identifiants pour les providers de la spécification, résolus comme pour toute autre requête.

## Relations et verbes {#relations-and-verbs}

<div className="table-stack-mobile">

| Instruction | Effet |
|--|--|
| `INSERT INTO stackql_preview.iac.run` | Fait converger une collection vers l'état souhaité : crée, met à jour ou laisse inchangée chaque ressource. |
| `DELETE FROM stackql_preview.iac.run` | Détruit les ressources de la collection à l'aide des identités et des dépendances du grand livre.  Les ressources dépendantes sont supprimées en premier. |
| `SELECT ... FROM stackql_preview.iac.plan` | Prévisualise une convergence : une ligne par ressource avec son action planifiée et un jeu de modifications.  Lit le grand livre et l'état du provider ; n'envoie aucune mutation et n'écrit rien. |
| `INSERT INTO stackql_preview.iac.plan` | Applique un jeu de modifications renvoyé par une prévisualisation. |
| `UPDATE stackql_preview.iac.recover` | Enregistre un résultat vérifié par l'exploitant pour une entrée du grand livre en attente.  Grand livre local uniquement ; aucun appel au provider. |
| `SELECT ... FROM stackql_preview.iac.ledger` | Lit les identités et les phases des ressources.  Aucun verrou, aucun journal, aucun appel au provider. |
| `INSERT INTO stackql_preview.iac.run (blueprint, ...)` | Fait converger un blueprint intégré tel que `aws_vpc_subnet`. |

</div>

<br/>

Tout autre verbe est refusé avec un message qui nomme l'instruction à utiliser, par exemple `SELECT` sur `run` :

```sql
/*
SELECT * FROM stackql_preview.iac.run WHERE collection = 'demo';
-- FAILS with use INSERT INTO stackql_preview.iac.run to converge or DELETE FROM stackql_preview.iac.run to destroy
*/
```

### Découverte {#discovery}

`SHOW` et `DESCRIBE` listent les relations et ce qu'elles acceptent, ne nécessitent aucune collection et n'effectuent aucun appel au provider :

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

`SHOW METHODS` donne les verbes et les entrées obligatoires d'une relation :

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

`SHOW METHODS IN stackql_preview.iac.plan` liste `preview` (`SELECT`, qui exige `collection` et `resources`) et `apply` (`INSERT`, qui exige `collection` et `change_set`).  `DESCRIBE stackql_preview.iac.plan` liste les cinq colonnes de prévisualisation, et `DESCRIBE EXTENDED stackql_preview.iac.aws_vpc_subnet` liste les entrées d'un blueprint.  `DESCRIBE` sur `run`, `ledger` ou `recover` répond que la relation prend une spécification plutôt que des colonnes.

## Règles des instructions {#statement-rules}

- Utilisez toujours le nom pleinement qualifié `stackql_preview.iac.<relation>`.
- Un `INSERT` nécessite une liste de colonnes et exactement une ligne `VALUES`.
- Chaque valeur est un littéral de chaîne de caractères ou un littéral numérique ; les expressions telles que `concat(...)` sont refusées.  Le JSON se place dans un littéral de chaîne SQL.  Les [variables de session](/getting-started/session-variables) (`$name`) sont d'abord résolues en littéraux et sont acceptées.
- `WHERE` n'accepte que des prédicats `column = literal` reliés par `AND` ; `LIKE`, `>`, `OR` et `ORDER BY` sont refusés.
- Avec `RETURNING *`, une instruction renvoie ses lignes de résultat.  Sans cette clause, une convergence ou une destruction s'exécute tout de même jusqu'au bout, ne renvoie aucune ligne et échoue si une ressource a échoué ou reste en suspens.
- Une ressource en échec, en erreur ou en suspens fait échouer l'instruction, et `stackql exec` se termine avec le code `1` ; les lignes de diagnostic sont tout de même renvoyées avec `RETURNING *`.

## Paramètres {#parameters}

| Paramètre | Utilisé par | Règle |
|--|--|--|
| `collection` | toutes les instructions | Obligatoire.  Le préfixe des clés du grand livre, la portée du bail et le moyen par lequel les exécutions ultérieures désignent les mêmes ressources. |
| `resources` | `run` `INSERT`, `plan` `SELECT` | Une [spécification des ressources](#resource-specification) JSON en ligne.  La seule source qu'accepte une prévisualisation. |
| `resources_file` | `run` `INSERT` | Chemin d'un fichier de spécification JSON, lu par le processus StackQL. |
| `blueprint` | `run` `INSERT` | Un identifiant de [blueprint](#blueprints), par exemple `aws_vpc_subnet` ; ses entrées sont des colonnes supplémentaires. |
| `inputs` | `run` `INSERT`, `plan` | Un objet JSON d'entrées de liaison.  Les nombres JSON conservent leur précision ; les chaînes sont des valeurs littérales, pas du SQL ni des modèles. |
| `inputs_file` | `run` `INSERT`, `plan` | Chemin d'un fichier contenant le même objet.  Fournissez `inputs` ou `inputs_file`, pas les deux. |
| `state` | toutes les instructions | Nom de répertoire facultatif, relatif à la racine d'état IaC et situé à l'intérieur de celle-ci.  Valeur par défaut : la racine elle-même. |
| `region` et toute autre colonne | `run`, `plan` | Non consommées par StackQL : transmises telles quelles comme portée de l'exécution (paramètres du provider).  Rejetées par `ledger` et `recover`. |
| `run_id` | `run` | Facultatif.  StackQL attribue à chaque exécution un ID unique `<UTC timestamp>-<random>` lorsqu'il est omis ; un ID explicite doit être unique dans le répertoire d'état. |
| `prune` | `run` `INSERT`, `plan` `SELECT` | Facultatif, `0` (valeur par défaut) ou `1`.  Avec `1`, les ressources enregistrées dans le grand livre de la collection mais absentes de la spécification sont supprimées.  Consultez [Élaguer les ressources omises](#pruning-omitted-resources).  À partir de `v1.2.1025`. |
| `change_set` | `plan` `INSERT` | Obligatoire.  La chaîne `change_set` d'une ligne de prévisualisation. |
| `keys` | `run` `DELETE` | Facultatif.  Un tableau JSON non vide de clés de ressources pour une destruction partielle, par exemple `'["aws/ec2/subnet"]'`. |
| `resource_key` | `ledger`, `recover` | Filtre facultatif sur `ledger` ; obligatoire sur `recover`. |
| `version`, `outcome`, `identity` | `recover` | Consultez [Récupération](#recovery). |

<br/>

`INSERT INTO stackql_preview.iac.run` nécessite exactement l'un de `blueprint`, `resources` ou `resources_file`.  `SELECT FROM stackql_preview.iac.plan` exige `collection` et `resources`.  `ledger` n'accepte que `collection`, `state` et `resource_key`.  `recover` accepte `collection`, `state`, `resource_key` et `version` dans `WHERE`, et uniquement `outcome` et `identity` dans `SET`.

## Spécification des ressources {#resource-specification}

Une spécification est une liste JSON de ressources, ou un objet dont le membre `resources` est cette liste.  Les clés de ressources doivent être uniques.  Chaque ressource nomme son provider, l'adresse `service.resource` par laquelle elle est créée, le champ de réponse qui contient son identité et le paramètre de requête qui la désigne par cette identité, ainsi que ses propriétés souhaitées et ses dépendances envers d'autres ressources.  La spécification suivante, tirée des [exemples omnisdk](https://github.com/stackql-labs/omnisdk/tree/main/cicd/examples/aws-vpc-subnet), déclare un VPC AWS et un sous-réseau qui en dépend :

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

| Champ | Signification |
|--|--|
| `key` | Clé de ressource unique dans la collection. |
| `provider`, `address` | Le provider et l'adresse `service.resource` par lesquels la ressource est créée. |
| `identity` | Le champ de réponse qui contient l'ID de la ressource. |
| `addressed_by` | Le paramètre de requête qui reçoit cet ID pour les lectures, les mises à jour et les suppressions. |
| `write_once` | Entrées de requête envoyées uniquement à la création de la ressource. |
| `desired` | Propriétés maintenues à chaque convergence.  Une valeur peut être une liaison typée telle que `{"from": "self", "attribute": "key"}`, une entrée, une valeur d'environnement ou un attribut d'une autre ressource. |
| `inbound` | Dépendances : `[{"from": "<key>", "as": "<parameter>"}]` transmet l'identité de la ressource `<key>` comme `<parameter>` et ordonne les ressources pour la création et la destruction. |

<br/>

Les champs retirés `params` et `correlationParam` sont rejetés.  Le format complet est défini par [omnisdk](https://github.com/stackql-labs/omnisdk).

## Convergence {#converge}

Un `INSERT` dans `stackql_preview.iac.run` avec un fichier de spécification, le nom de la collection et la portée d'exécution fait converger la collection :

```sql
INSERT INTO stackql_preview.iac.run (resources_file, collection, state, region)
VALUES ('/path/to/resources.json', 'my-collection', 'demo', 'ap-southeast-2')
RETURNING *;
```

Les lignes de résultat comportent `key` (`<collection>/<resource_key>`), `status` et `identity`.  Exécuter de nouveau la même instruction vérifie l'idempotence : les identités ne doivent pas changer et rien n'est dupliqué.  `status = 'applied'` est aussi signalé pour une ressource qui ne nécessitait aucune modification.  Continuez à faire converger avec le document d'état souhaité le plus récent : réappliquer un document plus ancien constitue une modification, et peut demander la suppression de champs que l'ancien document ne déclare pas.

### Blueprints {#blueprints}

Un blueprint génère une spécification à partir de quelques entrées.  `aws_vpc_subnet` est un VPC et un sous-réseau qu'il contient ; `region`, `vpc_cidr` et `subnet_cidr` sont obligatoires, et `vpc_tags` et `subnet_tags` sont des objets JSON.  Ses blocs CIDR sont immuables : une modification de ceux-ci est donc refusée plutôt que de remplacer les ressources, et les tags sont appliqués à la création sans faire l'objet d'une convergence :

```sql
INSERT INTO stackql_preview.iac.run (blueprint, collection, region, vpc_cidr, subnet_cidr)
VALUES ('aws_vpc_subnet', 'my-vpc', 'ap-southeast-2', '10.42.0.0/16', '10.42.1.0/24')
RETURNING *;
```

Une entrée manquante provoque un échec avant tout envoi, par exemple `omnisdk: vpc_cidr is required`.

## Prévisualisation et application {#preview-and-apply}

Un `SELECT` sur `stackql_preview.iac.plan` avec une spécification en ligne prévisualise la convergence sans rien modifier :

```sql
SELECT resource_key, action, reason, depends_on, change_set
FROM stackql_preview.iac.plan
WHERE collection = 'my-collection' AND resources = '<inline JSON specification>';
```

`action` vaut `create`, `update`, `replace`, `no-op` ou `unknown` (signalé, par exemple, pour une ressource qui dépend d'une ressource pas encore créée).  `depends_on` est un tableau JSON.  Chaque ligne porte le même `change_set`, qu'un `INSERT` dans la même relation applique :

```sql
INSERT INTO stackql_preview.iac.plan (collection, change_set)
VALUES ('my-collection', '<change_set>')
RETURNING status;
```

- Utilisez les mêmes `collection`, `state`, colonnes de portée et entrées que pour la prévisualisation.
- L'application revérifie le plan sous le bail de la collection et est refusée comme obsolète si l'état a changé depuis la prévisualisation ; prévisualisez de nouveau.
- Le jeu de modifications est du JSON à l'intérieur d'un littéral de chaîne SQL : chaque `'` et chaque `\` qu'il contient doit donc être doublé.

## Destruction {#destroy}

Un `DELETE` sur `stackql_preview.iac.run` avec la même collection, le même état et la même portée que la convergence détruit la collection, en commençant par les ressources dépendantes :

```sql
DELETE FROM stackql_preview.iac.run
WHERE collection = 'my-collection' AND state = 'demo' AND region = 'ap-southeast-2'
RETURNING *;
```

Les lignes de résultat comportent `key`, `status` et, lorsqu'une ressource n'a pas été détruite, `reason`.  Une ligne avec `status = 'outstanding'` signifie que la ressource subsiste, et l'instruction échoue avec `IaC operation did not complete successfully for key <key> (status outstanding); inspect the journal`.

L'ajout de `keys` ne détruit que les ressources nommées.  Une sélection vide est une erreur, et une ressource dont dépendent des ressources conservées n'est pas supprimée :

```sql
DELETE FROM stackql_preview.iac.run
WHERE collection = 'my-collection' AND state = 'demo' AND region = 'ap-southeast-2'
  AND keys = '["aws/ec2/subnet"]'
RETURNING *;
```

Après une destruction partielle, retirez les déclarations supprimées de la spécification avant de faire converger de nouveau : sans [élagage](#pruning-omitted-resources), omettre une ressource ne la supprime pas, et réappliquer sa déclaration la recrée.

## Élaguer les ressources omises {#pruning-omitted-resources}

À partir de `v1.2.1025`, une convergence peut aussi supprimer ce que la spécification ne déclare plus.  Transmettez l'état souhaité complet avec `prune = 1`.  Le grand livre fournit l'identité de chaque ressource omise ; StackQL fait d'abord converger les ressources conservées, puis supprime les ressources omises, en commençant par les ressources dépendantes :

```sql
INSERT INTO stackql_preview.iac.run (resources_file, collection, state, region, prune)
VALUES ('/path/to/smaller-collection.json', 'my-collection', 'demo', 'ap-southeast-2', 1)
RETURNING *;
```

Pour examiner d'abord les suppressions, ajoutez `prune = 1` à la prévisualisation.  Chaque ressource omise est renvoyée avec `action = 'delete'` et `reason = 'Omitted from desired state'`, et le jeu de modifications renvoyé inclut l'élagage : l'appliquer avec `INSERT INTO stackql_preview.iac.plan` supprime donc exactement ce qui a été prévisualisé :

```sql
SELECT resource_key, action, reason, change_set
FROM stackql_preview.iac.plan
WHERE collection = 'my-collection' AND resources = '<inline JSON specification>' AND prune = 1;
```

L'élagage est refusé, avant toute modification, dans les cas suivants :

- La spécification est vide : `omnisdk: pruning requires a nonempty desired state; use Destroy to remove the whole collection`.  Utilisez [`DELETE FROM stackql_preview.iac.run`](#destroy) pour supprimer une collection entière.
- Une ressource omise n'a pas d'identité confirmée dans le grand livre, par exemple après une exécution interrompue : `omnisdk: cannot prune <key> without a confirmed identity`.  Résolvez-la d'abord par une [récupération](#recovery).
- Une ressource conservée dépend d'une ressource omise : `omnisdk: cannot prune <key>: retained resource <key> depends on it`.

`prune` n'accepte que `0` ou `1` ; toute autre valeur échoue avec `IaC prune must be 0 or 1`.  Omettez `prune` pour conserver les ressources absentes de la spécification.

## Grand livre et emplacement de l'état {#ledger-and-state-location}

La racine d'état est `<approot>/iac`, où la racine de l'application vaut par défaut `.stackql` sous le répertoire de travail du processus StackQL (ou la valeur de [`--approot`](/command-line-usage/global-flags)) ; `iacStateRoot` dans `--preview` la remplace.  Le grand livre est conservé dans `<root>/ledger/<collection>/` et les journaux d'exécution dans `<root>/journal/` ; avec `state = 'demo'`, ils sont déplacés vers `<root>/demo/ledger/<collection>/` et `<root>/demo/journal/`.  Une valeur de `state` doit être un nom relatif à l'intérieur de la racine.  Lorsque la [gestion des accès](/command-line-usage/access-management) est activée, la racine est en outre partitionnée selon l'attribut `tenant` ou l'ID de principal de l'appelant.  Les chemins de fichiers (`resources_file`, `inputs_file`, surcouches `@file`) désignent le système de fichiers du processus StackQL, qui, pour un serveur MCP ou un serveur de protocole filaire PostgreSQL, est l'hôte du serveur.

La requête suivante lit l'identité et la phase de chaque ressource d'une collection :

```sql
SELECT resource_key, identity, phase, version
FROM stackql_preview.iac.ledger
WHERE collection = 'my-collection' AND state = 'demo';
```

Les colonnes du grand livre sont `address`, `addressed_by`, `collection`, `depends_on`, `identity`, `key`, `phase` (`live` ou `pending`), `provider`, `resource_key` et `version`.  L'`identity` d'une ligne `pending` est l'identité validée précédente, et non la preuve que l'opération en attente a eu lieu.

Conservez les mêmes `collection`, `state`, colonnes de portée, racine d'état et éventuelle [surcouche de document](#provider-overlays) pour chaque exécution d'un déploiement : un emplacement de grand livre différent peut créer des ressources en double.  Ne supprimez, ne déplacez ni ne modifiez jamais le grand livre ou les journaux pour contourner une erreur, et ne passez jamais à un nouveau nom de collection pour en contourner une ; examinez d'abord les lignes renvoyées et le journal.

## Récupération {#recovery}

Une opération interrompue ou en échec peut laisser une entrée du grand livre à l'état `pending`, par exemple une création dont le résultat est inconnu ou une suppression que le provider n'a pas menée à terme.  Tant qu'une entrée est en attente, une destruction échoue avec `<key> has unresolved intent; recover its outcome before destroying this collection`, et une prévisualisation qui inclut la clé échoue avec `<key> has unresolved intent; recover it before planning`.  Rien n'est rejoué automatiquement.

1. Lisez l'entrée et notez sa `version` :

   ```sql
   SELECT resource_key, identity, phase, version
   FROM stackql_preview.iac.ledger
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet';
   ```

2. Établissez le résultat réel auprès du provider et confirmez que l'opération n'est plus en cours.  Vérifiez l'achèvement et la disponibilité, pas seulement l'existence ; les tags ne constituent pas une preuve.

3. Enregistrez le résultat avec la version de l'étape 1 (et `state` si le déploiement en utilise un).  `absent` efface une première création non résolue :

   ```sql
   UPDATE stackql_preview.iac.recover SET outcome = 'absent'
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet' AND version = '1'
   RETURNING *;
   ```

   `applied` enregistre une opération achevée avec son identité vérifiée :

   ```sql
   UPDATE stackql_preview.iac.recover SET outcome = 'applied', identity = 'subnet-0123456789abcdef0'
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet' AND version = '3'
   RETURNING *;
   ```

4. Exécutez de nouveau la convergence d'origine avec la même collection, le même état, les mêmes entrées et la même spécification.

`absent` est refusé sauf si l'entrée est une première création sans identité antérieure ni ressources dépendantes.  `applied` nécessite `identity` et ne peut pas remplacer une identité antérieure.  Les lignes de résultat comportent `key`, `identity` et `status` (`recovered_absent` ou `recovered_applied`).  Une version obsolète est refusée (`ledger: version conflict: recovery observed 2, current 1`), de même qu'une entrée qui n'est pas en attente (`<collection>/<key> is not pending`).  Chaque récupération écrit une assertion durable dans le journal.

## Surcouches de provider {#provider-overlays}

Un déploiement qui nécessite des modifications des documents de provider, comme une route de mise à jour absente du provider publié, peut appliquer une surcouche à la vue que la session a des documents de provider avec [`SET "$.document_merge"`](/getting-started/provider-sessions#document-merge) avant de faire converger :

```sql
SET "$.document_merge" = '@/absolute/path/merge.json';

INSERT INTO stackql_preview.iac.run (collection, region, resources_file, inputs_file)
VALUES ('my-collection', 'ap-southeast-2', '/path/to/resources.json', '/path/to/inputs.json')
RETURNING *;

UNSET "$.document_merge";
```

La surcouche est limitée à la session : un shell rouvert nécessite donc de nouveau le `SET` avant de poursuivre le déploiement.

## Via le serveur MCP {#through-the-mcp-server}

Démarrez le [serveur MCP](/command-line-usage/mcp) avec l'activation explicite de la préversion, par exemple `stackql mcp --mcp.server.type=stdio --preview '{"unstable":true}'`.  [`run_select_query`](/mcp/run_select_query) exécute `SELECT` sur `plan` et `ledger`, `SHOW` et `DESCRIBE` ; [`run_mutation_query`](/mcp/run_mutation_query) exécute les instructions `INSERT`, `DELETE` et `UPDATE`.  Chaque appel d'outil est une nouvelle session : placez donc un `SET "$.document_merge" = ...;` et l'instruction qui en a besoin dans le même lot `sql`.  Le mode du serveur décide de chaque appel :

| Instruction | Classe | `read_only` | `safe` (valeur par défaut) | `delete_safe` | `full_access` |
|--|--|--|--|--|--|
| `SELECT` sur `plan` ou `ledger`, `SHOW`, `DESCRIBE` | `select` | autorisé | autorisé | autorisé | autorisé |
| `INSERT INTO` `run` ou `plan`, `UPDATE` `recover` | `mutation_create` | refusé | approbation | autorisé | autorisé |
| `DELETE FROM` `run` ; `INSERT INTO` `run` avec une colonne `prune` (à partir de `v1.2.1025`) | `mutation_delete` | refusé | approbation | approbation | autorisé |
| Un lot contenant `SET` ou `UNSET` | `unknown` | refusé | approbation | approbation | autorisé |

<br/>

La convergence et la destruction peuvent durer plus longtemps que le `request_timeout` du serveur.  Lorsque l'[extension des tâches](/command-line-usage/mcp#tasks) est activée sur le serveur et déclarée par le client, un seul `INSERT` ou `DELETE` sur `stackql_preview.iac.run` ou un `INSERT` sur `stackql_preview.iac.plan` s'exécute comme une tâche avec son propre délai d'expiration (30 minutes par défaut) ; un lot qui contient aussi `SET` s'exécute de manière synchrone.  Une convergence ou une destruction qui a expiré peut déjà avoir modifié des ressources : lisez donc le grand livre avant de réessayer.  Lorsque l'[extension des skills](/command-line-usage/mcp#skills) est activée, le serveur fournit aussi un skill `stackql-iac` qui décrit ces instructions à l'agent.

## Permissions {#permissions}

Lorsque la [gestion des accès](/command-line-usage/access-management) est activée, une convergence exige `execute` sur `host/sql/insert` et `host/iac/run`, une destruction `host/sql/delete` et `host/iac/destroy`, et une récupération `host/sql/update` et `host/iac/recover`, en plus des autorisations sur les opérations de provider et les identifiants dont les ressources ont besoin.  Une convergence avec `prune = 1`, ainsi qu'un `INSERT` dans `plan` qui applique un jeu de modifications avec élagage, exigent aussi `execute` sur `host/iac/destroy`.

## Dépannage {#troubleshooting}

- `'state' must name a directory inside the iac state root` : utilisez un nom relatif sans `..`.
- `ledger accepts collection, state and optional resource_key predicates` : retirez `region` et les autres colonnes de portée des lectures du grand livre.
- Erreurs d'identifiants lors d'une destruction : la configuration `--auth` n'est transmise que pour le provider de la première ressource d'une convergence ou d'une prévisualisation.  Une destruction, ainsi que les providers après le premier, résolvent les identifiants à partir des paramètres propres du document de provider et des variables d'environnement.
- Une exécution en échec qui signale ses ressources comme compensées et aucune en suspens laisse des marqueurs de suppression pour ces clés dans le grand livre.  Vérifiez que les anciennes ressources ont disparu chez le provider avant de faire converger de nouveau.
