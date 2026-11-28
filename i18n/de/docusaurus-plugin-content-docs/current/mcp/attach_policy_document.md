---
title: attach_policy_document
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - mcp
  - attach_policy_document
  - Datei-Uploads
  - model context protocol
description: MCP-Tool, das ein Richtlinien- oder Compliance-Dokument inline entgegennimmt und als schreibgeschützte MCP-Ressource bereitstellt, veröffentlicht bei aktivierter Files-Erweiterung
image: "/img/stackql-featured-image.png"
---

Nimmt ein Richtlinien- oder Compliance-Dokument als Text entgegen, etwa eine OPA/Rego-Richtlinie, einen Compliance-Kontrollkatalog oder ein anderes GRC-Dokument, und stellt es schreibgeschützt als MCP-Ressource `stackql://policies/<id>` bereit, sodass ein Agent es wieder lesen kann, während er die Live-Infrastruktur dagegen prüft.  Das Dokument wird nur im Serverspeicher gehalten.  Verfügbar in StackQL-Releases ab `v1.1.975`.

Das Tool wird nur veröffentlicht, wenn der Server mit aktivierter [Files-Erweiterung](/command-line-usage/mcp#file-uploads) läuft (`server.extensions.files.enabled: true`).

Siehe auch:
[[ MCP-Übersicht ]](/command-line-usage/mcp) [[ MCP-Erweiterungen ]](/command-line-usage/mcp#mcp-extensions) [[ `run_select_query` ]](/mcp/run_select_query)

* * *

## Eingaben {#inputs}

| Argument | Erforderlich | Beschreibung |
|--|--|--|
|`document`|Ja|Die Datei als MCP-`FileInput` mit ihren Bytes inline: `id`, `mimeType` und `size` sind erforderlich, `data` trägt den Inhalt Base64-kodiert (RFC 4648, Standardalphabet, mit Padding), und `name` und `digest` (`{"algorithm": "sha-256", "value": "<base64url, unpadded>"}`) sind optional.|
|`label`|Nein|Ein Name für das Dokument.|

<br/>

Akzeptiert werden Dateien vom Typ `.rego`, `.yaml`, `.yml`, `.json`, `.md`, `.txt` und `.csv` mit einem Text-Medientyp (`text/*`, `application/json`, `application/yaml` oder `application/octet-stream`, anhand des Inhalts beurteilt).  Ein Dokument muss nicht leerer UTF-8-Text sein, der nicht größer als `server.extensions.files.max_inline_bytes` ist (standardmäßig 1 MiB, höchstens 2 MiB).  Fehlendes `data`, ungültiges Base64, eine `size`, die nicht zu den dekodierten Bytes passt, eine Datei über dem Limit, ein falscher Digest, binärer Inhalt oder eine leere Datei ergeben einen Tool-Fehler, und es wird nichts gespeichert.

* * *

## Ausgabe {#output}

| Renderer | Struktur |
|--|--|
| Text + Ressourcenlink | Eine einzeilige Zusammenfassung und ein `resource_link` auf `stackql://policies/<id>`, wobei `<id>` vom Server erzeugt wird |

<br/>

Lesen Sie das Dokument mit `resources/read` auf dem zurückgegebenen URI wieder aus.  Gespeicherte Dokumente überstehen keinen Neustart, und ab mehr als 100 Dokumenten wird das älteste verworfen.

* * *

## Freigabe {#gating}

In jedem Servermodus erlaubt.  Das Tool berührt keine Cloud-Ressource und schreibt nur in den Serverspeicher, daher wird es wie ein Lesezugriff klassifiziert.  Der Audit-Datensatz behält Name, Medientyp, Größe und Digest des Dokuments, nie seinen Inhalt.
