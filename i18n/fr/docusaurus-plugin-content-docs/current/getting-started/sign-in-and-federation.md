---
title: Connexion et fédération
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - authentification
  - oauth
  - aws iam identity center
  - sso
  - fédération d'identité de charge de travail
  - github actions oidc
description: "Se connecter aux providers StackQL avec AUTH LOGIN (code d'autorisation OAuth, AWS IAM Identity Center) ou échanger des jetons d'identité de charge de travail CI et Kubernetes contre des identifiants cloud."
image: "/img/stackql-featured-image.png"
---

Voir aussi :  
[[` AUTH `]](/language-spec/auth) [[ Utiliser un provider ]](/getting-started/using-a-provider) [[ Sessions de provider ]](/getting-started/provider-sessions)

La plupart des providers s'authentifient à partir de variables d'environnement ou d'un fichier de clé, comme décrit dans [Utiliser un provider](/getting-started/using-a-provider). À partir de `v1.2.1025`, StackQL prend aussi en charge deux méthodes d'authentification qui ne nécessitent aucun secret de longue durée sur la machine qui l'exécute :

- **Connexion interactive**, pour une personne devant un terminal : [`AUTH LOGIN`](/language-spec/auth) exécute un flux de code d'autorisation OAuth 2.0 pour les API qui accordent l'accès à un utilisateur connecté, ou une connexion par appareil AWS IAM Identity Center (SSO) sans l'AWS CLI.
- **Fédération de charge de travail**, pour les jobs de CI et les pods Kubernetes : le jeton d'identité que la plateforme délivre à la charge de travail est échangé contre des identifiants cloud de courte durée lorsqu'un appel d'API en a besoin.

Les deux se configurent dans l'entrée du provider de l'objet JSON [`--auth`](/command-line-usage/global-flags).

## Connexion OAuth {#oauth-sign-in}

Utilisez ce flux lorsqu'une API accorde l'accès à un utilisateur connecté. Inscrivez un client OAuth public auprès du serveur d'autorisation de l'API, activez l'octroi de code d'autorisation avec PKCE S256, et inscrivez l'adresse de rappel exacte `http://127.0.0.1:8765/callback`. Demandez les scopes dont l'API a besoin, y compris tout scope que le serveur d'autorisation exige avant de délivrer un jeton d'actualisation.

1. Placez les points de terminaison et l'ID client dans l'environnement :

   ```bash
   export STACKQL_OAUTH_AUTHORIZE_URL='https://issuer.example/authorize'
   export STACKQL_OAUTH_TOKEN_URL='https://issuer.example/token'
   export STACKQL_OAUTH_CLIENT_ID='your-client-id'
   ```

2. Démarrez StackQL dans le terminal où vous vous connecterez, en remplaçant `myprovider` par le provider installé et `read` par les scopes dont l'API a besoin :

   ```bash
   stackql shell --auth='{
     "myprovider": {
       "type": "interactive",
       "authorization_url_env_var": "STACKQL_OAUTH_AUTHORIZE_URL",
       "token_url_env_var": "STACKQL_OAUTH_TOKEN_URL",
       "client_id_env_var": "STACKQL_OAUTH_CLIENT_ID",
       "redirect_uri": "http://127.0.0.1:8765/callback",
       "scopes": ["read"]
     }
   }'
   ```

3. Exécutez `AUTH LOGIN`. StackQL affiche l'adresse à ouvrir et attend le rappel pendant trois minutes au maximum :

   ```sql
   AUTH LOGIN myprovider INTERACTIVE;
   ```

   ```
   Open this URL to sign in: https://issuer.example/authorize?client_id=your-client-id&code_challenge=...&code_challenge_method=S256&redirect_uri=http%3A%2F%2F127.0.0.1%3A8765%2Fcallback&response_type=code&scope=read&state=...
   ```

   Ouvrez-la dans un navigateur sur la même machine et connectez-vous. Le navigateur affiche `Callback received. Return to StackQL for the sign-in result.` lorsque StackQL a obtenu le code d'autorisation.

4. Exécutez des requêtes sur le provider dans la même session. StackQL actualise le jeton d'accès avant une requête lorsque c'est nécessaire.

Une requête utilise un seul jeton d'accès du début à la fin. Si le jeton expire pendant une requête et ne peut pas être actualisé, reconnectez-vous et exécutez de nouveau la requête. Aucune commande ne permet de forcer une actualisation tant que le jeton est valide ; pour vous reconnecter, exécutez `AUTH REVOKE myprovider;` puis `AUTH LOGIN myprovider INTERACTIVE;` (le serveur d'autorisation peut réutiliser la session du navigateur).

