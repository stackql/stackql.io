---
title: Anmeldung und Identitätsverbund
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - Authentifizierung
  - oauth
  - aws iam identity center
  - sso
  - Workload-Identitätsverbund
  - github actions oidc
description: "Sich mit AUTH LOGIN interaktiv bei StackQL-Providern anmelden (OAuth-Autorisierungscode, AWS IAM Identity Center) oder Workload-Identitätstokens aus CI und Kubernetes per Workload-Identitätsverbund gegen Cloud-Anmeldedaten austauschen."
image: "/img/stackql-featured-image.png"
---

Siehe auch:  
[[` AUTH `]](/language-spec/auth) [[ Einen Provider verwenden ]](/getting-started/using-a-provider) [[ Provider-Sitzungen ]](/getting-started/provider-sessions)

Die meisten Provider authentifizieren sich über Umgebungsvariablen oder eine Schlüsseldatei, wie unter [Einen Provider verwenden](/getting-started/using-a-provider) beschrieben.  Ab `v1.2.1028` unterstützt StackQL außerdem zwei Authentifizierungsverfahren, die kein langlebiges Secret auf dem Rechner benötigen, auf dem StackQL läuft:

- **Interaktive Anmeldung** für eine Person am Terminal: [`AUTH LOGIN`](/language-spec/auth) führt einen OAuth-2.0-Autorisierungscodeflow für APIs aus, die einem angemeldeten Benutzer Zugriff gewähren, oder eine Geräteanmeldung bei AWS IAM Identity Center (SSO) ohne die AWS CLI.
- **Workload-Identitätsverbund** für CI-Jobs und Kubernetes-Pods: Das Identitätstoken, das die Plattform für den Workload ausstellt, wird gegen kurzlebige Cloud-Anmeldedaten ausgetauscht, wenn eine Anfrage sie benötigt.

Beide werden im Eintrag des Providers im JSON-Objekt von [`--auth`](/command-line-usage/global-flags) konfiguriert.

## OAuth-Anmeldung {#oauth-sign-in}

Verwenden Sie diesen Flow, wenn eine API einem angemeldeten Benutzer Zugriff gewährt.  Registrieren Sie beim Autorisierungsserver der API einen öffentlichen OAuth-Client, aktivieren Sie die Autorisierungscodegewährung mit S256-PKCE, und registrieren Sie genau die Callback-Adresse `http://127.0.0.1:8765/callback`.  Fordern Sie die Scopes an, die die API benötigt, einschließlich jedes Scopes, den der Autorisierungsserver verlangt, bevor er ein Aktualisierungstoken ausstellt.

1. Legen Sie die Endpunkte und die Client-ID in der Umgebung ab:

   ```bash
   export STACKQL_OAUTH_AUTHORIZE_URL='https://issuer.example/authorize'
   export STACKQL_OAUTH_TOKEN_URL='https://issuer.example/token'
   export STACKQL_OAUTH_CLIENT_ID='your-client-id'
   ```

2. Starten Sie StackQL in dem Terminal, in dem Sie sich anmelden werden, und ersetzen Sie dabei `myprovider` durch den installierten Provider und `read` durch die Scopes, die die API benötigt:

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

3. Führen Sie `AUTH LOGIN` aus.  StackQL gibt die zu öffnende Adresse aus und wartet bis zu drei Minuten auf den Callback:

   ```sql
   AUTH LOGIN myprovider INTERACTIVE;
   ```

   ```
   Open this URL to sign in: https://issuer.example/authorize?client_id=your-client-id&code_challenge=...&code_challenge_method=S256&redirect_uri=http%3A%2F%2F127.0.0.1%3A8765%2Fcallback&response_type=code&scope=read&state=...
   ```

   Öffnen Sie sie in einem Browser auf demselben Rechner und melden Sie sich an.  Der Browser zeigt `Callback received. Return to StackQL for the sign-in result.` an, sobald StackQL den Autorisierungscode hat.

4. Führen Sie in derselben Sitzung Abfragen gegen den Provider aus.  StackQL aktualisiert das Zugriffstoken vor einer Abfrage, wenn dies nötig ist.

