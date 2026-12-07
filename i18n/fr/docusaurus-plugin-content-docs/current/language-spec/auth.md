---
title: AUTH
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - auth login
  - auth revoke
  - oauth
  - aws iam identity center
  - sso
description: "AUTH dans StackQL : se connecter à un provider pour la session en cours avec AUTH LOGIN ... INTERACTIVE, et mettre fin à la connexion avec AUTH REVOKE."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

Se connecte à un provider pour la session en cours, ou met fin à une connexion. La connexion interactive est disponible à partir de StackQL `v1.2.1025`.

Voir aussi :  
[[ Connexion et fédération ]](/getting-started/sign-in-and-federation) [[ Utiliser un provider ]](/getting-started/using-a-provider) [[` SET `]](/language-spec/set)

* * *

## Syntaxe {#syntax}

*authStatement::=*

<RailroadDiagram
type="auth"
/>

&nbsp;  
&nbsp;  

```sql
AUTH LOGIN <provider> [ INTERACTIVE ];
AUTH REVOKE <provider>;
```

__*provider*__  
Le nom du provider tel qu'il est utilisé dans les requêtes, par exemple `aws`. Obligatoire.

__*INTERACTIVE*__  
Démarre le flux de connexion que configure l'entrée [`--auth`](/command-line-usage/global-flags) du provider, affiche sur le flux de diagnostic l'adresse à ouvrir (et, pour un flux d'appareil, le code à saisir), puis attend la fin de la connexion :

| Entrée `--auth` du provider | Flux |
|--|--|
| `"type": "interactive"` avec une URL d'autorisation | Code d'autorisation OAuth 2.0 avec PKCE, finalisé par un rappel vers une adresse de bouclage sur la machine locale. Consultez [Connexion OAuth](/getting-started/sign-in-and-federation#oauth-sign-in). |
| `"type": "aws_identity_center"` | Autorisation d'appareil AWS IAM Identity Center, finalisée dans n'importe quel navigateur. Consultez [AWS IAM Identity Center](/getting-started/sign-in-and-federation#aws-iam-identity-center). |

<br/>

`AUTH LOGIN <provider> INTERACTIVE` pour un provider sans entrée de ce type échoue avec `auth: unknown type "interactive"`. Sans `INTERACTIVE`, `AUTH LOGIN <provider>` démarre tout de même la connexion par appareil pour une entrée `aws_identity_center` ; pour une entrée OAuth ou pour des identifiants à base de clés, l'instruction ne démarre aucune connexion et vérifie seulement que les identifiants configurés du provider peuvent être chargés.

`AUTH REVOKE <provider>` met fin à une connexion OAuth détenue par la session et, pour AWS IAM Identity Center, supprime la connexion enregistrée : la requête suivante nécessite donc un nouvel `AUTH LOGIN`. Les identifiants issus de variables d'environnement ou de fichiers de clés ne sont pas révoqués : pour un compte de service, l'instruction échoue avec `service account credentials cannot be revoked through AUTH REVOKE`.

Les deux instructions s'exécutent dans le shell interactif et dans `stackql exec`. La connexion appartient à la session : une connexion OAuth dure jusqu'à la fin du processus, et une connexion AWS IAM Identity Center est aussi enregistrée sous la racine de l'application pour les processus ultérieurs. Lorsque la [gestion des accès](/command-line-usage/access-management) est activée, `AUTH LOGIN` et `AUTH REVOKE` sont refusés ; provisionnez plutôt les identifiants des providers par la configuration de l'hôte.

* * *

## Exemples {#examples}

### Se connecter à AWS IAM Identity Center {#sign-in-to-aws-iam-identity-center}

Le shell est démarré avec une entrée `aws_identity_center` qui nomme un profil AWS utilisant une `sso_session`. `AUTH LOGIN` affiche une adresse et un code de vérification ; après approbation dans un navigateur, les requêtes du même shell sont signées avec les identifiants temporaires du rôle :

```bash
env -u AWS_ACCESS_KEY_ID -u AWS_SECRET_ACCESS_KEY -u AWS_SESSION_TOKEN \
  stackql shell --auth='{"aws":{"type":"aws_identity_center","aws_profile":"engineering"}}'
```

```sql
AUTH LOGIN aws INTERACTIVE;

SELECT vpc_id, cidr_block
FROM aws.ec2.vpcs
WHERE region = 'ap-southeast-2';
```

Une requête exécutée avant la connexion échoue avec `AWS IAM Identity Center sign-in required; run AUTH LOGIN aws INTERACTIVE with the selected SSO profile`.

### Mettre fin à une connexion {#end-a-sign-in}

Après `AUTH REVOKE`, la connexion AWS enregistrée n'existe plus : une requête ultérieure échoue donc avec l'erreur de connexion requise jusqu'à ce que `AUTH LOGIN` soit exécuté de nouveau :

```sql
AUTH REVOKE aws;
```