| Champ | Description |
|--|--|
| `type` | `interactive`. |
| `authorization_url`, `authorization_url_env_var` | Le point de terminaison d'autorisation, ou le nom d'une variable d'environnement qui le contient. L'un des deux est obligatoire pour ce flux. |
| `token_url`, `token_url_env_var` | Le point de terminaison de jeton, ou le nom d'une variable d'environnement qui le contient. |
| `client_id`, `client_id_env_var` | L'ID client, ou le nom d'une variable d'environnement qui le contient. |
| `client_secret_env_var` | Pour un client confidentiel, le nom d'une variable d'environnement qui contient son secret. |
| `redirect_uri`, `redirect_uri_env_var` | L'adresse de rappel, par défaut `http://127.0.0.1:8765/callback`. Elle doit utiliser `http`, une adresse IP de bouclage (`127.0.0.1` ou `::1`, pas le nom `localhost`), un port explicite et un chemin, et elle doit correspondre à l'adresse inscrite auprès du serveur d'autorisation. Toute autre valeur échoue avec `OAuth redirect URI must be an HTTP loopback address with an explicit port and callback path`. |
| `scopes`, `scopes_env_var` | Les scopes à demander, ou le nom d'une variable d'environnement qui les contient. |

<br/>

La connexion est conservée en mémoire par la session et prend fin avec le processus.

## AWS IAM Identity Center {#aws-iam-identity-center}

StackQL exécute lui-même la connexion par appareil IAM Identity Center et signe les appels d'API AWS avec les identifiants temporaires du rôle de l'ensemble d'autorisations attribué à l'utilisateur connecté. L'AWS CLI n'est pas nécessaire. Il vous faut un ensemble d'autorisations qui permet les requêtes que vous voulez exécuter dans le compte cible, par exemple `ec2:DescribeVpcs` pour la requête ci-dessous.

1. Configurez un profil nommé dans `~/.aws/config`, ou dans le fichier désigné par `AWS_CONFIG_FILE`, avec le compte, le rôle de l'ensemble d'autorisations, l'URL du portail et la région Identity Center fournis par votre administrateur AWS :

   ```ini
   [profile engineering]
   sso_session = company
   sso_account_id = 123456789012
   sso_role_name = ReadOnlyAccess
   [sso-session company]
   sso_start_url = https://example.awsapps.com/start
   sso_region = us-east-1
   sso_registration_scopes = sso:account:access
   ```

   Le profil doit référencer une section `[sso-session ...]`. Un profil qui contient lui-même `sso_start_url` (la forme héritée) échoue avec `auth: AWS profile "engineering" uses legacy inline SSO; configure sso_session and a matching [sso-session ...] section`.

2. Démarrez StackQL avec le profil nommé dans `aws_profile` (sans ce champ, `AWS_PROFILE` sélectionne le profil). Effacer les variables de clés AWS pour cette commande permet au profil de fournir les identifiants ; utilisez un profil sans clés statiques dans le fichier d'identifiants partagé et sans `credential_process` :

   ```bash
   env -u AWS_ACCESS_KEY_ID -u AWS_SECRET_ACCESS_KEY -u AWS_SESSION_TOKEN \
     stackql shell --auth='{"aws":{"type":"aws_identity_center","aws_profile":"engineering"}}'
   ```

3. Connectez-vous depuis le même shell :

   ```sql
   AUTH LOGIN aws INTERACTIVE;
   ```

   ```
   Open this URL to sign in: https://device.sso.us-east-1.amazonaws.com/
   Enter code: ABCD-EFGH
   ```

   Ouvrez l'adresse, saisissez le code et approuvez la demande. Ajoutez `"open_browser": true` à l'entrée `aws` pour que StackQL ouvre aussi le navigateur par défaut ; il affiche tout de même l'adresse et le code et, si le navigateur ne peut pas être lancé, il le signale et laisse l'adresse à ouvrir manuellement.

4. Interrogez le provider avec les identifiants du rôle. La région de la requête est indépendante de `sso_region` :

   ```sql
   SELECT vpc_id, cidr_block
   FROM aws.ec2.vpcs
   WHERE region = 'ap-southeast-2';
   ```

Une requête exécutée avant la connexion échoue avec `AWS IAM Identity Center sign-in required; run AUTH LOGIN aws INTERACTIVE with the selected SSO profile`, sans démarrer de connexion.

