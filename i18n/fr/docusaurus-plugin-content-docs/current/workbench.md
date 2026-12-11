---
title: StackQL Workbench
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - stackql workbench
  - application de bureau
  - éditeur de requêtes
  - ide sql
  - chat
  - agents IA
  - mcp
  - github copilot
description: "StackQL Workbench est une application de bureau pour Windows et macOS avec interface de chat, explorateur de providers, éditeur de requêtes, Query Library et journal d'activité."
image: "/img/workbench/workbench-chat-chart.png"
slug: /workbench
---

StackQL Workbench est une application de bureau pour Windows et macOS qui s'appuie sur le moteur `stackql` installé sur la même machine. Il offre deux façons de travailler avec les providers : une interface de chat, dans laquelle un modèle écrit et exécute des instructions StackQL sous les contrôles de sécurité du moteur, et un éditeur de requêtes doté d'un explorateur de providers pour les instructions que vous écrivez vous-même. Les deux affichent chaque instruction sous forme de SQL et l'enregistrent dans un journal d'activité.

Workbench est installé par les programmes d'installation MSI Windows et PKG macOS de StackQL, à côté du binaire `stackql`. Le code source se trouve dans [stackql/stackql-workbench](https://github.com/stackql/stackql-workbench) sur GitHub (licence MIT).

## Installation {#installing}