Eine Abfrage verwendet von Anfang bis Ende ein einziges Zugriffstoken.  Läuft das Token während einer Abfrage ab und lässt es sich nicht aktualisieren, melden Sie sich erneut an und führen Sie die Abfrage erneut aus.  Es gibt keinen Befehl, um eine Aktualisierung zu erzwingen, solange das Token gültig ist; um sich erneut anzumelden, führen Sie `AUTH REVOKE myprovider;` und dann `AUTH LOGIN myprovider INTERACTIVE;` aus (der Autorisierungsserver kann die Sitzung des Browsers wiederverwenden).

| Feld | Beschreibung |
|--|--|
| `type` | `interactive`. |
| `authorization_url`, `authorization_url_env_var` | Der Autorisierungsendpunkt oder der Name einer Umgebungsvariablen, die ihn enthält.  Eines der beiden ist für diesen Flow erforderlich. |
| `token_url`, `token_url_env_var` | Der Token-Endpunkt oder der Name einer Umgebungsvariablen, die ihn enthält. |
| `client_id`, `client_id_env_var` | Die Client-ID oder der Name einer Umgebungsvariablen, die sie enthält. |
| `client_secret_env_var` | Bei einem vertraulichen Client der Name einer Umgebungsvariablen, die sein Secret enthält. |
| `redirect_uri`, `redirect_uri_env_var` | Die Callback-Adresse, Standard `http://127.0.0.1:8765/callback`.  Sie muss `http`, eine Loopback-IP-Adresse (`127.0.0.1` oder `::1`, nicht den Namen `localhost`), einen expliziten Port und einen Pfad verwenden und mit der beim Autorisierungsserver registrierten Adresse übereinstimmen.  Alles andere schlägt mit `OAuth redirect URI must be an HTTP loopback address with an explicit port and callback path` fehl. |
| `scopes`, `scopes_env_var` | Die anzufordernden Scopes oder der Name einer Umgebungsvariablen, die sie enthält. |

<br/>

Die Anmeldung wird von der Sitzung im Arbeitsspeicher gehalten und endet mit dem Prozess.

## AWS IAM Identity Center {#aws-iam-identity-center}

StackQL führt die Geräteanmeldung von IAM Identity Center selbst aus und signiert AWS-Anfragen mit den temporären Anmeldedaten der Rolle des Berechtigungssatzes, die dem angemeldeten Benutzer zugewiesen ist.  Die AWS CLI wird nicht benötigt.  Sie benötigen einen Berechtigungssatz, der die gewünschten Abfragen im Zielkonto erlaubt, zum Beispiel `ec2:DescribeVpcs` für die Abfrage unten.

1. Konfigurieren Sie in `~/.aws/config` oder in der durch `AWS_CONFIG_FILE` benannten Datei ein benanntes Profil mit dem Konto, der Rolle des Berechtigungssatzes, der Portal-URL und der Identity-Center-Region, die Sie von Ihrem AWS-Administrator erhalten:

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

   Das Profil muss auf einen Abschnitt `[sso-session ...]` verweisen.  Ein Profil mit `sso_start_url` im Profil selbst (die alte Inline-Form) schlägt mit `auth: AWS profile "engineering" uses legacy inline SSO; configure sso_session and a matching [sso-session ...] section` fehl.

2. Starten Sie StackQL mit dem in `aws_profile` benannten Profil (ohne diese Angabe wählt `AWS_PROFILE` das Profil).  Werden die AWS-Schlüsselvariablen für diesen Befehl entfernt, kann das Profil die Anmeldedaten liefern; verwenden Sie ein Profil ohne statische Schlüssel in der gemeinsam genutzten Anmeldedaten-Datei und ohne `credential_process`:

   ```bash
   env -u AWS_ACCESS_KEY_ID -u AWS_SECRET_ACCESS_KEY -u AWS_SESSION_TOKEN \
     stackql shell --auth='{"aws":{"type":"aws_identity_center","aws_profile":"engineering"}}'
   ```

3. Melden Sie sich in derselben Shell an:

   ```sql
   AUTH LOGIN aws INTERACTIVE;
   ```

   ```
   Open this URL to sign in: https://device.sso.us-east-1.amazonaws.com/
   Enter code: ABCD-EFGH
   ```

   Öffnen Sie die Adresse, geben Sie den Code ein und bestätigen Sie die Anfrage.  Fügen Sie dem `aws`-Eintrag `"open_browser": true` hinzu, damit StackQL zusätzlich den Standardbrowser öffnet; es gibt Adresse und Code trotzdem aus, und wenn sich der Browser nicht starten lässt, meldet es dies und überlässt es Ihnen, die Adresse von Hand zu öffnen.

