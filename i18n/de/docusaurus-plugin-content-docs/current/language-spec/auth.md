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
description: "AUTH in StackQL: sich mit AUTH LOGIN ... INTERACTIVE für die aktuelle Sitzung bei einem Provider anmelden und die Anmeldung mit AUTH REVOKE beenden."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

Meldet sich für die aktuelle Sitzung bei einem Provider an oder beendet eine Anmeldung.  Die interaktive Anmeldung ist in StackQL-Releases ab `v1.2.1025` verfügbar.

Siehe auch:  
[[ Anmeldung und Identitätsverbund ]](/getting-started/sign-in-and-federation) [[ Einen Provider verwenden ]](/getting-started/using-a-provider) [[` SET `]](/language-spec/set)

* * *

## Syntax {#syntax}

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
Der Provider-Name, wie er in Abfragen verwendet wird, zum Beispiel `aws`.  Erforderlich.

__*INTERACTIVE*__  
Startet den Anmeldeflow, den der Eintrag des Providers in [`--auth`](/command-line-usage/global-flags) konfiguriert, gibt die zu öffnende Adresse (und bei einem Geräteflow den einzugebenden Code) in der Diagnoseausgabe aus und wartet, bis die Anmeldung abgeschlossen ist:

| `--auth`-Eintrag für den Provider | Flow |
|--|--|
| `"type": "interactive"` mit einer Autorisierungs-URL | OAuth-2.0-Autorisierungscode mit PKCE, abgeschlossen durch einen Callback an eine Loopback-Adresse auf dem lokalen Rechner.  Siehe [OAuth-Anmeldung](/getting-started/sign-in-and-federation#oauth-sign-in). |
| `"type": "aws_identity_center"` | Geräteautorisierung von AWS IAM Identity Center, abgeschlossen in einem beliebigen Browser.  Siehe [AWS IAM Identity Center](/getting-started/sign-in-and-federation#aws-iam-identity-center). |

<br/>

`AUTH LOGIN <provider> INTERACTIVE` schlägt für einen Provider ohne einen solchen Eintrag mit `auth: unknown type "interactive"` fehl.  Ohne `INTERACTIVE` startet `AUTH LOGIN <provider>` für einen `aws_identity_center`-Eintrag trotzdem die Geräteanmeldung; für einen OAuth-Eintrag oder für schlüsselbasierte Anmeldedaten startet es keine Anmeldung und prüft nur, ob die konfigurierten Anmeldedaten des Providers geladen werden können.

`AUTH REVOKE <provider>` beendet eine von der Sitzung gehaltene OAuth-Anmeldung und löscht bei AWS IAM Identity Center die gespeicherte Anmeldung, sodass die nächste Abfrage ein neues `AUTH LOGIN` benötigt.  Anmeldedaten aus Umgebungsvariablen oder Schlüsseldateien werden nicht widerrufen: Für ein Dienstkonto schlägt die Anweisung mit `service account credentials cannot be revoked through AUTH REVOKE` fehl.

Beide Anweisungen laufen in der interaktiven Shell und in `stackql exec`.  Die Anmeldung gehört zur Sitzung: Eine OAuth-Anmeldung besteht, bis der Prozess endet, und eine Anmeldung bei AWS IAM Identity Center wird zusätzlich unter der Anwendungswurzel für spätere Prozesse gespeichert.  Bei aktivierter [Zugriffsverwaltung](/command-line-usage/access-management) werden `AUTH LOGIN` und `AUTH REVOKE` abgelehnt; stellen Sie Provider-Anmeldedaten stattdessen über die Host-Konfiguration bereit.

* * *

## Beispiele {#examples}

### Bei AWS IAM Identity Center anmelden {#sign-in-to-aws-iam-identity-center}

Die Shell wird mit einem `aws_identity_center`-Eintrag gestartet, der ein AWS-Profil nennt, das eine `sso_session` verwendet.  `AUTH LOGIN` gibt eine Verifizierungsadresse und einen Code aus; nach der Bestätigung in einem Browser werden Abfragen in derselben Shell mit den temporären Anmeldedaten der Rolle signiert:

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

Eine Abfrage vor der Anmeldung schlägt mit `AWS IAM Identity Center sign-in required; run AUTH LOGIN aws INTERACTIVE with the selected SSO profile` fehl.

### Eine Anmeldung beenden {#end-a-sign-in}

Nach `AUTH REVOKE` ist die gespeicherte AWS-Anmeldung entfernt, sodass eine spätere Abfrage mit dem Fehler zur erforderlichen Anmeldung fehlschlägt, bis `AUTH LOGIN` erneut ausgeführt wird:

```sql
AUTH REVOKE aws;
```