Workbench n'a pas de programme d'installation propre. Installez StackQL avec le MSI ou le PKG de la [page d'installation](/installing-stackql) et Workbench est installé avec lui.

| Plateforme | Programme d'installation | Ce dont Workbench a besoin |
|---|---|---|
| Windows x64 et arm64 | `stackql_windows_amd64.msi` ou `stackql_windows_arm64.msi`, qui installent `stackql-workbench.exe` à côté de `stackql.exe`, avec des raccourcis **StackQL Workbench** dans le menu Démarrer et sur le bureau. Le paquet Chocolatey installe le même MSI. | Le runtime Microsoft Edge WebView2, qui fait partie de Windows 11 et est présent sur la plupart des machines Windows 10. S'il est absent, Workbench le signale au démarrage, avec un lien vers les instructions d'installation de Microsoft. |
| macOS, Apple Silicon et Intel | `stackql_darwin_multiarch.pkg`, qui installe `StackQL Workbench.app` dans `/Applications` et `stackql` dans `/usr/local/bin` | macOS 13 ou version ultérieure. Sur une version plus ancienne de macOS, le PKG installe uniquement `stackql`. |

Les archives ZIP, Homebrew, le script d'installation PowerShell et les paquets Linux installent uniquement `stackql`. Les programmes d'installation incluent Workbench à partir de StackQL [v1.1.959](https://github.com/stackql/stackql/releases/tag/v1.1.959). La version [v1.2.1028](https://github.com/stackql/stackql/releases/tag/v1.2.1028) fournit Workbench 0.2.0.

Workbench utilise le moteur avec lequel il a été installé : `stackql.exe` dans le même dossier sous Windows, `/usr/local/bin/stackql` sous macOS. Un chemin défini dans **Settings** le remplace. La variable d'environnement `STACKQL_BIN` n'est pas utilisée par une application installée, et la barre d'état le signale lorsqu'elle est définie.

## La fenêtre {#the-window}

Workbench s'ouvre sur le chat. Le menu latéral bascule entre **Chat**, **Explorer**, **Library** et **Activity**, et ouvre **Settings**. La barre de menus (**File**, **Edit**, **View**, **Query**, **Providers**, **Help**) reprend ces entrées, et **View** définit le thème : clair, sombre ou le paramètre du système.

La barre d'état affiche l'état du moteur, sa version et l'adresse de son écouteur de protocole filaire Postgres sur `127.0.0.1`. Un clic sur l'adresse copie une chaîne de connexion, `postgres://stackql@127.0.0.1:<port>/stackql?sslmode=disable`, que tout client Postgres de la même machine peut utiliser tant que Workbench est en cours d'exécution. Un clic sur l'état affiche le binaire du moteur, son dossier de données et un bouton **Restart**.

Workbench communique avec le moteur par deux canaux distincts. L'explorateur et l'éditeur de requêtes envoient les instructions à [`stackql srv`](/command-line-usage/srv) via le protocole filaire Postgres sur `127.0.0.1`. Le chat passe par le [serveur MCP](/command-line-usage/mcp) du moteur, `stackql mcp`, via stdio. Workbench démarre et arrête lui-même les deux processus ; aucun ne survit à l'application.

## Chat {#chat}

Posez une question sur vos providers en langage courant. L'assistant découvre ce que les providers exposent, écrit des instructions StackQL et les exécute au moyen des [Outils MCP](/mcp) du moteur, puis répond.

![Un tour de chat dans StackQL Workbench, avec une réponse sous forme de graphique à barres](/img/workbench/workbench-chat-chart.png)

Avec sa réponse, un tour peut afficher :

- **Étapes** : ce que l'assistant a fait en chemin, chaque appel d'outil avec son SQL ou ses arguments, son nombre de lignes et sa durée. La liste est ouverte pendant le tour et se replie à la fin. La ligne qui l'introduit indique la consommation de jetons du tour telle que l'a communiquée le fournisseur du modèle : jetons en entrée, combien d'entre eux ont été lus depuis le cache de prompts, et jetons en sortie.
- **Jeu de résultats** : les lignes sur lesquelles repose la réponse, sous forme de tableau. Cliquez sur une colonne pour trier selon celle-ci. Les commandes de la carte affichent l'instruction, téléchargent les lignes au format CSV ou les ouvrent dans la grille de résultats de l'explorateur.
- **Graphiques** : demandez un graphique, un tracé ou une tendance et l'assistant en dessine un à partir du résultat : barres, courbe, aires, secteurs ou nuage de points. **Chart** et **Table** basculent entre les deux vues des mêmes lignes.

![Les étapes d'un tour de chat dépliées, avec le SQL exécuté par l'assistant et le tableau de résultats](/img/workbench/workbench-chat-steps.png)

Les étiquettes au-dessus d'un tour indiquent le backend et le modèle utilisés, le mode de sécurité et, pour un agent délégué, les outils qui lui ont été attribués. Une instruction qui échoue avant la réponse n'apparaît pas dans la conversation : l'assistant la corrige et poursuit, et l'échec est écrit dans le journal de l'application (**Help -> Show Log File**). La vue [Activité](#activity) liste chaque instruction exécutée par l'assistant, qu'elle ait échoué ou non. Sous une conversation vide, Workbench propose des questions tirées des entrées de la [Query Library](#query-library) pour les providers que vous avez installés.

### Backends de modèle {#model-backends}

Le chat nécessite un backend de modèle. L'explorateur, l'éditeur de requêtes, la bibliothèque et le journal d'activité fonctionnent sans. La première fois que vous envoyez un message sans backend défini, les paramètres du backend de modèle s'ouvrent (**File -> Model Backend...**).

| Backend | Connexion | Remarques |
|---|---|---|
| GitHub Copilot | La connexion dont dispose déjà la GitHub Copilot CLI sur cette machine. Installez la CLI et exécutez `copilot login` une fois. Workbench ne voit jamais la connexion. | Les requêtes au modèle sont décomptées de votre forfait Copilot. **List models** affiche chaque modèle avec le coût d'une requête. La CLI reçoit les outils du moteur et rien d'autre : pas de shell ni d'accès aux fichiers. |
| Gemini | Clé d'API | **List models** lit les modèles que la clé peut utiliser. |
| Anthropic | Clé d'API | Comme ci-dessus. |
| OpenAI-compatible | Clé d'API, ou aucune pour un serveur local | Couvre OpenAI et les serveurs d'inférence locaux qui implémentent la Chat Completions API. Définissez l'URL de base du serveur. |

Les clés d'API sont stockées dans le magasin d'identifiants du système d'exploitation (le Gestionnaire d'identification de Windows, le trousseau de macOS), une par backend, et ne sont jamais écrites dans le fichier de paramètres ni affichées dans l'application. Avec un backend à clé d'API, les requêtes indépendantes que le modèle demande en une seule étape s'exécutent en même temps.

Le backend GitHub Copilot dispose d'un paramètre expérimental, désactivé par défaut, qui permet à l'agent de confier à des sous-agents les parties d'une demande portant sur plusieurs providers, services ou ressources. Un sous-agent reçoit les mêmes outils du moteur et le même mode de sécurité, et rien d'autre.

![La section du backend de modèle dans les paramètres de StackQL Workbench](/img/workbench/workbench-settings-model-backend.png)

### Modes de sécurité et approbations {#safety-modes-and-approvals}

Le mode de sécurité se choisit à côté de la zone de message et est transmis au serveur MCP du moteur comme [mode du serveur](/command-line-usage/mcp#server-modes). Le moteur classe chaque instruction et applique le mode ; Workbench n'exécute aucun classificateur propre.

| Mode | `SELECT` et métadonnées | `INSERT`, `UPDATE`, `REPLACE` | `DELETE` | `EXEC` |
|---|---|---|---|---|
| Read only | exécuté | refusé | refusé | refusé |
| Safe (par défaut) | exécuté | approbation requise | approbation requise | approbation requise |
| Delete safe | exécuté | exécuté | approbation requise | approbation requise |
| Full access | exécuté | exécuté | exécuté | exécuté |

Avec un backend à clé d'API, une instruction qui nécessite une approbation apparaît sous forme de carte d'approbation sur l'étape qui l'a proposée, avec le SQL exact, et ne s'exécute que si vous l'approuvez. La GitHub Copilot CLI ne relaie pas la demande d'approbation du moteur ; avec ce backend, une instruction qui nécessite une approbation est donc refusée par le moteur au lieu de faire l'objet d'une demande. Les instructions qui ne nécessitent pas d'approbation s'exécutent quand même.

## Explorateur et éditeur de requêtes {#explorer-and-query-editor}

La vue **Explorer** contient l'arborescence des providers, l'éditeur de requêtes et la grille de résultats.

![L'explorateur de StackQL Workbench avec le provider github déplié, une requête dans l'éditeur et ses résultats](/img/workbench/workbench-explorer.png)

L'arborescence liste les providers installés et, sous chacun, ses services, ressources, champs et méthodes. Une méthode affiche son verbe SQL (`SELECT`, `INSERT`, `UPDATE`, `DELETE`, `EXEC`) et ses **Inputs**, les obligatoires étant signalées, ainsi que ses **Outputs**. L'arborescence est lue depuis le moteur avec des instructions `SHOW` et `DESCRIBE` au fur et à mesure que vous la dépliez. Un provider dont une version plus récente existe dans le registre porte un marqueur **UPDATE**. Depuis l'explorateur, vous pouvez aussi :

- ajouter un provider depuis le registre (**Providers -> Add from Registry...**), ou en mettre un à jour depuis son menu contextuel
- accéder à une ressource par son nom avec **Go to Resource** (Ctrl+P), ou filtrer l'arborescence
- générer une instruction depuis le menu contextuel d'une ressource (**Generate SELECT**) ou d'une méthode (**Generate SELECT statement**, **Generate INSERT statement** et ainsi de suite). Elle s'ouvre dans un nouvel onglet d'éditeur sous forme de modèle, avec `<name>` là où une valeur est nécessaire, et ne s'exécute pas
- exécuter `DESCRIBE EXTENDED` sur une ressource, insérer un nom de champ dans l'éditeur, ou copier un nom qualifié

L'éditeur offre des onglets, la coloration syntaxique SQL et la complétion des noms de providers, de services, de ressources et de champs à partir de ce que l'explorateur a chargé. **Run** (Ctrl+Enter) exécute les instructions de l'éditeur une par une ; Ctrl+Shift+Enter exécute la sélection ou l'instruction sous le curseur. L'historique des instructions liste ce que vous avez exécuté, de la plus récente à la plus ancienne, et ouvre une instruction dans un nouvel onglet. **Copy as CLI** copie une commande `stackql exec` pour l'instruction, pour PowerShell sous Windows et pour un shell POSIX sous macOS.

Dans la grille de résultats, cliquez sur une colonne pour trier selon celle-ci. Les valeurs JSON imbriquées s'ouvrent dans une visionneuse de cellule avec affichage formaté et copie. Un résultat peut être exporté au format CSV ou JSON, ou copié sous forme de tableau Markdown. **Messages** affiche les avis du moteur pour l'instruction ; c'est là qu'apparaît la raison donnée par un provider pour un résultat vide. Le moteur ne peut pas annuler une instruction en cours d'exécution ; une requête longue propose donc **Stop waiting**, et l'instruction peut tout de même se terminer dans le moteur.

## Query Library {#query-library}

La vue **Library** liste les entrées de la [Query Library de StackQL](pathname:///docs/query-library/), regroupées par cas d'utilisation, avec une recherche et une option pour n'afficher que les entrées dont les providers sont installés. Une entrée affiche sa description, ses providers, les valeurs à renseigner ainsi que sa requête et ses variantes. **Open in editor** ouvre l'instruction dans un nouvel onglet d'éditeur, avec `{{name}}` là où une valeur doit figurer. Rien n'est renseigné ni exécuté.

![La Query Library dans StackQL Workbench, avec une entrée ouverte](/img/workbench/workbench-library.png)

La bibliothèque est récupérée depuis le dépôt de la Query Library et mise en cache ; lorsque celui-ci est inaccessible, la copie en cache est affichée et signalée comme telle.

## Activité {#activity}

La vue **Activity** liste chaque instruction exécutée depuis l'éditeur et chaque appel d'outil effectué par l'assistant, du plus récent au plus ancien, avec l'heure, l'auteur de l'exécution (**You** ou **Agent**), le mode de sécurité, l'instruction, la durée, le nombre de lignes et l'issue (exécuté, en échec, refusé, approuvé, décliné ou attente arrêtée). La liste peut être filtrée par auteur et par issue, et la liste affichée peut être enregistrée au format JSONL.

![Le journal d'activité de StackQL Workbench](/img/workbench/workbench-activity.png)

Les entrées de l'assistant proviennent du [journal d'audit](/command-line-usage/mcp#audit-log) MCP du moteur ; l'issue est donc la décision du moteur lui-même. Le journal d'audit ne contient pas de nombre de lignes ; les lignes de l'agent n'en affichent donc aucun.

## Identifiants {#credentials}

Les identifiants des providers sont les variables d'environnement que lit le moteur, comme pour la commande `stackql`. Consultez la documentation de chaque provider pour connaître les variables nécessaires. Workbench indique quelles variables sont définies et n'affiche jamais leurs valeurs.

- **Windows** : le moteur reçoit les variables de votre compte utilisateur et de la machine. Une variable définie pendant que Workbench est ouvert, avec `setx` ou dans les paramètres système, est utilisée après **Providers -> Reload Credentials**, qui redémarre le moteur. Il n'est pas nécessaire de fermer Workbench.
- **macOS** : une application lancée depuis le Finder ou le Dock ne voit pas les variables exportées dans un profil de shell ; utilisez donc un fichier d'identifiants.

Un fichier d'identifiants se définit dans **Settings -> Credentials file** et est transmis au moteur avec [`--env.file`](/command-line-usage/global-flags). Un fichier dotenv accepte un `KEY=VALUE` par ligne ; une valeur qui s'étend sur plusieurs lignes, comme une clé de compte de service Google, arrête donc le moteur au démarrage avec `expected KEY=VALUE on line N`. Placez une telle valeur sur une seule ligne, ou utilisez un fichier `.json`, `.yaml` ou `.toml` contenant un mappage plat de noms vers des valeurs. L'enregistrement du paramètre redémarre le moteur.

## Paramètres {#settings}

**Settings** (Ctrl+,) comporte deux sections. Chaque chemin peut être saisi ou choisi avec **Browse**.

- **Engine** : l'emplacement de `stackql`, le dossier de données du moteur et le fichier d'identifiants. Le dossier de données est l'endroit où le moteur conserve les providers qu'il a téléchargés. Par défaut, il s'agit de `.stackql` dans votre dossier personnel, que la commande `stackql` utilise aussi ; un provider téléchargé dans l'un est donc disponible dans l'autre. L'enregistrement des paramètres du moteur redémarre le moteur.
- **Model backend** : consultez [Backends de modèle](#model-backends).

Workbench n'écrit rien dans le dossier où il est installé. Il conserve son état par utilisateur :

| Contenu | Windows | macOS |
|---|---|---|
| Paramètres, historique des instructions, journal d'audit de l'agent et journal de l'application | `%APPDATA%\io.stackql.workbench` | `~/Library/Application Support/io.stackql.workbench` |
| Icônes de providers et Query Library en cache | `%LOCALAPPDATA%\io.stackql.workbench` | `~/Library/Caches/io.stackql.workbench` |
| Providers téléchargés par le moteur | `%USERPROFILE%\.stackql` | `~/.stackql` |

## Raccourcis clavier {#keyboard-shortcuts}

Sous macOS, utilisez Cmd à la place de Ctrl.

| Raccourci | Action |
|---|---|
| Ctrl+N | Nouveau chat |
| Ctrl+1, Ctrl+2, Ctrl+3, Ctrl+4 | Chat, Explorer, Activity, Library |
| Ctrl+P | Accéder à une ressource |
| Ctrl+B | Afficher ou masquer le menu latéral |
| Ctrl+T | Nouvel onglet d'éditeur |
| Ctrl+Enter | Exécuter |
| Ctrl+Shift+Enter | Exécuter la sélection ou l'instruction courante |
| Ctrl+, | Settings |

Les issues et les demandes de fonctionnalités sont à ouvrir dans [stackql/stackql-workbench](https://github.com/stackql/stackql-workbench/issues), également accessible depuis **Help -> Report an Issue**.
