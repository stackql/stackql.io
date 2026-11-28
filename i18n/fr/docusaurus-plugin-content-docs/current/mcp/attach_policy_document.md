---
title: attach_policy_document
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - mcp
  - attach_policy_document
  - chargement de fichiers
  - model context protocol
description: Outil MCP qui accepte un document de politique ou de conformité en ligne et l'expose comme ressource MCP en lecture seule, publié lorsque l'extension des fichiers est activée
image: "/img/stackql-featured-image.png"
---

Accepte un document de politique ou de conformité sous forme de texte, tel qu'une politique OPA/Rego, un ensemble de contrôles de conformité ou un autre document GRC, et l'expose en lecture seule comme ressource MCP `stackql://policies/<id>`, afin qu'un agent puisse le relire pendant qu'il vérifie l'infrastructure réelle au regard de ce document.  Le document est conservé uniquement dans la mémoire du serveur.  Disponible à partir de StackQL `v1.1.975`.

L'outil n'est publié que lorsque le serveur s'exécute avec l'[extension des fichiers](/command-line-usage/mcp#file-uploads) activée (`server.extensions.files.enabled: true`).

Voir aussi :
[[ Présentation de MCP ]](/command-line-usage/mcp) [[ Extensions MCP ]](/command-line-usage/mcp#mcp-extensions) [[ `run_select_query` ]](/mcp/run_select_query)

* * *

## Entrées {#inputs}

| Argument | Obligatoire | Description |
|--|--|--|
|`document`|Oui|Le fichier sous forme de `FileInput` MCP avec ses octets en ligne : `id`, `mimeType` et `size` sont obligatoires, `data` contient le contenu encodé en base64 (RFC 4648, alphabet standard, avec remplissage), et `name` et `digest` (`{"algorithm": "sha-256", "value": "<base64url, unpadded>"}`) sont facultatifs.|
|`label`|Non|Un nom pour le document.|

<br/>

Les fichiers acceptés sont `.rego`, `.yaml`, `.yml`, `.json`, `.md`, `.txt` et `.csv`, avec un type de média texte (`text/*`, `application/json`, `application/yaml` ou `application/octet-stream` évalué d'après le contenu).  Un document doit être du texte UTF-8 non vide dont la taille ne dépasse pas `server.extensions.files.max_inline_bytes` (1 MiB par défaut, 2 MiB au maximum).  Un `data` manquant, un base64 non valide, une `size` qui ne correspond pas aux octets décodés, un fichier au-delà de la limite, une empreinte incorrecte, un contenu binaire ou un fichier vide renvoie une erreur d'outil et rien n'est stocké.

* * *

## Sortie {#output}

| Rendu | Forme |
|--|--|
| Texte + lien de ressource | Un résumé d'une ligne et un `resource_link` vers `stackql://policies/<id>`, où `<id>` est généré par le serveur |

<br/>

Relisez le document avec `resources/read` sur l'URI renvoyé.  Les documents stockés ne survivent pas à un redémarrage, et au-delà de 100 documents, le plus ancien est supprimé.

* * *

## Contrôle {#gating}

Autorisé dans tous les modes du serveur.  L'outil ne touche aucune ressource cloud et n'écrit que dans la mémoire du serveur ; il est donc classé comme une lecture.  L'enregistrement d'audit conserve le nom, le type de média, la taille et l'empreinte du document, jamais son contenu.