StackQL enregistre la connexion dans le répertoire `aws-sso` sous la racine de l'application ([`--approot`](/command-line-usage/global-flags), par défaut `.stackql` dans le répertoire de travail). Un processus StackQL ultérieur avec la même racine de l'application et la même configuration AWS réutilise la connexion, en renouvelant les identifiants du rôle et en actualisant le jeton Identity Center selon les besoins, jusqu'à ce que le jeton ne puisse plus être actualisé. Conservez la racine de l'application sur un système de fichiers local et privé.

Un autre profil qui référence la même `sso_session` peut être sélectionné dans la même session sans se reconnecter :

```sql
SET "$.auth.aws.aws_profile" = 'another-profile';
```

Un profil qui référence une autre `sso_session` nécessite son propre `AUTH LOGIN`. `AUTH REVOKE aws;` supprime la connexion enregistrée ; la requête suivante renvoie alors l'erreur de connexion requise, et la connexion suivante peut réutiliser la session AWS du navigateur.

## Fédération de charge de travail {#workload-federation}

Un système de CI ou un cluster Kubernetes délivre à la charge de travail un jeton d'identité OpenID Connect. Avec un objet `federation` dans l'entrée `--auth` du provider, StackQL obtient ce jeton et l'échange contre des identifiants de courte durée du cloud cible : un rôle AWS assumé, un jeton d'accès Google Cloud ou un jeton d'accès Microsoft Entra. Aucun `type` n'est nécessaire dans l'entrée. Configurez le cloud pour qu'il fasse confiance à l'émetteur du jeton, en limitant cette confiance au sujet et à l'audience de la charge de travail.

