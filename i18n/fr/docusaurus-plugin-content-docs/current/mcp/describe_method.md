---
title: describe_method
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - mcp
  - describe_method
  - model context protocol
description: Outil MCP qui renvoie le contrat d'E/S typé d'une méthode d'accès StackQL, avec les schémas imbriqués développés selon la profondeur ou le chemin
image: "/img/stackql-featured-image.png"
---

Renvoie le contrat d'E/S typé d'une seule méthode d'accès : ses entrées, y compris les champs du corps de la requête, et les champs de réponse de chaque ligne.  C'est ici qu'un agent obtient les noms de colonnes : chaque ligne porte un `param_type` valant `input_required` (un prédicat `WHERE` obligatoire, en correspondance exacte), `input_optional` ou `output` (un champ qu'un `SELECT` ou un `RETURNING` peut référencer).  Une ressource n'a pas de liste de champs unique, car chaque méthode renvoie sa propre forme ; appelez donc cet outil pour la méthode choisie dans [`list_methods`](/mcp/list_methods) avant la première requête sur celle-ci.

À partir de `v1.1.959`, le résultat est peu profond par défaut : les objets et les tableaux imbriqués sont développés sur un niveau, avec le nombre d'enfants et des marqueurs de troncature là où le schéma se poursuit, et les descriptions sont omises.  Utilisez `depth` et `path` pour explorer un champ imbriqué, et `descriptions` pour inclure les descriptions des champs.  La découverte lit les documents de provider vérifiés et n'effectue aucun appel à l'API du provider.  Dans les versions antérieures, l'outil renvoyait toujours le contrat complet et étendu.

Voir aussi :
[[ Présentation de MCP ]](/command-line-usage/mcp) [[ `list_methods` ]](/mcp/list_methods) [[ `run_select_query` ]](/mcp/run_select_query)

* * *

## Entrées {#inputs}

| Argument | Obligatoire | Description |
|--|--|--|
|`provider`|Oui|Nom du provider.|
|`service`|Oui|Service de ce provider.|
|`resource`|Oui|Ressource de `provider.service`.|
|`method`|Oui|Nom de la méthode tel que renvoyé par [`list_methods`](/mcp/list_methods).|
|`depth`|Non|Nombre de niveaux de schéma imbriqué à développer.  Valeur par défaut : `1`, maximum `32`.|
|`path`|Non|Un chemin en notation pointée vers un champ imbriqué à développer à la place du contrat entier, par exemple `data__networkInterfaces.accessConfigs`.  Les éléments des tableaux sont parcourus implicitement.|
|`descriptions`|Non|`true` inclut les descriptions des champs.  Valeur par défaut : `false`.|
|`param_type`|Non|Ne renvoie que les champs `input`, `output`, `input_required` ou `input_optional`.|
|`include_global`|Non|`true` inclut les contrôles de requête facultatifs qu'un document de provider déclare globalement plutôt que par méthode.  Valeur par défaut : `false`.|
|`format`|Non|Rendu du texte : `markdown` ou `json`.  S'il est omis, le paramètre de rendu du serveur est utilisé.|

<br/>

Une vue est limitée à 4096 nœuds de schéma ; une vue plus grande échoue avec une erreur qui demande un `path` ou une `depth` plus restreints.  La même vue est disponible en SQL via [`DESCRIBE METHOD`](/language-spec/describe) et la relation `stackql_preview.metadata.method_fields`.

<br/>

:::info

Les identifiants ne peuvent pas contenir d'espaces blancs, de points-virgules ni de barres obliques inverses ; une telle entrée est refusée avant la construction de toute instruction. À partir de `v1.2.1028`, le nom du provider ne peut pas non plus contenir de guillemets, d'accents graves, de barres obliques ni `..`, et il est alors refusé avec `forbidden characters in provider`.

:::

* * *

## Sortie {#output}

| Rendu | Forme |
|--|--|
| KV | Une ligne par champ d'entrée et de sortie : nom, type, `param_type` (`input_required`, `input_optional` ou `output`), `shape` (un sous-ensemble de JSON Schema avec propriétés ou éléments, énumérations, formats, noms filaires, nombre d'enfants et marqueurs de troncature) et, avec `descriptions`, la description |

* * *

## Contrôle {#gating}

Autorisé dans tous les modes du serveur.  En lecture seule.

* * *

## Exemple {#example}

Essayez ce prompt avec n'importe quel client MCP dans lequel le serveur MCP StackQL est enregistré :

```
Show me everything I need to know to call the insert method  
on Google Compute networks -- required parameters,  
optional parameters, and the request body shape.
```

Voici un exemple dans Claude Desktop :

<video autoPlay loop muted playsInline style={{maxWidth: '600px', width: '100%', display: 'block', margin: '0 auto', border: 'none', outline: 'none'}}>
  <source src="/img/videos/claude_desktop_mcp_describe_method_web.webm" type="video/webm" />
  <source src="/img/videos/claude_desktop_mcp_describe_method_web.mp4" type="video/mp4" />
</video>