4. Fragen Sie mit den Anmeldedaten der Rolle ab.  Die Region der Abfrage ist unabhängig von `sso_region`:

   ```sql
   SELECT vpc_id, cidr_block
   FROM aws.ec2.vpcs
   WHERE region = 'ap-southeast-2';
   ```

Eine Abfrage vor der Anmeldung schlägt mit `AWS IAM Identity Center sign-in required; run AUTH LOGIN aws INTERACTIVE with the selected SSO profile` fehl, ohne eine Anmeldung zu starten.

StackQL speichert die Anmeldung im Verzeichnis `aws-sso` unter der Anwendungswurzel ([`--approot`](/command-line-usage/global-flags), Standard `.stackql` im Arbeitsverzeichnis).  Ein späterer StackQL-Prozess mit derselben Anwendungswurzel und derselben AWS-Konfiguration verwendet die Anmeldung wieder und erneuert dabei bei Bedarf die Anmeldedaten der Rolle und das Identity-Center-Token, bis sich das Token nicht mehr aktualisieren lässt.  Legen Sie die Anwendungswurzel auf ein privates, lokales Dateisystem.

Ein anderes Profil, das auf dieselbe `sso_session` verweist, kann in derselben Sitzung ohne erneute Anmeldung ausgewählt werden:

```sql
SET "$.auth.aws.aws_profile" = 'another-profile';
```

Ein Profil, das auf eine andere `sso_session` verweist, benötigt ein eigenes `AUTH LOGIN`.  `AUTH REVOKE aws;` löscht die gespeicherte Anmeldung; die nächste Abfrage gibt dann den Fehler zur erforderlichen Anmeldung zurück, und die nächste Anmeldung kann die AWS-Sitzung des Browsers wiederverwenden.

## Workload-Identitätsverbund {#workload-federation}

Ein CI-System oder Kubernetes-Cluster stellt dem Workload ein OpenID-Connect-Identitätstoken aus.  Mit einem `federation`-Objekt im `--auth`-Eintrag des Providers bezieht StackQL dieses Token und tauscht es gegen kurzlebige Anmeldedaten der Ziel-Cloud aus: eine übernommene AWS-Rolle, ein Google-Cloud-Zugriffstoken oder ein Microsoft-Entra-Zugriffstoken.  Im Eintrag ist kein `type` erforderlich.  Konfigurieren Sie die Cloud so, dass sie dem Issuer des Tokens vertraut, beschränkt auf Subject und Audience des Workloads.

| Feld | Verwendet mit | Beschreibung |
|--|--|--|
| `source` | jedem Eintrag | Woher das Identitätstoken stammt: `github`, `gitlab`, `bitbucket`, `kubernetes` oder `keycloak`. |
| `target` | jedem Eintrag | `aws`, `gcp` oder `entra`.  `aws` funktioniert nur für Provider, die Anfragen mit AWS SigV4 signieren, und diese Provider akzeptieren nur `aws`. |
| `audience` | `github` | Erforderlich.  Die bei GitHub anzufordernde Audience, zum Beispiel `sts.amazonaws.com`. |
| `token_env_var` | `gitlab`, `bitbucket` | Die Umgebungsvariable, die das Token enthält.  Erforderlich für `gitlab`; für `bitbucket` ist der Standard `BITBUCKET_STEP_OIDC_TOKEN`. |
| `token_file`, `token_file_env_var` | `kubernetes` | Die projizierte Token-Datei oder der Name einer Umgebungsvariablen, die ihren Pfad enthält.  Die Datei wird jedes Mal gelesen, wenn ein neuer Austausch nötig ist. |
| `issuer_token_url`, `issuer_client_id_env_var`, `issuer_client_secret_env_var`, `issuer_scope` | `keycloak` | Token-Endpunkt und Client-Anmeldedaten (als Namen von Umgebungsvariablen) für eine Gewährung von Client-Anmeldedaten beim Issuer. |
| `role_arn`, `role_arn_env_var`, `region`, `session_name` | `target` `aws` | Die zu übernehmende Rolle (oder die Variable mit ihrem ARN), die Region von AWS STS und der Rollensitzungsname (Standard `omnisdk`). |
| `google_audience`, `google_service_account` | `target` `gcp` | Der vollständige Ressourcenname des Workload-Identity-Pool-Anbieters (erforderlich) und optional ein Dienstkonto, dessen Identität übernommen werden soll. |
| `exchange_url` | jedem `target` | Ersetzt den Standard-Endpunkt für den Token-Austausch. |