| Champ | Utilisé avec | Description |
|--|--|--|
| `source` | toutes les entrées | Provenance du jeton d'identité : `github`, `gitlab`, `bitbucket`, `kubernetes` ou `keycloak`. |
| `target` | toutes les entrées | `aws`, `gcp` ou `entra`. `aws` ne fonctionne que pour les providers qui signent les appels d'API avec AWS SigV4, et ces providers n'acceptent que `aws`. |
| `audience` | `github` | Obligatoire. L'audience à demander à GitHub, par exemple `sts.amazonaws.com`. |
| `token_env_var` | `gitlab`, `bitbucket` | La variable d'environnement qui contient le jeton. Obligatoire pour `gitlab` ; pour `bitbucket`, la valeur par défaut est `BITBUCKET_STEP_OIDC_TOKEN`. |
| `token_file`, `token_file_env_var` | `kubernetes` | Le fichier de jeton projeté, ou le nom d'une variable d'environnement qui contient son chemin. Le fichier est lu chaque fois qu'un nouvel échange est nécessaire. |
| `issuer_token_url`, `issuer_client_id_env_var`, `issuer_client_secret_env_var`, `issuer_scope` | `keycloak` | Point de terminaison de jeton et identifiants client (par nom de variable d'environnement) pour un octroi d'identifiants client auprès de l'émetteur. |
| `role_arn`, `role_arn_env_var`, `region`, `session_name` | `target` `aws` | Le rôle à assumer (ou la variable qui contient son ARN), la région AWS STS et le nom de la session de rôle (par défaut `omnisdk`). |
| `google_audience`, `google_service_account` | `target` `gcp` | Le nom de ressource complet du fournisseur de pool d'identités de charge de travail (obligatoire) et, en option, un compte de service dont l'identité est empruntée. |
| `exchange_url` | tout `target` | Remplace le point de terminaison d'échange de jetons par défaut. |

<br/>

Pour `target` `entra`, l'entrée du provider nécessite aussi le `client_id` ou le `client_id_env_var` de l'inscription d'application, ainsi que `tenant` ou `tenant_env_var`, sauf si `exchange_url` est défini. Le scope demandé vaut par défaut `https://www.googleapis.com/auth/cloud-platform` pour `gcp` et `https://management.azure.com/.default` pour `entra` ; `scopes` dans l'entrée du provider le remplace.

### GitHub Actions {#github-actions}

Accordez `id-token: write` au job, et configurez le cloud pour qu'il fasse confiance à `https://token.actions.githubusercontent.com` avec un sujet limité à votre dépôt et à votre branche ou à votre environnement de déploiement. StackQL demande le jeton à l'exécuteur. Le job suivant liste les buckets S3 avec un rôle AWS assumé :

```yaml
jobs:
  inventory:
    runs-on: ubuntu-latest
    permissions:
      id-token: write
      contents: read
    env:
      STACKQL_AWS_ROLE_ARN: arn:aws:iam::123456789012:role/stackql-read-only
    steps:
      - uses: stackql/setup-stackql@v2
      - run: |
          stackql exec --output csv --auth='{"aws":{"federation":{
            "source": "github",
            "audience": "sts.amazonaws.com",
            "target": "aws",
            "role_arn_env_var": "STACKQL_AWS_ROLE_ARN",
            "region": "us-east-1"
          }}}' "SELECT name FROM aws.s3.buckets WHERE region = 'us-east-1'"
```

En dehors d'un exécuteur, ou sans `id-token: write`, la requête échoue avant l'envoi de tout appel d'API au cloud.

### GitLab CI {#gitlab-ci}

GitLab écrit le jeton dans la variable nommée sous `id_tokens`, avec l'audience qu'attend le cloud. Pour Microsoft Entra, il s'agit de `api://AzureADTokenExchange`, et l'inscription d'application nécessite un identifiant fédéré pour le projet :

```yaml
inventory:
  id_tokens:
    AZURE_FEDERATION_TOKEN:
      aud: api://AzureADTokenExchange
  script:
    - >
      stackql exec --output csv --auth='{"azure":{
        "client_id_env_var": "AZURE_CLIENT_ID",
        "tenant_env_var": "AZURE_TENANT_ID",
        "federation": {"source": "gitlab", "target": "entra", "token_env_var": "AZURE_FEDERATION_TOKEN"}
      }}' "SELECT name, location FROM azure.resource.resource_groups WHERE subscription_id = '00000000-0000-0000-0000-000000000000'"
```

### Bitbucket Pipelines {#bitbucket-pipelines}

Définissez `oidc: true` sur l'étape, enregistrez l'émetteur et l'audience de l'espace de travail dans AWS IAM et autorisez le sujet de l'étape à assumer le rôle. Bitbucket place le jeton dans `BITBUCKET_STEP_OIDC_TOKEN`, la valeur par défaut pour cette source :

```json
{"aws": {"federation": {"source": "bitbucket", "target": "aws", "role_arn_env_var": "STACKQL_AWS_ROLE_ARN", "region": "us-east-1"}}}
```

### Kubernetes {#kubernetes}

Exécutez StackQL dans un pod doté d'un compte de service dédié, et montez un jeton de compte de service projeté. La politique d'approbation du rôle AWS doit accepter l'émetteur du cluster, l'audience `sts.amazonaws.com` et le sujet `system:serviceaccount:<namespace>:<service-account>`. Le jeton est projeté avec cette audience :

```yaml
volumes:
  - name: federation
    projected:
      sources:
        - serviceAccountToken:
            audience: sts.amazonaws.com
            expirationSeconds: 3600
            path: token
```

Montez le volume sur `/var/run/federation` dans le conteneur StackQL et faites pointer la source vers le fichier :

```json
{"aws": {"federation": {"source": "kubernetes", "token_file": "/var/run/federation/token", "target": "aws", "role_arn_env_var": "STACKQL_AWS_ROLE_ARN", "region": "us-east-1"}}}
```

### Keycloak {#keycloak}

Un émetteur tel que Keycloak peut fournir le jeton au moyen d'un octroi d'identifiants client. Dans le realm, créez un client OpenID Connect avec l'authentification du client et les rôles de compte de service activés, et ajoutez un mappeur d'audience pour que son jeton d'accès porte l'audience à laquelle le cloud fait confiance. Pour Google Cloud, créez un fournisseur de pool d'identités de charge de travail OIDC pour le realm et accordez au principal mappé l'accès aux ressources qu'il lit. Avec l'ID client et le secret dans `KEYCLOAK_CLIENT_ID` et `KEYCLOAK_CLIENT_SECRET` :

```json
{
  "google": {
    "federation": {
      "source": "keycloak",
      "target": "gcp",
      "issuer_token_url": "https://keycloak.example/realms/demo/protocol/openid-connect/token",
      "issuer_client_id_env_var": "KEYCLOAK_CLIENT_ID",
      "issuer_client_secret_env_var": "KEYCLOAK_CLIENT_SECRET",
      "google_audience": "//iam.googleapis.com/projects/123456789/locations/global/workloadIdentityPools/demo/providers/keycloak"
    }
  }
}
```

Une requête telle que `SELECT name FROM google.storage.buckets WHERE project = 'my-project';` s'exécute alors avec le jeton échangé. Ajoutez `google_service_account` pour emprunter l'identité d'un compte de service au lieu d'utiliser directement le principal fédéré.
