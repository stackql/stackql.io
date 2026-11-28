---
title: DESCRIBE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaire cloud
description: "DESCRIBE dans StackQL : lister les champs d'une ressource, ou les paramètres et le type de retour d'une méthode donnée, avant de l'interroger ou de la modifier."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';
import Tabs from '@theme/Tabs';
import TabItem from '@theme/TabItem';

Décrit une ressource ou une méthode donnée d'une ressource.

Voir aussi :
[[ Hiérarchie des ressources StackQL ]](/getting-started/resource-hierarchy)

* * *

## Syntaxe {#syntax}

*describeStatement::=*

<RailroadDiagram
type="describe"
/>

&nbsp;
&nbsp;

```sql
DESCRIBE [ METHOD ] [ EXTENDED ] <multipartIdentifier> ;
DESC [ EXTENDED ] <multipartIdentifier> ;
```

`DESC` est accepté comme alias de `DESCRIBE` pour décrire une ressource ; `DESCRIBE METHOD` exige le mot-clé complet.

## Réponse {#response}

<Tabs
  defaultValue="describe-resource"
  values={[
    { label: 'DESCRIBE', value: 'describe-resource', },
    { label: 'DESCRIBE METHOD', value: 'describe-method', },
  ]
}>
<TabItem value="describe-resource">

| Colonne | Description |
| --- | --- |
| `name` | Nom du champ |
| `type` | Type de données (`string`, `integer`, `boolean`, `number`, `object`, `array`) |
| `description` | Description du champ (si `EXTENDED` est fourni) |

</TabItem>
<TabItem value="describe-method">

| Colonne | Description |
| --- | --- |
| `name` | Nom du champ |
| `type` | Type de données (`string`, `integer`, `boolean`, `number`, `object`, `array`) |
| `param_type` | `input_required`, `input_optional` ou `output` |
| `shape` | Un objet JSON décrivant le champ : `type` et, lorsqu'ils s'appliquent, `format`, `enum`, `wire_name` (le nom que l'API elle-même donne au champ), `child_count`, `properties`, `required` et `items`. Les objets et tableaux imbriqués sont développés sur un niveau ; un nœud dont le schéma se poursuit porte `truncated: true`. Avec `EXTENDED`, également `description` |
| `description` | Description du champ (si `EXTENDED` est fourni) |

</TabItem>
</Tabs>

* * *

## Exemples {#examples}

### Instruction `DESCRIBE` de base {#basic-describe-statement}
Depuis une session authentifiée, exécutez une instruction `DESCRIBE` de base pour lister les champs d'une ressource.

```sql
-- Show the available fields in a Compute Engine resource
DESCRIBE google.compute.instances;
```

### Instruction `DESCRIBE` étendue {#extended-describe-statement}
Depuis une session authentifiée, exécutez une instruction `DESCRIBE` étendue pour lister les champs d'une ressource et leurs descriptions.

```sql
-- Show the available fields in a Compute Engine resource
DESCRIBE EXTENDED google.compute.instances;
```

### Alias `DESC` {#desc-alias}
`DESC` est la forme abrégée de `DESCRIBE` pour une ressource, avec ou sans `EXTENDED`.  Cette forme est traitée comme une instruction en lecture seule partout où `DESCRIBE` l'est, y compris par l'outil `run_select_query` du serveur MCP dans les modes `read_only` et `safe`.

```sql
-- Same result as DESCRIBE EXTENDED google.compute.instances
DESC EXTENDED google.compute.instances;
```

### Instruction `DESCRIBE METHOD` de base {#basic-describe-method-statement}
Inspectez une seule méthode d'une ressource. Le résultat inclut les paramètres d'entrée et les champs de la réponse, le premier niveau de la structure imbriquée étant rendu dans la colonne `shape`. À partir de `v1.1.959`, `DESCRIBE METHOD` renvoie cette vue typée et peu profonde et lit uniquement les documents de provider vérifiés, sans aucun appel à l'API du provider ; `EXTENDED` ajoute les descriptions.

```sql
-- Show the inputs and outputs for the buckets.get method
DESCRIBE METHOD google.storage.buckets.get;
```

### Instruction `DESCRIBE METHOD` étendue {#extended-describe-method-statement}
Exécutez une instruction `DESCRIBE METHOD` étendue pour inclure la description de chaque champ en plus de la forme.

```sql
-- Show inputs, outputs, and descriptions for the buckets.insert method
DESCRIBE METHOD EXTENDED google.storage.buckets.insert;
```

### Découvrir la charge utile d'un `INSERT` {#discovering-an-insert-payload}
`DESCRIBE METHOD` est le moyen de référence pour découvrir les champs qu'un `INSERT` (ou toute méthode de mutation) accepte. Les champs du corps de la requête apparaissent comme des entrées `data__` avec leurs types déclarés, et la colonne `shape` montre le premier niveau de chaque champ imbriqué.

```sql
-- See what google.compute.instances.insert accepts
DESCRIBE METHOD EXTENDED google.compute.instances.insert;
```

### Explorer un champ imbriqué en profondeur {#drilling-into-a-nested-field}
La relation `stackql_preview.metadata.method_fields` renvoie la même vue avec un contrôle sur le développement, et ne nécessite pas l'option `--preview`. Elle s'interroge avec `SELECT *` et exige les prédicats `provider`, `service`, `resource` et `method`. Les prédicats facultatifs sont `path` (un chemin en notation pointée vers le champ à développer, les éléments de tableau étant parcourus implicitement), `depth` (nombre de niveaux à développer, `1` par défaut, `32` au maximum), `descriptions` (`'true'` pour inclure les descriptions), `param_type` (`input`, `output`, `input_required` ou `input_optional`) et `include_global` (`'true'` pour inclure les paramètres de requête facultatifs que le document du provider déclare globalement). Une vue est limitée à 4096 nœuds de schéma. L'outil MCP [`describe_method`](/mcp/describe_method) accepte les mêmes options.

La requête suivante développe sur deux niveaux les configurations d'accès des interfaces réseau d'une instance, avec les descriptions, en n'affichant que les entrées de la requête HTTP :

```sql
SELECT * FROM stackql_preview.metadata.method_fields
WHERE provider = 'google' AND service = 'compute'
  AND resource = 'instances' AND method = 'insert'
  AND path = 'data__networkInterfaces.accessConfigs'
  AND depth = 2 AND descriptions = 'true' AND param_type = 'input';
```