<br/>

Für `target` `entra` benötigt der Provider-Eintrag außerdem die `client_id` oder `client_id_env_var` der App-Registrierung sowie `tenant` oder `tenant_env_var`, sofern `exchange_url` nicht gesetzt ist.  Der angeforderte Scope ist standardmäßig `https://www.googleapis.com/auth/cloud-platform` für `gcp` und `https://management.azure.com/.default` für `entra`; `scopes` im Provider-Eintrag ersetzt ihn.

### GitHub Actions {#github-actions}

Geben Sie dem Job `id-token: write`, und konfigurieren Sie die Cloud so, dass sie `https://token.actions.githubusercontent.com` vertraut, mit einem Subject, das auf Ihr Repository und Ihren Branch oder Ihre Deployment-Umgebung beschränkt ist.  StackQL fordert das Token beim Runner an.  Dieser Job listet S3-Buckets mit einer übernommenen AWS-Rolle auf:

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

Außerhalb eines Runners oder ohne `id-token: write` schlägt die Abfrage fehl, bevor eine Anfrage an die Cloud gesendet wird.

### GitLab CI {#gitlab-ci}

GitLab schreibt das Token in die unter `id_tokens` benannte Variable, mit der Audience, die die Cloud erwartet.  Für Microsoft Entra ist das `api://AzureADTokenExchange`, und die App-Registrierung benötigt Verbund-Anmeldedaten für das Projekt:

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

Setzen Sie `oidc: true` für den Schritt, registrieren Sie Issuer und Audience des Workspace in AWS IAM, und erlauben Sie dem Subject des Schritts, die Rolle zu übernehmen.  Bitbucket legt das Token in `BITBUCKET_STEP_OIDC_TOKEN` ab, dem Standard für diese Quelle:

```json
{"aws": {"federation": {"source": "bitbucket", "target": "aws", "role_arn_env_var": "STACKQL_AWS_ROLE_ARN", "region": "us-east-1"}}}
```

### Kubernetes {#kubernetes}

Führen Sie StackQL in einem Pod mit einem eigenen Dienstkonto aus, und mounten Sie ein projiziertes Dienstkonto-Token.  Die Vertrauensrichtlinie der AWS-Rolle muss den Issuer des Clusters, die Audience `sts.amazonaws.com` und das Subject `system:serviceaccount:<namespace>:<service-account>` akzeptieren.  Das Token wird mit dieser Audience projiziert:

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

Mounten Sie das Volume unter `/var/run/federation` im StackQL-Container, und verweisen Sie in der Quelle auf die Datei:

```json
{"aws": {"federation": {"source": "kubernetes", "token_file": "/var/run/federation/token", "target": "aws", "role_arn_env_var": "STACKQL_AWS_ROLE_ARN", "region": "us-east-1"}}}
```

### Keycloak {#keycloak}

Ein Issuer wie Keycloak kann das Token über eine Gewährung von Client-Anmeldedaten liefern.  Erstellen Sie im Realm einen OpenID-Connect-Client mit aktivierter Client-Authentifizierung und aktivierten Dienstkontorollen, und fügen Sie einen Audience-Mapper hinzu, damit sein Zugriffstoken die Audience trägt, der die Cloud vertraut.  Erstellen Sie für Google Cloud einen OIDC-Workload-Identity-Pool-Anbieter für den Realm, und gewähren Sie dem zugeordneten Principal Zugriff auf die Ressourcen, die er liest.  Mit Client-ID und Secret in `KEYCLOAK_CLIENT_ID` und `KEYCLOAK_CLIENT_SECRET`:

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

Eine Abfrage wie `SELECT name FROM google.storage.buckets WHERE project = 'my-project';` läuft dann mit dem ausgetauschten Token.  Fügen Sie `google_service_account` hinzu, um die Identität eines Dienstkontos zu übernehmen, statt den Principal aus dem Identitätsverbund direkt zu verwenden.
