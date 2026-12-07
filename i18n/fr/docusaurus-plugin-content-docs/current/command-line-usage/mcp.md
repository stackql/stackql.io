---
title: mcp
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - mcp
  - model context protocol
  - infrastructure-as-code
  - configuration-as-data
  - inventaire cloud
description: "La commande stackql mcp exécute StackQL comme serveur Model Context Protocol pour agents IA : modes de déploiement, authentification des clients, modes de sécurité, limites des requêtes, extensions, rechargement des identifiants, journal d'audit."
image: "/img/stackql-featured-image.png"
---

Commande utilisée pour lancer StackQL en tant que serveur Model Context Protocol (MCP), ce qui permet aux agents et assistants IA d'interagir avec l'infrastructure cloud à l'aide des capacités de requête de StackQL.

:::info[Qu'est-ce que MCP ?]

Le [Model Context Protocol (MCP)](https://modelcontextprotocol.io/) est un protocole ouvert qui standardise la manière dont les applications d'IA interagissent avec les sources de données et les outils externes.  En exécutant StackQL en tant que serveur MCP, vous permettez aux agents IA (Claude, Cursor, Continue, agents personnalisés, etc.) d'interroger et de gérer l'infrastructure cloud de plusieurs providers en langage naturel.

:::

* * *

### Syntaxe {#syntax}

`stackql mcp [flags]` pour un serveur MCP autonome.

`stackql srv [flags]` pour exécuter le serveur MCP aux côtés du serveur de protocole filaire PostgreSQL dans le même processus.

* * *

### Modes de déploiement {#deployment-modes}

Le serveur MCP de StackQL peut être déployé dans trois configurations différentes pour répondre à diverses exigences d'architecture.  Les exemples ci-dessous activent explicitement le service sans authentification avec `"allow_unauthenticated": true`, ce qui convient au développement local ; pour tout ce qu'un autre processus ou un autre hôte peut atteindre, configurez plutôt un jeton bearer (voir [Authentification des clients HTTP](#http-client-authentication)).

#### 1. Serveur MCP autonome {#1-standalone-mcp-server}

Exécutez StackQL en tant que serveur MCP dédié sur un port donné.

```bash
stackql mcp \
  --mcp.server.type=http \
  --mcp.config '{"server": {"transport": "http", "address": "127.0.0.1:9912", "allow_unauthenticated": true}}'
```

**Cas d'utilisation :** lorsque vous avez uniquement besoin d'un accès par le protocole MCP et que la compatibilité avec le protocole filaire PostgreSQL n'est pas nécessaire.

#### 2. Serveur MCP + PostgreSQL (en mémoire) {#2-mcp--postgresql-server-in-memory}

Exécutez simultanément les serveurs MCP et PostgreSQL, avec une communication en mémoire entre eux.

```bash
stackql srv \
  --mcp.server.type=http \
  --mcp.config '{"server": {"transport": "http", "address": "127.0.0.1:9912", "allow_unauthenticated": true}}' \
  --pgsrv.port 5665
```

**Cas d'utilisation :** lorsque vous avez besoin à la fois d'un accès par le protocole MCP pour les agents IA et du protocole filaire PostgreSQL pour les clients de base de données traditionnels, avec des performances maximales grâce à la communication en mémoire.

#### 3. Serveur MCP + PostgreSQL (proxy inverse) {#3-mcp--postgresql-server-reverse-proxy}

Exécutez les deux serveurs avec une communication TCP, ce qui prend en charge les déploiements distribués et le chiffrement TLS.

```bash
stackql srv \
  --mcp.server.type=reverse_proxy \
  --mcp.config '{"server": {"transport": "http", "address": "127.0.0.1:9004", "allow_unauthenticated": true}, "backend": {"dsn": "postgres://stackql:stackql@127.0.0.1:5446?default_query_exec_mode=simple_protocol"}}' \
  --pgsrv.port 5446
```

**Avec chiffrement TLS :**

```bash
stackql srv \
  --mcp.server.type=reverse_proxy \
  --mcp.config '{"server": {"tls_cert_file": "/path/to/server_cert.pem", "tls_key_file": "/path/to/server_key.pem", "transport": "http", "address": "127.0.0.1:9004", "auth_token_env_var": "STACKQL_MCP_TOKEN"}, "backend": {"dsn": "postgres://stackql:stackql@127.0.0.1:5446?default_query_exec_mode=simple_protocol"}}' \
  --pgsrv.port 5446
```

TLS chiffre le transport mais n'authentifie pas le client ; cet exemple exige donc aussi le jeton bearer contenu dans `STACKQL_MCP_TOKEN`.

**Cas d'utilisation :** lorsque vous devez séparer les charges de travail MCP et PostgreSQL entre différents processus ou hôtes, ou lorsque vous avez besoin du chiffrement TLS pour le point de terminaison MCP.

* * *

### Options de configuration {#configuration-options}

#### Type de serveur MCP {#mcp-server-type}

| Type | Description |
|--|--|
|`http`|Mode serveur HTTP direct - les requêtes MCP sont traitées dans le processus par le moteur StackQL.|
|`reverse_proxy`|Mode proxy inverse - les requêtes MCP sont transmises à un serveur PostgreSQL sous-jacent via le DSN configuré.  Utilisé avec `stackql srv`.|
|`stdio`|Transport par entrée/sortie standard - le serveur lit les requêtes sur `stdin` et écrit les réponses sur `stdout`.  Utilisé par les clients MCP embarqués dans un éditeur (Claude Desktop, Cursor, etc.).|

#### Format de journal MCP {#mcp-log-format}

L'option `--mcp.log.format` sélectionne l'encodage du journal d'audit : `jsonl` (valeur par défaut) ou `otel` (enregistrements de journal OpenTelemetry OTLP/JSON).  Elle prévaut sur `server.audit.format` dans l'objet de configuration.  Consultez [Format de journal](#log-format).

#### Version du protocole MCP {#mcp-protocol-version}

L'option `--mcp.protocol.version` définit la révision du protocole la plus récente que le serveur annonce : `auto` (valeur par défaut, toutes les révisions prises en charge), `2026-07-28` (sans session uniquement) ou une révision plus ancienne telle que `2025-11-25` (cette révision et les précédentes).  Elle prévaut sur `server.protocol_version` dans l'objet de configuration.  Consultez [Fixer la révision](#pinning-the-revision).

#### Objet de configuration MCP {#mcp-configuration-object}

L'option `--mcp.config` accepte un objet JSON de la structure suivante.

##### Configuration du serveur {#server-configuration}

| Champ | Description | Obligatoire |
|--|--|--|
|`server.transport`|Protocole de transport - `http` ou `stdio`.|Oui|
|`server.address`|Adresse et port d'écoute du serveur MCP (par exemple `127.0.0.1:9912`).  Transport HTTP uniquement.|Pour `http`|
|`server.tls_cert_file`|Chemin du fichier de certificat TLS pour HTTPS.|Non|
|`server.tls_key_file`|Chemin du fichier de clé privée TLS pour HTTPS.|Non|
|`server.auth_token_env_var`|Nom d'une variable d'environnement contenant un jeton bearer prépartagé.  Lorsqu'il est défini, chaque requête HTTP doit porter `Authorization: Bearer <token>` ; le serveur refuse de démarrer si la variable est absente ou vide.  Consultez [Authentification des clients HTTP](#http-client-authentication).|Ce champ, `oauth` ou `allow_unauthenticated`, pour `http`|
|`server.oauth`|Configuration de serveur de ressources OAuth : chaque requête HTTP doit porter un JWT signé provenant d'un serveur d'autorisation externe de confiance.  Ne peut pas être combiné avec `auth_token_env_var` ni avec `allow_unauthenticated`.  Consultez [Authentification JWT OAuth](#oauth-jwt-authentication).|Ce champ, `auth_token_env_var` ou `allow_unauthenticated`, pour `http`|
|`server.allow_unauthenticated`|Activation explicite du service du transport HTTP sans authentification des clients.  Valeur par défaut : `false`.|Ce champ, `auth_token_env_var` ou `oauth`, pour `http`|
|`server.approval_key_env_var`|Nom d'une variable d'environnement contenant la clé HMAC-SHA256 qui signe l'état de la requête d'approbation renvoyé avec une [demande d'approbation](#server-modes).  La valeur doit comporter au moins 32 octets et n'est jamais journalisée ni auditée.  Lorsqu'elle n'est pas définie, chaque processus utilise une clé aléatoire, ce qui convient à `stdio` et à une instance HTTP unique ; définissez la même valeur sur chaque instance d'un déploiement HTTP sans session placé derrière un répartiteur de charge.|Non|
|`server.mode`|Contrat de sécurité qui contrôle les mutations et les opérations de cycle de vie.  L'une des valeurs `read_only`, `safe` (valeur par défaut), `delete_safe`, `full_access`.  Consultez [Modes du serveur](#server-modes).|Non|
|`server.read_only`|Alias booléen **hérité** de `mode: read_only`.  Lorsque les deux champs sont définis, `mode` l'emporte.|Non|
|`server.max_concurrent_requests`|Nombre maximal d'appels au backend en cours pour l'ensemble des clients du processus ; les appels supplémentaires sont mis en file d'attente.  Valeur par défaut : `100` ; `0` ou une valeur négative supprime le plafond.  Consultez [Limites des requêtes](#request-limits).|Non|
|`server.request_timeout`|Budget d'un appel au backend, attente en file incluse, sous forme de chaîne de durée telle que `"30s"` ou `"2m"`.  Valeur par défaut : `"30s"` ; `"0s"` ou une valeur négative supprime l'échéance.  Consultez [Limites des requêtes](#request-limits).|Non|
|`server.render`|Rendu par défaut du texte des résultats d'outils : `markdown` (valeur par défaut) ou `json`.  L'argument `format` d'un appel d'outil le remplace.|Non|
|`server.stateless`|Sert Streamable HTTP sans sessions (pas de `Mcp-Session-Id`), ce qui est la manière dont la révision du protocole `2026-07-28` est servie en HTTP.  Valeur par défaut : `false`.  Ignoré pour `stdio`.  Consultez [Prise en charge des révisions du protocole](#protocol-revision-support).|Non|
|`server.protocol_version`|Révision du protocole la plus récente annoncée : `auto` (valeur par défaut), `2026-07-28` ou une révision plus ancienne telle que `2025-11-25`.  `2026-07-28` implique `stateless` pour Streamable HTTP.  Consultez [Fixer la révision](#pinning-the-revision).|Non|
|`server.audit`|Configuration du sous-système d'audit, dont `audit.format` (`jsonl` ou `otel`).  Consultez [Journal d'audit](#audit-log).|Non|
|`server.extensions`|Extensions MCP à activation explicite : `skills`, `tasks` et `files`, toutes désactivées par défaut.  Consultez [Extensions MCP](#mcp-extensions).|Non|

##### Configuration du backend (mode proxy inverse uniquement) {#backend-configuration-reverse-proxy-mode-only}

| Champ | Description | Obligatoire |
|--|--|--|
|`backend.dsn`|Chaîne de connexion PostgreSQL du serveur StackQL backend.|Oui (pour `reverse_proxy`)|

<br />

:::info

Le DSN du backend doit inclure le paramètre `default_query_exec_mode=simple_protocol` pour une compatibilité optimale.

:::

##### Listes d'autorisation {#allowlists}

| Champ | Description |
|--|--|
|`enabled_tools`|Tableau des noms d'outils que le serveur est autorisé à publier.  S'il est omis ou vide, tous les outils intégrés sont enregistrés.  Sert à exposer un sous-ensemble restreint (par exemple un serveur d'inventaire en lecture seule).|
|`enabled_prompts`|Tableau de noms de prompts.  Même sémantique que `enabled_tools`, mais pour la surface des prompts.|
|`enabled_resources`|Tableau de noms de ressources.  Même sémantique que `enabled_tools`, mais pour la surface des ressources.  Lorsque toutes les ressources sont exclues par le filtre, la capacité des ressources n'est pas déclarée.|

<br/>

Exemple - un serveur qui publie uniquement `server_info` et `list_providers` :

```json
{
  "server": {"transport": "http", "address": "127.0.0.1:9912", "allow_unauthenticated": true},
  "enabled_tools": ["server_info", "list_providers"]
}
```

##### Autres champs de premier niveau {#other-top-level-fields}

| Champ | Description |
|--|--|
|`disable_instructions`|`true` supprime les instructions du serveur renvoyées sinon dans le résultat `initialize` (et dans la ressource `stackql://docs/instructions`).  Valeur par défaut : `false`.|
|`query_library`|Emplacement où les outils [`query_library_search`](/mcp/query_library_search) et [`query_library_get`](/mcp/query_library_get) lisent la Query Library publiée.  Clés : `base_url` (par défaut `https://stackql.io/docs/query-library`, ou la variable d'environnement `STACKQL_QUERY_LIBRARY_BASE_URL`), `fallback_url` (un miroir GitHub brut par défaut), `offline` (`true` ne sert que l'instantané embarqué dans le binaire ; également `STACKQL_QUERY_LIBRARY_OFFLINE`) et `ttl_seconds` (durée de vie du cache du manifeste, `300` par défaut ; également `STACKQL_QUERY_LIBRARY_TTL`).  Une valeur de configuration l'emporte sur la variable d'environnement.  Lorsque toutes les récupérations échouent, les outils servent la copie en cache ou embarquée et marquent la réponse `stale`.|

* * *

### Prise en charge des révisions du protocole {#protocol-revision-support}

La révision du protocole `2026-07-28`, `server.stateless` et le format de journal d'audit `otel` sont disponibles dans les versions de StackQL à partir de `v0.11.660`.  `server.protocol_version` et l'option `--mcp.protocol.version` sont disponibles dans les versions de StackQL à partir de `v0.12.732`.

Le serveur parle toutes les révisions du Model Context Protocol prises en charge par le [SDK MCP Go](https://github.com/modelcontextprotocol/go-sdk) et négocie client par client, de sorte qu'un parc de clients hétérogènes fonctionne avec un seul serveur.

| Révision | Cycle de vie | Demande d'approbation (`safe` / `delete_safe`) |
|--|--|--|
|`2026-07-28` (annoncée)|Pas de handshake : `server/discover`, puis chaque requête porte `io.modelcontextprotocol/protocolVersion` et `io.modelcontextprotocol/clientCapabilities` dans `_meta` (plus les en-têtes `Mcp-Protocol-Version`, `Mcp-Method` et `Mcp-Name` en HTTP).|Résultat `input_required`, que le client relance avec `inputResponses` (SEP-2322).|
|`2025-11-25`, `2025-06-18`|Handshake `initialize` / `notifications/initialized`.|Requête `elicitation/create` à l'initiative du serveur.|
|`2025-03-26`, `2024-11-05`|Comme ci-dessus.|Comme ci-dessus.|

<br />

**stdio** sert toutes les révisions dans un seul processus : la première requête d'un client `2026-07-28` est servie sans handshake et le `initialize` d'un client plus ancien fonctionne toujours.  Rien n'est à configurer pour Claude Desktop, les lanceurs npm / PyPI ou l'image Docker.

**Streamable HTTP** utilise par défaut le modèle avec état, à une session par client (`Mcp-Session-Id`), que le SDK sert pour les révisions jusqu'à `2025-11-25`.  Une requête `2026-07-28` reçoit l'erreur JSON-RPC `-32022` (version de protocole non prise en charge ; un simple HTTP 400 dans les versions jusqu'à `v0.12.718`) dont `data.supported` liste les révisions à handshake, et `server/discover` annonce la même chose ; le client négocie donc une révision inférieure et les intégrations HTTP existantes conservent leurs sessions et leurs demandes d'approbation inchangées.  Définissez `server.stateless` (ou fixez la révision à `2026-07-28`, [ci-dessous](#pinning-the-revision)) pour servir `2026-07-28` nativement en HTTP :

```bash
stackql mcp \
  --mcp.server.type=http \
  --mcp.config '{"server": {"transport": "http", "address": "127.0.0.1:9912", "allow_unauthenticated": true, "stateless": true}}'
```

Un serveur sans session n'émet aucun `Mcp-Session-Id`, répond à `GET` et `DELETE` par 405 (il n'y a pas de session à fermer), garde `tools/list`, `prompts/list` et `resources/list` invariants d'une connexion à l'autre, et fait passer l'aller-retour d'approbation par `input_required`.  Il accepte toujours le `initialize` d'un client plus ancien et lui sert les lectures, mais il ne peut pas conserver la capacité d'élicitation que ce client a déclarée à l'initialisation (chaque requête obtient une session éphémère) ; les clients plus anciens ne peuvent donc pas approuver les écritures soumises à approbation sur un serveur sans session.  Choisissez `stateless` pour les hôtes à la révision actuelle et la valeur par défaut pour un parc qui comprend encore des clients plus anciens.

Le serveur ne conserve aucun état entre les appels : le mode, l'audit et les identifiants des providers relèvent de la configuration au niveau du processus, de sorte que rien n'a besoin d'être déplacé derrière des handles explicites.

#### Fixer la révision {#pinning-the-revision}

Par défaut, le serveur annonce toutes les révisions prises en charge et négocie client par client.  L'option `--mcp.protocol.version`, ou `server.protocol_version` dans l'objet de configuration (l'option l'emporte), définit la révision la plus récente annoncée :

```bash
# sessionless only; stateless Streamable HTTP is implied
stackql mcp \
  --mcp.server.type=http \
  --mcp.protocol.version=2026-07-28 \
  --mcp.config '{"server": {"transport": "http", "address": "127.0.0.1:9912", "allow_unauthenticated": true}}'

# handshake lifecycle only
stackql mcp --mcp.server.type=stdio --mcp.protocol.version=2025-11-25
```

| Valeur | Annoncé | Effet |
|--|--|--|
|`auto` (valeur par défaut) ou absente|Toutes les révisions prises en charge.|Négociation comme ci-dessus : la révision la plus élevée que les deux parties parlent.|
|`2026-07-28`|`2026-07-28` uniquement.|Sans session uniquement, et `stateless` est implicite pour Streamable HTTP.  Le `initialize` d'un client plus ancien reçoit la réponse `2025-11-25`, signal pour ce client de se déconnecter plutôt que de lire la réponse comme le nouveau cycle de vie.|
|`2025-11-25` (ou toute révision plus ancienne)|Cette révision et toutes les précédentes.|Cycle de vie à handshake uniquement : une requête `2026-07-28` reçoit l'erreur JSON-RPC `-32022` avec `data.supported` listant les révisions annoncées, afin que le client puisse renégocier.  Les clients à handshake plus anciens conservent leur propre révision.|

<br />

Toute autre valeur fait échouer la validation de la configuration au démarrage, et l'erreur indique les valeurs autorisées.

#### Limites de transport {#transport-limits}

Les corps des requêtes Streamable HTTP sont plafonnés à 4 MiB (HTTP 413 au-delà), un JSON imbriqué sur plus de 1000 niveaux est rejeté avant l'analyse, et une trame `stdio` est plafonnée à 8 MiB.  Aucune de ces limites n'est configurable ; toutes se situent bien au-dessus de toute instruction SQL que le serveur accepte.

L'écouteur Streamable HTTP applique aussi des limites de connexion fixes : un délai d'expiration de 10 secondes pour la lecture des en-têtes de requête, un délai d'expiration de 30 secondes pour la lecture d'une requête entière, un délai d'inactivité keep-alive de 60 secondes et un maximum de 1 MiB pour les en-têtes de requête.  Il n'y a pas de délai d'expiration en écriture, car une réponse Streamable HTTP peut rester ouverte pendant qu'elle délivre des événements.  Ces limites s'appliquent indépendamment des [limites des requêtes](#request-limits) ci-dessous.

#### Métadonnées de cache des réponses {#response-cache-metadata}

En révision `2026-07-28`, les résultats de liste (`tools/list`, `prompts/list`, `resources/list` et la liste des skills) portent des métadonnées de cache privées avec une durée de vie de 30 secondes ; le contenu des ressources et les résultats de `server/discover` sont marqués comme privés et immédiatement périmés.  Les résultats de requête ne sont jamais mis en cache.

* * *

### Limites des requêtes {#request-limits}

:::note

Les limites sont appliquées dans les versions de StackQL à partir de `v1.1.959`.

:::

`server.max_concurrent_requests` et `server.request_timeout` bornent le travail du serveur sur le backend.  Les valeurs par défaut sont de 100 appels simultanés au backend et d'un délai d'expiration de 30 secondes, et un paramètre omis conserve sa valeur par défaut même lorsque l'objet `server` définit d'autres champs.  Un `0` explicite (`"0s"` pour le délai d'expiration) ou une valeur négative désactive cette limite.

```bash
stackql mcp \
  --mcp.server.type=http \
  --mcp.config '{"server": {"transport": "http", "address": "127.0.0.1:9912", "allow_unauthenticated": true, "max_concurrent_requests": 8, "request_timeout": "2m"}}'
```

- Les limites s'appliquent au travail sur le backend (requêtes, découverte, appels au registre et aux identifiants) et sont partagées par tous les clients du processus.  `server_info` n'effectue aucun travail sur le backend et n'est jamais limité.
- `max_concurrent_requests` plafonne les appels en cours ; les appels supplémentaires sont mis en file d'attente.  `request_timeout` est le budget d'un appel, attente en file incluse ; définissez donc les deux : sans délai d'expiration, un appel en file d'attente attend jusqu'à ce que son client abandonne.
- Un appel que le [mode](#server-modes) refuse, ou qui attend l'approbation de l'utilisateur, n'occupe aucun emplacement et ne consomme rien de son budget.
- Les deux issues sont des erreurs d'outil qui nomment le paramètre et sont écrites dans le journal d'audit.  `server busy` signifie que l'appel ne s'est jamais exécuté et peut être réessayé sans risque.  Un appel de mutation ou de cycle de vie qui a expiré peut déjà avoir pris effet chez le provider ; vérifiez donc son état avant de réessayer.
- Choisissez un `request_timeout` supérieur à l'appel le plus lent que vous prévoyez ; un appel qui le dépasse est annulé.  Les longues exécutions d'IaC native peuvent s'exécuter comme des [tâches](#tasks), qui ont leur propre délai d'expiration.

* * *

### (Re)chargement des identifiants (`--env.file` + `reload_credentials`) {#credential-resourcing---envfile--reload_credentials}

:::note

`--env.file` et l'outil `reload_credentials` sont disponibles dans les versions de StackQL postérieures à `v0.10.542`.

:::

Le bloc d'environnement d'un processus est figé à son lancement.  Cela pose deux problèmes pour les serveurs MCP :

- Un serveur MCP `stdio` lancé par un client de bureau (Claude Desktop, Cursor, etc.) sans les variables d'environnement d'identifiants ne peut jamais les voir - le client transmet son propre environnement au sous-processus.
- Les identifiants de courte durée renouvelés n'atteignent jamais une session de serveur de longue durée.

L'option `--env.file` comble ces deux lacunes en désignant un fichier d'identifiants qui sert de magasin d'identifiants modifiable :

```bash
stackql mcp --mcp.server.type=stdio --env.file /path/to/stackql-credentials.env
```

#### Sémantique du chargement {#sourcing-semantics}

Le fichier est chargé dans l'environnement du processus au démarrage, pour chaque point d'entrée (`exec`, `shell`, `srv`, `registry`, `mcp`) :

- Lorsque l'option est vide ou absente, rien ne se passe - les identifiants sont résolus à la demande depuis l'environnement du processus au moment de la requête, exactement comme dans le comportement historique.
- Un fichier absent est créé au démarrage, vide et au format que sélectionne son suffixe (mode `0600` sous Unix, répertoires parents compris), afin que les installations empaquetées puissent passer l'option sans condition.  Un fichier existant n'est jamais modifié.
- Un fichier mal formé ou illisible est une erreur fatale au démarrage.  Dans un fichier dotenv, une ligne qui n'est ni vide ni un commentaire et qui ne contient pas de `=` arrête le démarrage avec `expected KEY=VALUE on line N` (les versions jusqu'à `v1.0.888` l'ignoraient).
- Seules les clés dont la valeur n'est pas vide sont définies ; les variables d'environnement existantes du processus **sont** écrasées (le fichier est la source de vérité) ; rien n'est jamais supprimé.
- L'option est disponible en ligne de commande uniquement - elle n'est pas lue depuis `.stackqlrc`.

Le format est choisi d'après le suffixe du fichier.  Un fichier se terminant par `.toml`, `.yaml`, `.yml` ou `.json` doit contenir un seul mappage plat de clés de type chaîne de caractères vers des valeurs scalaires (un `null` structuré devient le texte `null`) ; les formats structurés sont disponibles dans les versions de StackQL à partir de `v1.1.959`.  Tout autre suffixe est lu comme dotenv, un `KEY=VALUE` par ligne, où les commentaires `#`, les lignes vides, un préfixe `export ` facultatif, des guillemets simples ou doubles facultatifs autour de la valeur et les fins de ligne CRLF sont tous tolérés :

```bash
# stackql-credentials.env
export OKTA_SECRET_KEY="00abc...xyz"
STACKQL_GITHUB_USERNAME=myuser
STACKQL_GITHUB_PASSWORD='ghp_mytoken'
```

Les mêmes identifiants en YAML, dans un fichier nommé `stackql-credentials.yaml` :

```yaml
OKTA_SECRET_KEY: "00abc...xyz"
STACKQL_GITHUB_USERNAME: myuser
STACKQL_GITHUB_PASSWORD: ghp_mytoken
```

#### `reload_credentials` {#reload_credentials}

L'outil [`reload_credentials`](/mcp/reload_credentials) recharge le fichier `--env.file` dans l'environnement du processus en cours de session, puis indique l'état de résolution des identifiants par provider.  Les valeurs des secrets ne sont jamais renvoyées, journalisées ni auditées - uniquement les noms et les états.  Sans `--env.file` configuré, l'outil se réduit à une simple sonde d'état.

Lorsqu'une requête échoue à la résolution des identifiants, l'erreur MCP porte une indication invitant l'agent à appeler `reload_credentials` puis à réessayer ; les clients agentiques se rétablissent ainsi d'eux-mêmes : écrivez l'identifiant dans le fichier, demandez à l'agent de recharger, et la requête en échec réussit à la nouvelle tentative - aucun redémarrage du serveur n'est nécessaire.

`reload_credentials` n'est pas pris en charge en mode backend `reverse_proxy` - les requêtes s'exécutent dans le processus du serveur stackql distant ; l'outil renvoie donc une erreur invitant l'utilisateur à recharger sur le serveur sous-jacent.

#### Windows et Claude Desktop {#windows-and-claude-desktop}

`setx` écrit dans le registre, pas dans les processus en cours d'exécution, et Claude Desktop transmet son propre environnement (périmé) aux sous-processus MCP - les changements d'identifiants nécessitent donc normalement un redémarrage complet de Claude Desktop.  Avec `--env.file`, le fichier d'identifiants peut être créé ou renouvelé à tout moment et `reload_credentials` le prend en compte sans aucun redémarrage.  Consultez [Utiliser StackQL avec Claude Desktop](/getting-started/claude-desktop) pour un exemple de configuration complet.

* * *

### Authentification des clients HTTP {#http-client-authentication}

:::note

`server.auth_token_env_var` et `server.allow_unauthenticated` sont disponibles dans les versions de StackQL à partir de `v0.12.742`.

:::

Le transport HTTP exige l'authentification des clients.  `server.auth_token_env_var` nomme une variable d'environnement contenant un jeton bearer prépartagé ; chaque requête doit porter `Authorization: Bearer <token>`, faute de quoi elle reçoit la réponse `401`.  Le jeton est lu depuis l'environnement ; il n'apparaît donc jamais dans `--mcp.config` ni dans les arguments du processus.

```bash
export STACKQL_MCP_TOKEN="$(openssl rand -hex 32)"

stackql mcp \
  --mcp.server.type=http \
  --mcp.config '{"server": {"transport": "http", "address": "127.0.0.1:9912", "auth_token_env_var": "STACKQL_MCP_TOKEN"}}'
```

:::info[Authentification du serveur requise]

Servir sans authentification des clients relève d'une activation explicite : définissez `"allow_unauthenticated": true` dans `server`.  Sans `auth_token_env_var`, [`oauth`](#oauth-jwt-authentication) ni `allow_unauthenticated`, le serveur s'arrête au démarrage avec un message qui nomme `auth_token_env_var` et `allow_unauthenticated` ; il s'arrête aussi si la variable du jeton est absente ou vide.  À partir de la version `v0.12.742`, vous devez ajouter l'une de ces clés à `server` lorsque vous utilisez le transport `http`.

:::

TLS (`tls_cert_file` / `tls_key_file`) chiffre le transport mais n'authentifie pas le client ; associez-le à un jeton pour tout écouteur au-delà de l'interface de bouclage.  Les requêtes de navigateur cross-origin (un `Origin` non concordant, ou un `Sec-Fetch-Site` cross-site) sont refusées avec `403`, quelle que soit l'authentification.  Le `stackql_mcp_client` fourni n'envoie aucun en-tête `Authorization` ; un serveur qu'il pilote doit donc activer explicitement le service sans authentification.

À partir de `v1.0`, démarrer le serveur avec [`--access.config`](/command-line-usage/access-management) remplace le contrôle par jeton partagé par une authentification par appelant : chaque requête HTTPS est vérifiée avec le schéma configuré (JWT, bearer statique ou TLS mutuel) et autorisée au regard des règles de politique.  Le TLS du serveur est alors obligatoire, l'authentification `local_os` est refusée en HTTP, et une requête sans identifiants ne se rabat jamais sur le jeton d'environnement du serveur.  La gestion des accès n'est pas disponible avec le type de serveur `reverse_proxy`.

#### Authentification JWT OAuth {#oauth-jwt-authentication}

:::note

`server.oauth` est disponible dans les versions de StackQL à partir de `v1.1.959`.

:::

`server.oauth` fait du transport HTTP un serveur de ressources OAuth : chaque requête MCP doit porter un JWT signé, émis par un serveur d'autorisation externe de confiance, dans un en-tête `Authorization: Bearer`.  StackQL se contente de vérifier les jetons ; il n'obtient pas de jetons et n'agit pas comme serveur d'autorisation.  Toutes les clés sauf `jwks_ca_file`, `cache_ttl` et `clock_skew` sont obligatoires :

```yaml
server:
  transport: http
  address: 127.0.0.1:9912
  tls_cert_file: /etc/stackql/server_cert.pem
  tls_key_file: /etc/stackql/server_key.pem
  oauth:
    issuer: https://auth.example.com/
    audience: https://mcp.example.com/
    resource: https://mcp.example.com/
    jwks_url: https://auth.example.com/.well-known/jwks.json
    # jwks_ca_file: /etc/stackql/oauth-issuer-ca.pem
    metadata_url: https://mcp.example.com/.well-known/oauth-protected-resource
    scopes: [stackql:query]
    algorithms: [RS256]
    cache_ttl: 5m
    clock_skew: 30s
```

| Clé | Description |
|--|--|
|`issuer`|Revendication `iss` attendue.|
|`audience`|Revendication `aud` attendue.|
|`resource`|L'URI de la ressource protégée publié dans les métadonnées de la ressource.|
|`jwks_url`|Emplacement où le serveur d'autorisation publie ses clés de signature.  Les redirections ne sont pas suivies.|
|`jwks_ca_file`|Bundle de CA PEM facultatif pour un serveur d'autorisation privé ; les racines de confiance du système sont utilisées s'il est omis.|
|`metadata_url`|URL du document de métadonnées de la ressource protégée.  Son chemin, qui ne doit pas être la racine, est servi sans identifiants.|
|`scopes`|Scopes que chaque jeton doit porter.|
|`algorithms`|Algorithmes de signature acceptés, par exemple `RS256`.  Les clés RSA doivent faire de 2048 à 4096 bits.|
|`cache_ttl`|Durée de mise en cache des clés de signature récupérées (bornée).|
|`clock_skew`|Tolérance appliquée aux revendications temporelles des jetons (bornée).|

<br/>

- Les jetons doivent porter l'émetteur et l'audience configurés, une expiration et chaque scope configuré.  Les URL de l'émetteur, du JWKS, de la ressource et des métadonnées doivent toutes être en HTTPS.
- Un ID de clé inconnu actualise le cache des clés au plus une fois par seconde ; publiez donc une clé de remplacement avant de retirer l'ancienne.
- Une réponse JWKS indisponible ou non valide échoue en mode fermé sous forme d'erreur serveur ; un jeton non valide reçoit un rejet d'authentification.
- `oauth` n'est pris en charge qu'avec `transport: http` et ne peut pas être combiné avec `auth_token_env_var`, `allow_unauthenticated` ni l'authentification par certificat client.  Servez le point de terminaison en HTTPS, y compris lorsque TLS se termine au niveau d'un proxy inverse de confiance.
- L'introspection de jetons opaques, la révocation immédiate et les jetons d'accès DPoP ou liés à mTLS ne sont pas pris en charge.  Sans `oauth`, le jeton bearer prépartagé et `stdio` se comportent comme auparavant.

* * *

### Modes du serveur {#server-modes}

`server.mode` choisit l'un des quatre contrats de sécurité.  Tous les quatre autorisent les lectures de métadonnées et les instructions `SELECT` classées en lecture seule ; ils diffèrent dans leur traitement des mutations, des opérations de cycle de vie et des instructions dont l'effet ne peut pas être classé.

| Mode | `SELECT` / métadonnées | `INSERT` / `UPDATE` / `REPLACE` | `DELETE` | `EXEC` (cycle de vie) |
|--|--|--|--|--|
|`read_only`|autorisé|refusé|refusé|refusé|
|`safe` (valeur par défaut)|autorisé|approbation requise|approbation requise|approbation requise|
|`delete_safe`|autorisé|autorisé|approbation requise|approbation requise|
|`full_access`|autorisé|autorisé|autorisé|autorisé|

<br />

**Refusé** renvoie immédiatement une erreur au client.

**Approbation requise** utilise le flux d'élicitation MCP, dont la forme dépend de la [révision du protocole](#protocol-revision-support) négociée :

- Si le client a annoncé la capacité d'élicitation (à l'initialisation, ou dans les capacités client de `_meta` par requête en `2026-07-28`), le serveur demande à l'utilisateur d'approuver l'action au moyen d'un court message (nom de l'outil, classe de requête, SQL).  En `2026-07-28`, la demande est renvoyée sous la forme d'un résultat `input_required` portant une requête d'entrée `elicitation/create` sous l'identifiant `stackql_approval`, et le client relance l'appel avec la réponse dans `inputResponses` ; sur les révisions antérieures, le serveur envoie lui-même la requête `elicitation/create` en cours d'appel.  L'utilisateur accepte, refuse ou annule.
- Si le client n'a **pas** annoncé l'élicitation, l'outil est refusé avec un message qui explique ce manque et oriente l'exploitant vers le mode `full_access`.

L'approbation est donnée par le client ; elle protège donc contre un agent qui agit sans son utilisateur, pas contre un appelant non fiable.  Associez le transport HTTP à l'[authentification des clients](#http-client-authentication) lorsque les appelants ne sont pas de confiance.

Le mode est global pour chaque serveur.  Il n'existe pas de dérogation par outil.

À partir de `v1.0`, [`run_select_query`](/mcp/run_select_query) refuse `INSERT`, `UPDATE`, `REPLACE`, `DELETE` et `EXEC` dans tous les modes, y compris `full_access` ; l'erreur nomme `run_mutation_query` ou `run_lifecycle_operation`.  Chaque outil porte aussi un `title` et les quatre indications de comportement MCP sous forme de booléens explicites (`readOnlyHint`, `destructiveHint`, `idempotentHint`, `openWorldHint`), dérivées de la même classification que celle appliquée par le contrôle de politique.  `openWorldHint` vaut `true` pour `list_registry`, `pull_provider`, `run_select_query`, `run_mutation_query` et `run_lifecycle_operation`, qui atteignent les points de terminaison du registre ou des providers, et `false` pour les outils qui ne lisent que l'état local.  Les indications sont consultatives, pour l'expérience utilisateur du client ; l'application reste du ressort du contrôle de politique.

:::info[Contrôle des charges utiles]

À partir de la version `v0.12.742`, une charge utile contenant plusieurs instructions est contrôlée par son instruction la plus privilégiée dans tous les modes ; `SELECT 1; DELETE ...` est donc traité comme un `DELETE` et l'enregistrement d'audit porte le `query_class` `mutation_delete`.  `validate_select_query` accepte exactement une instruction.

:::

#### Classification des instructions {#statement-classification}

Le contrôle classe le SQL à partir de l'instruction analysée, en suivant les sous-requêtes, les `EXEC` imbriqués et les expressions de table commune définies dans la même instruction.  À partir de `v1.1.959`, une instruction dont l'effet ne peut pas être établi est classée `unknown` : un `SELECT` qui nomme une relation sans son provider (`ec2.instances` après `USE aws`, ou un nom nu qui n'est pas une CTE de la même instruction), une requête `WITH RECURSIVE`, un `SELECT` ou un `WITH` impossible à analyser, et tout autre début d'instruction que le contrôle ne reconnaît pas, y compris `SET` et `UNSET`.  `read_only` refuse les instructions `unknown`, `safe` et `delete_safe` demandent une approbation, et `full_access` les autorise.  Utilisez des noms `provider.service.resource` pleinement qualifiés pour les lectures ordinaires, et attendez-vous à ce qu'un lot qui commence par `SET` (par exemple une [session de provider](/getting-started/provider-sessions) configurée dans le même appel) nécessite une approbation en dehors de `full_access`.

Les instructions d'[IaC native](/getting-started/native-iac) sont contrôlées selon leur verbe SQL : `INSERT INTO stackql_preview.iac.run`, `INSERT INTO stackql_preview.iac.plan` et `UPDATE stackql_preview.iac.recover` relèvent de `mutation_create`, `DELETE FROM stackql_preview.iac.run` relève de `mutation_delete`, et un `SELECT` sur `stackql_preview.iac.plan` ou `stackql_preview.iac.ledger` est une lecture.  À partir de `v1.2.1028`, un `INSERT INTO stackql_preview.iac.run` dont la liste de colonnes inclut `prune` relève de `mutation_delete`, car une [convergence avec élagage](/getting-started/native-iac#pruning-omitted-resources) supprime des ressources.  La classe provient de la liste de colonnes, pas de la valeur : `prune` avec `0` est donc classé de la même manière ; omettez la colonne lorsque l'élagage n'est pas souhaité.  Un `INSERT INTO stackql_preview.iac.plan` reste `mutation_create` même lorsque le jeu de modifications qu'il applique a été prévisualisé avec élagage : examinez donc une prévisualisation avec élagage avant de l'appliquer.

Une [CTE récursive](/language-spec/with#recursive-ctes) s'exécute à partir de `v1.2.1028` et reste classée `unknown` : `read_only` la refuse donc, et `safe` et `delete_safe` demandent une approbation.

La classification n'est pas une analyse complète des effets.  Un nom pleinement qualifié peut tout de même se résoudre en une vue, un alias de provider ou une substitution de variable de session dont le contrôle ne peut pas voir l'effet ; ne comptez donc pas sur `read_only` seul comme frontière de sécurité pour les effets sur le cloud : restreignez aussi les outils publiés et les identifiants des providers.

#### Changement de comportement du mode par défaut {#default-mode-behaviour-change}

Les versions précédentes n'appliquaient la sécurité qu'au moyen d'une seule option `read_only: true/false` dont la valeur par défaut était "aucune application".  La valeur par défaut actuelle (`mode: safe`) soumet d'emblée les mutations à l'approbation de l'utilisateur.  Les exploitants qui utilisent un client compatible avec l'élicitation (Claude Desktop, Cursor, Continue, etc.) verront une demande d'approbation par mutation.  Les exploitants qui exécutent des automatisations, ou le `stackql_mcp_client` fourni (qui n'annonce pas l'élicitation), doivent activer explicitement un mode moins restrictif : `mode: delete_safe` pour exécuter `INSERT`, `UPDATE` et `REPLACE`, ou `mode: full_access` pour exécuter aussi `DELETE` et les opérations de cycle de vie.

La clé JSON / YAML héritée `read_only: true` est toujours acceptée par compatibilité ascendante et est traitée comme équivalente à `mode: read_only`.

#### Exemples {#examples}

```bash
# Read-only: SELECTs proceed; mutations and lifecycle refused immediately.
stackql mcp \
  --mcp.server.type=http \
  --mcp.config '{"server": {"transport": "http", "address": "127.0.0.1:9912", "allow_unauthenticated": true, "mode": "read_only"}}'

# Delete-safe: INSERT/UPDATE/REPLACE proceed; DELETE and EXEC need approval.
stackql mcp \
  --mcp.server.type=http \
  --mcp.config '{"server": {"transport": "http", "address": "127.0.0.1:9912", "allow_unauthenticated": true, "mode": "delete_safe"}}'

# Full access: everything proceeds without prompting.  Use only with trusted
# clients and operators.
stackql mcp \
  --mcp.server.type=http \
  --mcp.config '{"server": {"transport": "http", "address": "127.0.0.1:9912", "allow_unauthenticated": true, "mode": "full_access"}}'
```

* * *

### Journal d'audit {#audit-log}

Chaque appel d'outil écrit un enregistrement dans la destination d'audit configurée, en JSONL par défaut ou sous forme d'enregistrements de journal OpenTelemetry (voir [Format de journal](#log-format)).  L'audit est **activé par défaut**.  L'audit répond à la question "qu'a fait l'agent", pas à "qu'a vu l'agent" - les lignes de résultat des instructions `SELECT` ne sont volontairement pas enregistrées, quel que soit le format.

#### Ce qui est enregistré {#what-gets-recorded}

| Champ | Description |
|--|--|
|`timestamp`|Heure réelle au début de l'appel (RFC3339).|
|`tool`|Nom de l'outil (par exemple `run_select_query`).|
|`mode`|Mode du serveur en vigueur au moment de l'appel.|
|`decision`|`allow` / `refuse_immediate` / `needs_approval_accepted` / `needs_approval_declined` / `needs_approval_cancelled` / `needs_approval_unavailable`.|
|`query_class`|`select` / `mutation_create` / `mutation_delete` / `lifecycle` / `unknown`.  Pour une charge utile contenant plusieurs instructions, la classe de la plus privilégiée.|
|`sql`|Chaîne SQL pour les outils de requête (`run_select_query`, `run_mutation_query`, `run_lifecycle_operation`, `validate_select_query`).|
|`args`|Champs de hiérarchie pour les outils de métadonnées (`list_*`, `describe_method`) ; SQL + `row_limit` pour les outils de requête.  Pour [`attach_policy_document`](/mcp/attach_policy_document), uniquement le nom, le type de média, la taille et l'empreinte du document, jamais son contenu.|
|`duration_ms`|Durée réelle du contrôle + du gestionnaire.|
|`error`|Message d'erreur si l'outil a échoué ou a été refusé.|
|`task_id`, `task_status`|Pour un appel exécuté comme [tâche](#tasks) : l'ID de la tâche, avec `working` sur l'enregistrement de décision écrit au démarrage de la tâche et le statut final sur l'enregistrement écrit à la fin de celle-ci.|

<br />

Les lignes de résultat des instructions `SELECT` sont délibérément exclues - elles peuvent être très volumineuses et contenir des données sensibles.

#### Destination fichier {#file-sink}

La seule destination fournie aujourd'hui est `file`.  Un objet JSON par ligne, fsync après chaque enregistrement, rotation de type lumberjack par taille / âge / nombre de sauvegardes.

```bash
stackql mcp \
  --mcp.server.type=http \
  --mcp.config '{
    "server": {
      "transport": "http",
      "address": "127.0.0.1:9912",
      "allow_unauthenticated": true,
      "audit": {
        "file": {
          "path": "/var/log/stackql-mcp.log",
          "max_size_mb": 100,
          "max_backups": 5,
          "max_age_days": 30
        }
      }
    }
  }'
```

Deux façons d'indiquer l'emplacement :

- `audit.file.path` - un chemin de fichier complet (absolu, ou relatif au répertoire de travail courant, cwd).
- `audit.file.dir` - un répertoire ; la destination y choisit le nom de base `stackql_mcp_server_<RFC3339-utc-second>.log`.

Lorsqu'aucun des deux n'est défini dans `mcp.config`, le serveur MCP donne à `dir` le répertoire de travail courant comme valeur par défaut, afin que les exploitants existants observent le même comportement qu'auparavant.  Le paquet générique de destination sous-jacent refuse lui-même de choisir silencieusement un répertoire - la décision "où atterrissent les journaux" est toujours prise par l'appelant.

Le chemin absolu résolu est écrit sur stderr au démarrage sous la forme `sink file: /path/to/file.log`.

#### Format de journal {#log-format}

Le flux d'audit a deux encodages, écrits dans la même destination fichier :

```bash
stackql mcp --mcp.server.type=stdio --mcp.log.format=jsonl   # default, unchanged
stackql mcp --mcp.server.type=stdio --mcp.log.format=otel    # OTLP/JSON log records
```

L'option prévaut sur `server.audit.format` dans `mcp.config` (`"audit": {"format": "otel"}`).  `jsonl` est compatible à l'octet près avec les enregistrements décrits ci-dessus.  `otel` écrit un objet OTLP/JSON `LogsData` par ligne, la forme que le récepteur `otlp_json_file` de l'OpenTelemetry Collector ingère telle quelle (vérifié avec otelcol-contrib 0.160.0) ; le flux atteint donc n'importe quel pipeline OTLP sans processeur de transformation :

```yaml
receivers:
  otlp_json_file:
    include: [/var/log/stackql-mcp.log]
exporters:
  debug: {}
service:
  pipelines:
    logs:
      receivers: [otlp_json_file]
      exporters: [debug]
```

Chaque appel d'outil produit un enregistrement de journal ; un appel passé par le contrôle d'approbation produit un second enregistrement pour la décision d'élicitation.  Les enregistrements d'un même appel partagent `gen_ai.tool.call.id` et un identifiant de trace.  Un `traceparent` W3C fourni par l'appelant dans `params._meta` est respecté ; sinon, un identifiant de trace est généré par session MCP afin que les enregistrements d'une session d'agent puissent être corrélés.

L'ensemble d'attributs émis est une interface versionnée : le scope d'instrumentation est `github.com/stackql/stackql/pkg/mcp_server/audit` en version `1.0.0`, et `schemaUrl` fixe les conventions stables à `https://opentelemetry.io/schemas/1.44.0`.  Les attributs `gen_ai.*` et `mcp.*` suivent les conventions sémantiques [GenAI](https://github.com/open-telemetry/semantic-conventions-genai/blob/main/docs/gen-ai/gen-ai-spans.md#execute-tool-span) et [MCP](https://github.com/open-telemetry/semantic-conventions-genai/blob/main/docs/gen-ai/mcp.md), qui sont au statut Development ; la version du scope est incrémentée lorsque l'ensemble change.

| Attribut | Enregistrement | Valeur |
|--|--|--|
|`service.name`, `service.version`|ressource|`stackql`, la version de StackQL|
|`gen_ai.operation.name`|appel d'outil|`execute_tool`|
|`mcp.method.name`|les deux|`tools/call` sur l'enregistrement d'appel d'outil, `elicitation/create` sur l'enregistrement de décision|
|`gen_ai.tool.name`|les deux|Nom de l'outil|
|`gen_ai.tool.call.id`|les deux|Généré par appel, partagé par les deux enregistrements|
|`mcp.protocol.version`|les deux|Révision négociée|
|`mcp.session.id`|les deux|Identifiant de session (absent pour les requêtes HTTP sans session)|
|`stackql.mode`|les deux|Mode du serveur|
|`stackql.decision`|les deux|La valeur `decision` du tableau ci-dessus|
|`stackql.query`|appel d'outil|SQL tel quel, pour les outils de requête|
|`stackql.query_class`|appel d'outil|La valeur `query_class`|
|`stackql.provider`|appel d'outil|Provider, pour les outils de métadonnées|
|`stackql.query.source`|appel d'outil|Identifiant d'entrée de la Query Library, lorsqu'il est fourni|
|`stackql.duration_ms`|appel d'outil|Durée réelle|
|`stackql.rows_returned`|appel d'outil|Nombre de lignes, pour les outils qui renvoient des lignes|
|`error.type`, `error.message`|appel d'outil|En cas d'échec : la décision de refus, ou `tool_error` après le contrôle|

<br />

Le corps est `execute_tool <tool>` / `elicitation <tool>` ; la gravité est `INFO`, ou `ERROR` lorsque l'appel a échoué ou a été refusé.  Le contrat de masquage est identique dans les deux formats : les valeurs de résultat ne sont jamais sérialisées, seule l'instruction qui les a produites l'est.

#### Modes de défaillance {#failure-modes}

Lorsque la destination renvoie une erreur, le comportement de la réponse dépend de `audit.failure_mode`.

| failure_mode | Effet |
|--|--|
|`strict` (valeur par défaut)|L'appel d'outil renvoie l'erreur d'audit au client même si l'outil sous-jacent a réussi.  C'est voulu : mieux vaut une réponse ambiguë pour le client qu'un `DELETE` non détecté.|
|`strict_mutations`|Les `SELECT` / lectures de métadonnées se poursuivent avec une note sur stderr ; les mutations et les opérations de cycle de vie font remonter l'erreur d'audit.|
|`best_effort`|Toujours journaliser sur stderr et poursuivre.|

#### Séquencement {#sequencing}

L'écriture d'audit a lieu **après** l'exécution de l'outil (ou son blocage par le contrôle) mais **avant** le retour de la réponse au client.  En mode strict, un échec d'écriture d'audit sur un DELETE réussi signifie que la ligne a disparu mais que le client reçoit une erreur - c'est voulu, afin qu'aucune mutation ne passe sans être auditée.

#### Désactiver l'audit {#disabling-audit}

Pour désactiver entièrement l'audit, comme dans les versions antérieures à `v0.10.474`, qui n'avaient pas d'audit :

```bash
stackql mcp \
  --mcp.server.type=http \
  --mcp.config '{"server": {"transport": "http", "address": "127.0.0.1:9912", "allow_unauthenticated": true, "audit": {"disabled": true}}}'
```

* * *

### Outils MCP disponibles {#available-mcp-tools}

Lorsqu'il s'exécute en tant que serveur MCP, StackQL expose les outils suivants, sous réserve de la liste d'autorisation `enabled_tools` configurée. Chacun renvoie à la fois une vue texte rendue (pour le LLM) et une charge utile structurée et typée (pour les clients programmatiques). Le rendu texte par défaut est un tableau markdown pour les résultats uniformes de plusieurs lignes, ou un bloc KV markdown pour les résultats clairsemés / à un seul enregistrement. Les outils qui ont des arguments acceptent un argument facultatif `format` (`markdown` ou `json`) qui remplace ce rendu ; sinon, le paramètre de rendu du serveur est utilisé. Les entrées ci-dessous listent les arguments propres à chaque tâche ; `?` marque les entrées facultatives.

Cliquez sur le nom d'un outil pour accéder à sa page de référence complète, avec les entrées, le comportement de contrôle et un exemple de prompt.

| Outil | Rendu | Description | Entrées |
|--|--|--|--|
|[`server_info`](/mcp/server_info)|KV|Identité et runtime du serveur : version de stackql, moteur SQL sous-jacent, emplacement du registre de providers, mode, option de lecture seule.  Appelez-le à la demande, par exemple pour diagnostiquer une opération refusée ou soumise à contrôle, ou pour vérifier un comportement propre à une version.|aucune|
|[`list_providers`](/mcp/list_providers)|Tableau|Providers déjà téléchargés dans le cache local - sommet de la hiérarchie.|aucune|
|[`list_services`](/mcp/list_services)|Tableau|Services d'un provider.|`provider`|
|[`list_resources`](/mcp/list_resources)|Tableau|Ressources d'un `provider`.`service`.|`provider`, `service`|
|[`list_methods`](/mcp/list_methods)|Tableau|Méthodes d'accès (opérations HTTP) d'une ressource, avec le verbe SQL auquel chacune correspond et ses paramètres obligatoires.  Appelez-le avant d'écrire toute requête - c'est ici que les paramètres `WHERE` obligatoires sont déduits.|`provider`, `service`, `resource`|
|[`describe_method`](/mcp/describe_method)|KV|Contrat d'E/S typé d'une méthode : entrées obligatoires et facultatives, et champs de sortie qu'un `SELECT` peut référencer.  Les schémas imbriqués sont développés sur un niveau par défaut ; `depth` et `path` permettent d'aller plus loin.|`provider`, `service`, `resource`, `method`, `depth?`, `path?`, `descriptions?`, `param_type?`, `include_global?`|
|[`query_library_search`](/mcp/query_library_search)|Tableau|Trouve des modèles de requête sélectionnés à partir d'une intention en langage naturel. En lecture seule ; les entrées de mutation nécessitent une activation explicite et sont exclues en mode `read_only`.|`intent`, `provider?`, `service?`, `tags?`, `include_mutations?`, `limit?`|
|[`query_library_get`](/mcp/query_library_get)|KV|Récupère un modèle et ses déclarations de paramètres. Avec un `params` non vide, valide les valeurs et renvoie le SQL rendu ainsi que `next_tool`, sans l'exécuter.|`id`, `params?`|
|[`validate_select_query`](/mcp/validate_select_query)|KV|Analyse et planifie un seul `SELECT` sans l'exécuter.  Renvoie `{valid, errors}`.  `SELECT` uniquement ; exactement une instruction.|`sql`|
|[`run_select_query`](/mcp/run_select_query)|Tableau|Exécute un `SELECT`.  Renvoie `{rows}`, plus `{messages}` lorsque le moteur a signalé des messages propres à l'instruction, comme un 404 du provider.  Lectures uniquement.|`sql`, `row_limit?`|
|[`run_mutation_query`](/mcp/run_mutation_query)|KV|Exécute `INSERT`/`UPDATE`/`REPLACE`/`DELETE` sur le provider.  **Effets de bord réels.** Renvoie `{messages, timestamp}`, plus `rows` lorsque l'instruction renvoie des résultats (par exemple avec `RETURNING`).  Contrôlé par le [mode](#server-modes) du serveur.|`sql`|
|[`run_lifecycle_operation`](/mcp/run_lifecycle_operation)|KV|Exécute une opération de cycle de vie `EXEC` de stackql.  Renvoie `{messages, timestamp}`, plus `rows` lorsque l'instruction renvoie des résultats.  Contrôlé par le [mode](#server-modes) du serveur.|`sql`|
|[`list_registry`](/mcp/list_registry)|Tableau|Providers (et leurs versions) disponibles dans le registre configuré.  À distinguer de `list_providers`, qui ne liste que les providers déjà téléchargés.|`provider?`|
|[`pull_provider`](/mcp/pull_provider)|KV|Installe un seul provider depuis le registre dans le cache local.  État du cache local uniquement - aucun effet sur le plan de contrôle ou le plan de données du cloud.|`provider`, `version?`|
|[`reload_credentials`](/mcp/reload_credentials)|Tableau|Recharge les identifiants depuis le fichier `--env.file` dans l'environnement du processus et indique l'état de résolution par provider (`ok`, `unresolved`, `not_checked`).  Ne renvoie jamais les valeurs des secrets.  Autorisé dans tous les modes.|`provider?`|
|[`attach_policy_document`](/mcp/attach_policy_document)|Texte + lien de ressource|Publié uniquement lorsque l'[extension des fichiers](#file-uploads) est activée.  Accepte un document de politique ou de conformité en ligne et l'expose comme ressource `stackql://policies/<id>`.  Mémoire du serveur uniquement.  Autorisé dans tous les modes.|`document`, `label?`|

Consultez `query_library_search` avant d'écrire du SQL à partir de zéro, puis utilisez `query_library_get` pour inspecter et rendre un modèle correspondant. Les outils de requête acceptent aussi un argument facultatif `source` contenant l'identifiant de l'entrée de la Query Library, à des fins d'attribution uniquement ; l'exécution reste soumise au mode du serveur et à la politique d'approbation habituels.

:::note

`describe_resource` a été retiré dans StackQL `v0.12.732` ; les clients MCP, les prompts ou les instructions d'agent qui l'appelaient doivent appeler à la place [`list_methods`](/mcp/list_methods) puis `describe_method`.  Une ressource n'a pas de liste de champs unique, car chaque méthode d'accès renvoie sa propre forme ; les noms de colonnes proviennent donc de [`describe_method`](/mcp/describe_method) pour la méthode vers laquelle une requête est routée.  L'instruction SQL [`DESCRIBE`](/language-spec/describe) est inchangée.

:::

### Prompts MCP disponibles {#available-mcp-prompts}

Sept prompts sont publiés, sous réserve de la liste d'autorisation `enabled_prompts` configurée.  Chacun est un workflow guidé qu'un agent exécute avec les outils MCP de StackQL, et aucun d'entre eux ne modifie les ressources cloud.

| Prompt | Description |
|--|--|
|`getting_started`|Visite guidée interactive de StackQL et du serveur MCP de StackQL pour les nouveaux utilisateurs : concepts, découverte des providers, premières requêtes et étapes suivantes.|
|`cloud_audit`|Audit de sécurité et FinOps multicloud (AWS, Google Cloud, Azure et Entra ID) ; renvoie un rapport de constatations.|
|`cost_cleanup`|Passe de nettoyage FinOps qui repère les ressources inactives et orphelines, estime les économies mensuelles et renvoie une liste priorisée des ressources qui peuvent être supprimées sans risque.|
|`drift_report`|Rapport de dérive qui compare l'infrastructure as code déclarée (état ou plan Terraform, ou un inventaire collé) aux ressources cloud en temps réel ; renvoie un tableau de dérive.|
|`iam_access_review`|Revue des identités et des accès sur AWS IAM, Entra ID, Okta et GitHub ; renvoie une revue des accès prête pour un auditeur (de type SOC 2 ou ISO).|
|`public_exposure_scan`|Recherche des ressources accessibles depuis Internet (stockage public, groupes de sécurité ouverts, adresses IP publiques, points de terminaison de bases de données publics, services Kubernetes exposés) ; renvoie un tableau d'exposition priorisé.|
|`create_deploy_stack`|Guide l'utilisateur dans la génération d'une stack `stackql-deploy` (manifeste et fichiers de ressources `.iql`) avec des requêtes testées en conditions réelles.  Les mutations sont rendues pour `stackql-deploy`, jamais exécutées.|

### Ressources MCP disponibles {#available-mcp-resources}

Quatre documents de référence sont servis via `resources/list` et `resources/read`, sous réserve de la liste d'autorisation `enabled_resources`.

| Ressource | URI | Description |
|--|--|--|
|`stackql_scope_discovery`|`stackql://docs/scope_discovery`|Comment découvrir la portée d'un balayage d'audit pour chaque cloud (régions, projets, abonnements), avec les entrées de la Query Library qui contiennent les requêtes testées.|
|`stackql_server_instructions`|`stackql://docs/instructions`|Les instructions du serveur, identiques à la charge utile `initialize`, pour les clients qui ne transmettent pas ces instructions au modèle.|
|`stackql_audit_rubric`|`stackql://docs/audit_rubric`|Définitions de la gravité, de la dérive et de la confiance de suppression partagées par les prompts d'audit, afin que leurs rapports restent comparables.|
|`stackql_deploy_stack_authoring`|`stackql://docs/deploy_stack_authoring`|Comment rédiger une stack `stackql-deploy`, utilisé par le prompt `create_deploy_stack`.|

<br/>

Lorsque l'[extension des fichiers](#file-uploads) est activée, les documents joints avec `attach_policy_document` sont aussi lisibles sous `stackql://policies/<id>`, et lorsque l'[extension des skills](#skills) est activée, les fichiers de skills sont lisibles via le modèle de ressource `skill://{+path}`.

* * *

### Extensions MCP {#mcp-extensions}

:::note

Les extensions MCP sont disponibles dans les versions de StackQL à partir de `v1.1.975`.

:::

Le serveur implémente trois extensions MCP.  Chacune est désactivée par défaut et s'active dans le bloc `server.extensions` de `--mcp.config`.  Lorsque les trois sont désactivées, les capacités annoncées, les listes d'outils, de prompts et de ressources et tous les résultats sont identiques à ceux obtenus sans le bloc ; les clients qui ne prennent pas en charge les extensions ne sont donc pas affectés.

```json
{"server": {"extensions": {
  "skills": {"enabled": false, "enabled_skills": []},
  "tasks":  {"enabled": false, "timeout": "30m", "retention": "1h", "poll_interval": "5s"},
  "files":  {"enabled": false, "max_inline_bytes": 1048576}
}}}
```

| Clé | Valeur par défaut | Description |
|--|--|--|
|`skills.enabled`|`false`|Sert les skills embarqués via l'extension des skills.|
|`skills.enabled_skills`|tous|Liste d'autorisation de noms de skills, comme `enabled_prompts`.|
|`tasks.enabled`|`false`|Exécute les longs appels d'IaC native de `run_mutation_query` comme des tâches pour les clients qui déclarent l'extension.|
|`tasks.timeout`|`30m`|Durée réelle allouée au travail d'une tâche sur le backend ; remplace `server.request_timeout` pour les tâches.|
|`tasks.retention`|`1h`|Durée pendant laquelle une tâche terminée reste lisible.|
|`tasks.poll_interval`|`5s`|L'intervalle d'interrogation annoncé.|
|`files.enabled`|`false`|Annonce le transfert de fichiers en ligne et publie l'outil `attach_policy_document`.|
|`files.max_inline_bytes`|`1048576`|Taille maximale d'un fichier accepté, en octets ; 2 MiB au plus, ce qui maintient un fichier encodé dans la limite de 4 MiB des requêtes HTTP.|

<br/>

Une extension activée est annoncée sous `capabilities.extensions` dans les résultats `server/discover` et `initialize`.  Un client déclare les extensions qu'il prend en charge dans ses capacités client (par requête en `2026-07-28`, dans `initialize` sur les révisions antérieures).  Le serveur implémente la révision initiale de chaque extension ; une déclaration client qui porte un champ `revision` est donc traitée comme non déclarée.  `stdio` sert toutes les révisions du protocole ; en Streamable HTTP, servez les clients `2026-07-28` avec `"stateless": true`, car un serveur avec état les fait redescendre à `2025-11-25`, où seul un client qui déclare l'extension dans `initialize` l'utilise.

#### Skills {#skills}

L'extension des skills (`io.modelcontextprotocol/skills`) sert deux skills embarqués dans le binaire : `stackql-deploy`, pour rédiger des stacks [stackql-deploy](https://stackql-deploy.io/) avec des requêtes testées en conditions réelles, et `stackql-iac`, pour les instructions SQL de l'[IaC native](/getting-started/native-iac).

```bash
stackql mcp --mcp.server.type=stdio \
  --mcp.config '{"server": {"transport": "stdio", "extensions": {"skills": {"enabled": true}}}}'
```

- `skills/list` renvoie chaque skill activé sous forme d'une entrée complète : son URI (`skill://<name>/SKILL.md`), son front matter YAML et un manifeste de ses fichiers, chacun avec une empreinte `sha256:` et la taille des octets servis.
- `skills/get` prend `{"uri": ...}` et renvoie l'entrée de ce skill ; un URI inconnu provoque l'erreur `-32602`.
- Les fichiers de skills se lisent avec `resources/read` via le modèle de ressource `skill://{+path}` ; `resources/list` reste donc inchangé.

Claude Code charge les skills des serveurs MCP à partir de la version 2.1.331, sur la révision du protocole `2026-07-28`.

#### Tâches {#tasks}

Une longue convergence IaC serait sinon interrompue par `server.request_timeout`.  Lorsque l'extension des tâches (`io.modelcontextprotocol/tasks`) est activée, un `tools/call` ne devient une tâche que si la requête déclare l'extension, que l'outil est `run_mutation_query` et que le SQL est un seul `INSERT` ou `DELETE` sur `stackql_preview.iac.run` ou un `INSERT` sur `stackql_preview.iac.plan`.  Tous les autres appels restent synchrones.

```bash
stackql mcp --mcp.server.type=stdio --preview '{"unstable":true}' \
  --mcp.config '{"server": {"transport": "stdio", "mode": "safe", "extensions": {"tasks": {"enabled": true, "timeout": "45m"}}}}'
```

- Le contrôle du mode, y compris l'aller-retour d'approbation, s'achève d'abord ; seul un appel autorisé à s'exécuter devient une tâche.
- L'appel renvoie une tâche (`resultType: "task"`, `taskId`, `status: "working"`, un intervalle d'interrogation et une durée de vie égale au délai d'expiration plus la période de rétention).  Le travail s'exécute en arrière-plan via les mêmes emplacements de concurrence que les appels synchrones, avec `tasks.timeout` à la place de `server.request_timeout`.
- `tasks/get` renvoie la tâche ; une tâche `completed` porte le même résultat qu'aurait renvoyé un appel synchrone, y compris une erreur d'outil provenant du provider ou du SQL.  Une tâche n'est `failed` qu'en cas d'erreur de protocole, de défaillance interne ou d'échec d'écriture d'audit sous un [mode de défaillance](#failure-modes) strict.
- `tasks/cancel` reçoit un accusé de réception et est enregistré, mais n'interrompt pas l'exécution, car arrêter une convergence en cours de route peut laisser un déploiement partiel.  `tasks/update` accuse réception d'une tâche connue.  `tasks/list`, `tasks/result` et les notifications de tâches ne sont pas implémentés.
- Une tâche appartient à l'appelant qui l'a créée (le sujet OAuth, le client à jeton bearer ou le processus `stdio`) ; la tâche d'un autre appelant, ou une tâche inconnue ou expirée, provoque l'erreur `-32602`.
- Les tâches sont conservées en mémoire : elles ne survivent pas à un redémarrage et ne sont pas partagées entre instances HTTP ; un déploiement HTTP multi-instance ne les prend donc pas en charge.

Claude Code exécute les tâches MCP à partir de la version 2.1.304 de la CLI, dans la conversation principale.

#### Chargement de fichiers {#file-uploads}

L'extension des fichiers (`io.modelcontextprotocol/files`) n'est implémentée que pour le transfert en ligne : elle est annoncée avec `maxInlineBytes` et sans cibles de chargement ; un client envoie donc un fichier encodé en base64 à l'intérieur de l'appel d'outil.  Son activation publie un outil supplémentaire, [`attach_policy_document`](/mcp/attach_policy_document), qui stocke un document de politique ou de conformité (une politique OPA/Rego, un ensemble de contrôles ou un autre document GRC sous forme de texte UTF-8) dans la mémoire du serveur et l'expose sous `stackql://policies/<id>`.

```bash
stackql mcp --mcp.server.type=stdio \
  --mcp.config '{"server": {"transport": "stdio", "extensions": {"files": {"enabled": true}}}}'
```

Claude ne transfère des fichiers que pour les connecteurs répertoriés dans le Connector Directory avec des hôtes de stockage approuvés ; un serveur StackQL exécuté localement ne reçoit donc pas encore de fichiers de Claude.

* * *

### Options {#flags}

| Option | Description |
|--|--|
|`--mcp.server.type`|Type de serveur MCP : `http`, `stdio` ou `reverse_proxy` (ce dernier s'utilise avec `stackql srv`).|
|`--mcp.config`|Objet de configuration JSON du serveur MCP.  YAML est également accepté.|
|`--mcp.log.format`|Encodage du journal d'audit : `jsonl` (valeur par défaut) ou `otel` (enregistrements de journal OpenTelemetry OTLP/JSON).  Prévaut sur `server.audit.format`.  Consultez [Format de journal](#log-format).|
|`--mcp.protocol.version`|Révision du protocole la plus récente annoncée : `auto` (valeur par défaut), `2026-07-28` ou une révision plus ancienne telle que `2025-11-25`.  Consultez [Fixer la révision](#pinning-the-revision).|
|`--env.file`|Fichier d'identifiants (dotenv, ou TOML, YAML ou JSON selon le suffixe) chargé au démarrage et rechargé à la demande par l'outil `reload_credentials`.  Consultez [(Re)chargement des identifiants](#credential-resourcing---envfile--reload_credentials).|
|`--pgsrv.port`|Port TCP du serveur de protocole filaire PostgreSQL (utilisé avec `stackql srv`).|
|`-h`, `--help`|Affiche les informations d'aide.|
|`-v`, `--verbose`|Exécute en mode verbeux avec une sortie supplémentaire.|

&nbsp;
&nbsp;
> consultez [Options globales](/command-line-usage/global-flags) pour des options supplémentaires

:::info

Vous devez définir les variables d'environnement requises pour l'authentification des providers avant de démarrer le serveur MCP, ou désigner un fichier d'identifiants avec [`--env.file`](#credential-resourcing---envfile--reload_credentials).  Pour plus d'informations, consultez [Utiliser un provider](/getting-started/using-a-provider).

:::

* * *

### Exemples {#examples-1}

#### Serveur MCP autonome de base {#basic-standalone-mcp-server}

Lancez un serveur MCP autonome avec l'authentification du provider et un jeton bearer pour ses clients :

```bash
export GOOGLE_CREDENTIALS=$(cat /path/to/google-credentials.json)
export STACKQL_MCP_TOKEN="$(openssl rand -hex 32)"

stackql mcp \
  --mcp.server.type=http \
  --mcp.config '{"server": {"transport": "http", "address": "127.0.0.1:9912", "auth_token_env_var": "STACKQL_MCP_TOKEN"}}' \
  --registry='{"url": "https://registry.stackql.app/providers"}' \
  --auth='{"google": {"type": "service_account", "credentialsfilepath": "/path/to/google-credentials.json"}}'
```

#### Serveur MCP avec serveur PostgreSQL (en mémoire) {#mcp-server-with-postgresql-server-in-memory}

Exécutez les serveurs MCP et PostgreSQL pour un accès par les deux protocoles :

```bash
export GOOGLE_CREDENTIALS=$(cat /path/to/google-credentials.json)

stackql srv \
  --mcp.server.type=http \
  --mcp.config '{"server": {"transport": "http", "address": "127.0.0.1:9912", "allow_unauthenticated": true}}' \
  --pgsrv.port 5665 \
  --registry='{"url": "https://registry.stackql.app/providers"}' \
  --auth='{"google": {"type": "service_account", "credentialsfilepath": "/path/to/google-credentials.json"}}'
```

#### Serveur d'inventaire en lecture seule avec audit vers un chemin connu {#read-only-inventory-server-with-audit-to-a-known-path}

Utile pour un agent d'analyse d'inventaire qui ne doit jamais effectuer de mutation :

```bash
stackql mcp \
  --mcp.server.type=http \
  --mcp.config '{
    "server": {
      "transport": "http",
      "address": "127.0.0.1:9912",
      "allow_unauthenticated": true,
      "mode": "read_only",
      "audit": {"file": {"path": "/var/log/stackql-mcp-audit.log"}}
    }
  }' \
  --registry='{"url": "https://registry.stackql.app/providers"}' \
  --auth='{"google": {"type": "service_account", "credentialsfilepath": "/path/to/google-credentials.json"}}'
```

#### Serveur d'automatisation en accès complet {#full-access-automation-server}

Pour les pipelines d'automatisation de confiance qui ont besoin de mutations et ne peuvent pas répondre aux demandes d'élicitation.  Le pipeline présente le jeton bearer contenu dans `STACKQL_MCP_TOKEN` :

```bash
stackql mcp \
  --mcp.server.type=http \
  --mcp.config '{
    "server": {
      "transport": "http",
      "address": "127.0.0.1:9912",
      "auth_token_env_var": "STACKQL_MCP_TOKEN",
      "mode": "full_access"
    }
  }' \
  --registry='{"url": "https://registry.stackql.app/providers"}' \
  --auth='{"google": {"type": "service_account", "credentialsfilepath": "/path/to/google-credentials.json"}}'
```

#### Serveur MCP sécurisé avec TLS {#secure-mcp-server-with-tls}

Lancez un serveur MCP avec chiffrement TLS en mode proxy inverse :

Générez d'abord les certificats TLS (auto-signés pour le développement) :

```bash
openssl req -x509 -newkey rsa:4096 -keyout server_key.pem -out server_cert.pem -days 365 -nodes
```

Démarrez ensuite le serveur :

```bash
export STACKQL_MCP_TOKEN="$(openssl rand -hex 32)"

stackql srv \
  --mcp.server.type=reverse_proxy \
  --mcp.config '{
    "server": {
      "tls_cert_file": "server_cert.pem",
      "tls_key_file": "server_key.pem",
      "transport": "http",
      "address": "127.0.0.1:9004",
      "auth_token_env_var": "STACKQL_MCP_TOKEN"
    },
    "backend": {
      "dsn": "postgres://stackql:stackql@127.0.0.1:5446?default_query_exec_mode=simple_protocol"
    }
  }' \
  --pgsrv.port 5446 \
  --registry='{"url": "https://registry.stackql.app/providers"}' \
  --auth='{"google": {"type": "service_account", "credentialsfilepath": "/path/to/google-credentials.json"}}'
```

* * *

### Tester votre serveur MCP {#testing-your-mcp-server}

Le dépôt fournit un client MCP de développement (`stackql_mcp_client`) pour les scripts et les tests de régression.  Compilez-le avec :

```bash
python cicd/python/build.py --build-mcp-client
```

Cela produit `./build/stackql_mcp_client`.

Notez que `stackql_mcp_client` n'envoie aucun en-tête `Authorization`, de sorte que le serveur qu'il cible doit définir `"allow_unauthenticated": true` (comme le font les exemples ci-dessus) ; un serveur protégé par jeton lui répond par `401`.  Il n'annonce **pas** non plus la capacité d'élicitation MCP - il est destiné aux scripts non interactifs.  Face à un serveur `safe`, il reçoit le refus "client does not support elicitation" sur les appels de mutation et de cycle de vie ; face à un serveur `delete_safe`, sur les appels `DELETE` et `EXEC`.  Pour des tests interactifs avec des demandes d'élicitation, utilisez un client MCP embarqué dans un éditeur (Claude Desktop, Cursor, Continue).

```bash
# List all available tools
./build/stackql_mcp_client exec \
  --client-type=http \
  --url=http://127.0.0.1:9912

# Server identity, mode and registry
./build/stackql_mcp_client exec \
  --client-type=http \
  --url=http://127.0.0.1:9912 \
  --exec.action server_info

# Re-source the --env.file credentials file and report per-provider
# credential status - a good first diagnostic when queries fail on auth
./build/stackql_mcp_client exec \
  --client-type=http \
  --url=http://127.0.0.1:9912 \
  --exec.action reload_credentials

# List providers already pulled into the local cache
./build/stackql_mcp_client exec \
  --client-type=http \
  --url=http://127.0.0.1:9912 \
  --exec.action list_providers

# List providers (and versions) available in the registry
./build/stackql_mcp_client exec \
  --client-type=http \
  --url=http://127.0.0.1:9912 \
  --exec.action list_registry

# Install a provider from the registry into the local cache
./build/stackql_mcp_client exec \
  --client-type=http \
  --url=http://127.0.0.1:9912 \
  --exec.action pull_provider \
  --exec.args '{"provider": "kafka"}'

# List services for a provider
./build/stackql_mcp_client exec \
  --client-type=http \
  --url=http://127.0.0.1:9912 \
  --exec.action list_services \
  --exec.args '{"provider": "google"}'

# List access methods for a resource (this is how an agent finds required
# WHERE parameters before writing a query)
./build/stackql_mcp_client exec \
  --client-type=http \
  --url=http://127.0.0.1:9912 \
  --exec.action list_methods \
  --exec.args '{"provider": "google", "service": "compute", "resource": "networks"}'

# Validate a SELECT without executing
./build/stackql_mcp_client exec \
  --client-type=http \
  --url=http://127.0.0.1:9912 \
  --exec.action validate_select_query \
  --exec.args '{"sql": "select name from google.compute.networks where project = '"'"'my-project'"'"';"}'

# Execute a SELECT
./build/stackql_mcp_client exec \
  --client-type=http \
  --url=http://127.0.0.1:9912 \
  --exec.action run_select_query \
  --exec.args '{"sql": "select name from google.compute.networks where project = '"'"'my-project'"'"';"}'

# Mutation (a DELETE) - succeeds only against a full_access server:
# stackql_mcp_client does not support elicitation, so safe and delete_safe
# servers refuse it.
./build/stackql_mcp_client exec \
  --client-type=http \
  --url=http://127.0.0.1:9912 \
  --exec.action run_mutation_query \
  --exec.args '{"sql": "delete from google.compute.firewalls where project = '"'"'my-project'"'"' and firewall = '"'"'old-rule'"'"';"}'
```

#### Exemples de réponses {#example-responses}

`server_info` (sur un serveur en mode par défaut, StackQL `v1.0.888` sous Windows via stdio) :

```json
{
  "version": "1.0.888",
  "commit": "f7b4116",
  "build_date": "2026-11-05T00:26:03Z",
  "platform": "Windows",
  "transport": "stdio",
  "sql_backend": "sqlite3",
  "provider_registry": "https://registry.stackql.app/providers",
  "mode": "safe",
  "is_read_only": false
}
```

`run_select_query` :

```json
{
  "rows": [
    {"name": "default"},
    {"name": "pathfinders-test-01"},
    {"name": "returning-test-03"}
  ]
}
```

`run_mutation_query` (sur un serveur `full_access`) :

```json
{
  "messages": ["The operation was despatched successfully"],
  "timestamp": "2026-05-16T10:47:33+10:00 AEST"
}
```

Exemple de ligne du journal d'audit pour la même mutation :

```json
{"timestamp":"2026-05-16T00:47:33Z","tool":"run_mutation_query","mode":"full_access","decision":"allow","query_class":"mutation_delete","sql":"delete from google.compute.firewalls where project = 'my-project' and firewall = 'old-rule';","args":{"sql":"delete from google.compute.firewalls where project = 'my-project' and firewall = 'old-rule';","row_limit":0},"duration_ms":42}
```

* * *

### Intégration avec les assistants IA {#integration-with-ai-assistants}

Pour intégrer le serveur MCP de StackQL à un assistant IA, enregistrez `stackql` comme serveur MCP dans la configuration de l'assistant.  La plupart des clients MCP embarqués dans un éditeur exécutent le serveur sur `stdio` ; pour ceux-ci, utilisez `--mcp.server.type=stdio` et l'assistant lance directement le processus.  Les agents autonomes qui parlent HTTP peuvent se connecter à un processus `stackql mcp --mcp.server.type=http` de longue durée.

Pour Claude Desktop - y compris la fiche de l'Anthropic Connector Directory (la méthode d'installation recommandée), le MCP Bundle téléchargeable (`.mcpb`) et la configuration manuelle - consultez [Utiliser StackQL avec Claude Desktop](/getting-started/claude-desktop).

:::note

L'emplacement des fichiers de configuration varie selon le système d'exploitation et l'assistant IA.  Consultez la documentation de votre assistant IA pour connaître le chemin et le format corrects.

:::

* * *

### Considérations d'architecture {#architecture-considerations}

Pour choisir un mode de déploiement, tenez compte des points suivants :

1. **Autonome (`stackql mcp`)** : configuration la plus simple, idéale pour le développement et pour les clients embarqués dans un éditeur sur `stdio`.
2. **Double serveur en mémoire (`stackql srv` avec `mcp.server.type=http`)** : un seul processus sert à la fois le protocole MCP et le protocole filaire PostgreSQL.  Meilleures performances, convient à la plupart des déploiements en production.
3. **Proxy inverse (`stackql srv` avec `mcp.server.type=reverse_proxy`)** :
   - permet de séparer les charges de travail entre processus ou hôtes
   - prend en charge le chiffrement TLS pour des points de terminaison MCP sécurisés
   - permet la mise à l'échelle indépendante des interfaces MCP et PostgreSQL
   - offre de la souplesse pour l'intégration de CA d'entreprise (remarque : la prise en charge des CA d'entreprise est expérimentale)

Et séparément, en matière de sécurité :

- Commencez avec la valeur par défaut `mode: safe`.  Les clients compatibles avec l'élicitation (Claude Desktop, Cursor, Continue) demandent confirmation à l'utilisateur avant toute mutation.
- Fixez `mode: read_only` pour les agents d'inventaire ou d'analyse qui ne doivent jamais écrire.
- Fixez `mode: delete_safe` lorsque vous voulez une liberté de création et de mise à jour, tout en gardant un humain dans la boucle pour les opérations destructrices.
- Réservez `mode: full_access` aux pipelines d'automatisation de confiance, et uniquement en association avec un journal d'audit que quelqu'un examine.
- Définissez `server.auth_token_env_var` ou `server.oauth` sur tout écouteur HTTP que d'autres processus ou hôtes peuvent atteindre ; `allow_unauthenticated` est destiné au développement local.  TLS seul n'authentifie pas les clients.
- Définissez `server.request_timeout` au-dessus de l'appel le plus lent que vous prévoyez, et activez les [tâches](#tasks) pour les longues exécutions d'IaC native.

:::caution

Lorsque vous utilisez TLS avec des autorités de certification (CA) d'entreprise, une configuration supplémentaire peut être nécessaire.  Cette fonctionnalité est expérimentale et peut nécessiter des ajustements selon votre implémentation de CA.

:::

* * *

### Pour aller plus loin {#further-reading}

- La référence pour les développeurs du paquet est le [README de `pkg/mcp_server`](https://github.com/stackql/stackql/blob/main/pkg/mcp_server/README.md) dans le dépôt stackql.
- La documentation technique destinée aux contributeurs se trouve dans [`docs/mcp.md`](https://github.com/stackql/stackql/blob/main/docs/mcp.md) dans le dépôt stackql et comprend des exemples de réponses détaillés pour chaque outil.
