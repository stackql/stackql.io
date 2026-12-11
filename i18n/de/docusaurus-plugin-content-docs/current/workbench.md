---
title: StackQL Workbench
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - stackql workbench
  - desktop-app
  - abfrage-editor
  - sql-ide
  - chat
  - ki-agenten
  - mcp
  - github copilot
description: StackQL Workbench ist eine Desktop-App für Windows und macOS mit Chat-Oberfläche, Provider-Explorer, Abfrage-Editor, Query Library und Aktivitätsprotokoll.
image: "/img/workbench/workbench-chat-chart.png"
slug: /workbench
---

StackQL Workbench ist eine Desktop-App für Windows und macOS, die mit der auf demselben Rechner installierten `stackql`-Engine arbeitet. Sie bietet zwei Arten, mit Providern zu arbeiten: eine Chat-Oberfläche, in der ein Modell StackQL-Anweisungen unter den Sicherheitskontrollen der Engine schreibt und ausführt, und einen Abfrage-Editor mit einem Provider-Explorer für Anweisungen, die Sie selbst schreiben. Beide zeigen jede Anweisung als SQL an und zeichnen sie in einem Aktivitätsprotokoll auf.

Workbench wird von den StackQL-Installern für Windows (MSI) und macOS (PKG) neben der `stackql`-Binärdatei installiert. Der Quellcode befindet sich in [stackql/stackql-workbench](https://github.com/stackql/stackql-workbench) auf GitHub (MIT-Lizenz).

## Installation {#installing}

Workbench hat keinen eigenen Installer. Installieren Sie StackQL mit dem MSI oder dem PKG von der [Installationsseite](/installing-stackql), und Workbench wird mit installiert.

| Plattform | Installer | Was Workbench benötigt |
|---|---|---|
| Windows x64 und arm64 | `stackql_windows_amd64.msi` oder `stackql_windows_arm64.msi`, die `stackql-workbench.exe` neben `stackql.exe` installieren, mit Verknüpfungen **StackQL Workbench** im Startmenü und auf dem Desktop. Das Chocolatey-Paket installiert dasselbe MSI. | Die Microsoft Edge WebView2-Runtime, die Teil von Windows 11 ist und sich auf den meisten Windows-10-Rechnern befindet. Wo sie fehlt, meldet Workbench das beim Start, mit einem Link zur Installationsanleitung von Microsoft. |
| macOS, Apple Silicon und Intel | `stackql_darwin_multiarch.pkg`, das `StackQL Workbench.app` nach `/Applications` und `stackql` nach `/usr/local/bin` installiert | macOS 13 oder neuer. Unter einem älteren macOS installiert das PKG nur `stackql`. |

Die ZIP-Archive, Homebrew, das PowerShell-Installationsskript und die Linux-Pakete installieren nur `stackql`. Die Installer enthalten Workbench ab StackQL [v1.1.959](https://github.com/stackql/stackql/releases/tag/v1.1.959). [v1.2.1028](https://github.com/stackql/stackql/releases/tag/v1.2.1028) liefert Workbench 0.2.0 aus.

Workbench verwendet die Engine, mit der die App installiert wurde: `stackql.exe` im selben Ordner unter Windows, `/usr/local/bin/stackql` unter macOS. Ein unter **Settings** festgelegter Pfad ersetzt sie. Die Umgebungsvariable `STACKQL_BIN` wird von einer installierten App nicht verwendet, und die Statusleiste weist darauf hin, wenn sie gesetzt ist.

## Das Fenster {#the-window}

Workbench startet im Chat. Das Seitenmenü wechselt zwischen **Chat**, **Explorer**, **Library** und **Activity** und öffnet **Settings**. Die Menüleiste (**File**, **Edit**, **View**, **Query**, **Providers**, **Help**) wiederholt diese Einträge, und **View** legt das Design fest: hell, dunkel oder die Systemeinstellung.

Die Statusleiste zeigt den Zustand der Engine, ihre Version und die Adresse ihres Postgres-Wire-Listeners auf `127.0.0.1`. Ein Klick auf die Adresse kopiert eine Verbindungszeichenfolge, `postgres://stackql@127.0.0.1:<port>/stackql?sslmode=disable`, die jeder Postgres-Client auf demselben Rechner verwenden kann, solange Workbench läuft. Ein Klick auf den Zustand zeigt die Binärdatei der Engine, ihren Datenordner und eine Schaltfläche **Restart**.

Workbench erreicht die Engine über zwei getrennte Kanäle. Der Explorer und der Abfrage-Editor senden Anweisungen über das Postgres-Wire-Protokoll auf `127.0.0.1` an [`stackql srv`](/command-line-usage/srv). Der Chat läuft über den [MCP-Server](/command-line-usage/mcp) der Engine, `stackql mcp`, über stdio. Workbench startet und beendet beide Prozesse selbst; keiner von beiden läuft nach dem Beenden der App weiter.

## Chat {#chat}

Stellen Sie eine Frage zu Ihren Providern in natürlicher Sprache. Der Assistent ermittelt, was die Provider bereitstellen, schreibt StackQL-Anweisungen, führt sie über die [MCP-Tools](/mcp) der Engine aus und antwortet dann.

![Eine Chat-Runde in StackQL Workbench, beantwortet mit einem Balkendiagramm](/img/workbench/workbench-chat-chart.png)

Neben ihrer Antwort kann eine Runde Folgendes anzeigen:

- **Schritte**: was der Assistent auf dem Weg getan hat, jeder Tool-Aufruf mit seinem SQL oder seinen Argumenten, seiner Zeilenanzahl und seiner Dauer. Die Liste ist geöffnet, solange die Runde läuft, und klappt zu, wenn sie endet. Ihre Kopfzeile zeigt den Token-Verbrauch der Runde, wie ihn der Modellanbieter gemeldet hat: Eingabe-Tokens, wie viele davon aus dem Prompt-Cache gelesen wurden, und Ausgabe-Tokens.
- **Ergebnismenge**: die Zeilen, auf denen die Antwort beruht, als Tabelle. Klicken Sie auf eine Spalte, um danach zu sortieren. Die Steuerelemente auf der Karte zeigen die Anweisung an, laden die Zeilen als CSV herunter oder öffnen sie im Ergebnisraster des Explorers.
- **Diagramme**: Bitten Sie um ein Diagramm, einen Plot oder einen Trend, und der Assistent zeichnet eines aus dem Ergebnis: ein Balken-, Linien-, Flächen-, Kreis- oder Streudiagramm. **Chart** und **Table** wechseln zwischen den beiden Ansichten derselben Zeilen.

![Die geöffneten Schritte einer Chat-Runde mit dem SQL, das der Assistent ausgeführt hat, und der Ergebnistabelle](/img/workbench/workbench-chat-steps.png)

Die Chips über einer Runde zeigen das Backend und das Modell, die sie verwendet hat, den Sicherheitsmodus und bei einem delegierten Agenten die Tools, die er erhalten hat. Eine Anweisung, die auf dem Weg zu einer Antwort fehlschlägt, wird in der Unterhaltung nicht aufgeführt: Der Assistent korrigiert sie und macht weiter, und der Fehler wird in das Log der App geschrieben (**Help -> Show Log File**). Die Ansicht [Aktivität](#activity) listet jede Anweisung auf, die der Assistent ausgeführt hat, ob fehlgeschlagen oder nicht. Unter einer leeren Unterhaltung schlägt Workbench Fragen aus Einträgen der [Query Library](#query-library) für die Provider vor, die Sie installiert haben.

### Modell-Backends {#model-backends}

Der Chat benötigt ein Modell-Backend. Der Explorer, der Abfrage-Editor, die Query Library und das Aktivitätsprotokoll funktionieren ohne. Wenn Sie zum ersten Mal eine Nachricht senden, ohne dass ein Backend festgelegt ist, öffnen sich die Einstellungen für das Modell-Backend (**File -> Model Backend...**).

| Backend | Anmeldung | Hinweise |
|---|---|---|
| GitHub Copilot | Die Anmeldung, die die GitHub Copilot CLI auf diesem Rechner bereits hat. Installieren Sie die CLI und führen Sie einmal `copilot login` aus. Workbench sieht die Anmeldung nie. | Anfragen werden auf Ihren Copilot-Plan angerechnet. **List models** zeigt jedes Modell mit den Kosten einer Anfrage. Die CLI erhält die Tools der Engine und sonst nichts: keine Shell und keinen Dateizugriff. |
| Gemini | API-Schlüssel | **List models** liest die Modelle, die der Schlüssel verwenden kann. |
| Anthropic | API-Schlüssel | Wie oben. |
| OpenAI-compatible | API-Schlüssel oder keiner bei einem lokalen Server | Umfasst OpenAI und lokale Inferenzserver, die die Chat Completions API implementieren. Legen Sie die Basis-URL des Servers fest. |

API-Schlüssel werden im Anmeldedatenspeicher des Betriebssystems gespeichert (Windows-Anmeldeinformationsverwaltung, macOS-Schlüsselbund), einer pro Backend, und werden nie in die Einstellungsdatei geschrieben oder in der App angezeigt. Mit einem Backend mit API-Schlüssel laufen unabhängige Abfragen, die das Modell in einem Schritt anfordert, gleichzeitig.

Das Backend GitHub Copilot hat eine experimentelle Einstellung, standardmäßig ausgeschaltet, mit der der Agent die Teile einer Anfrage, die sich über mehrere Provider, Services oder Ressourcen erstreckt, an Subagenten übergeben kann. Ein Subagent erhält dieselben Tools der Engine und denselben Sicherheitsmodus und sonst nichts.

![Der Abschnitt für das Modell-Backend in den Einstellungen von StackQL Workbench](/img/workbench/workbench-settings-model-backend.png)

### Sicherheitsmodi und Genehmigungen {#safety-modes-and-approvals}

Der Sicherheitsmodus wird neben dem Nachrichtenfeld gewählt und an den MCP-Server der Engine als [Servermodus](/command-line-usage/mcp#server-modes) übergeben. Die Engine klassifiziert jede Anweisung und setzt den Modus durch; Workbench führt keinen eigenen Klassifikator aus.

| Modus | `SELECT` und Metadaten | `INSERT`, `UPDATE`, `REPLACE` | `DELETE` | `EXEC` |
|---|---|---|---|---|
| Read only | ausgeführt | abgelehnt | abgelehnt | abgelehnt |
| Safe (Standard) | ausgeführt | Genehmigung erforderlich | Genehmigung erforderlich | Genehmigung erforderlich |
| Delete safe | ausgeführt | ausgeführt | Genehmigung erforderlich | Genehmigung erforderlich |
| Full access | ausgeführt | ausgeführt | ausgeführt | ausgeführt |

Mit einem Backend mit API-Schlüssel erscheint eine Anweisung, die eine Genehmigung erfordert, als Genehmigungskarte an dem Schritt, der sie vorgeschlagen hat, mit dem exakten SQL, und wird nur ausgeführt, wenn Sie sie genehmigen. Die GitHub Copilot CLI gibt die Genehmigungsanfrage der Engine nicht weiter, daher lehnt die Engine mit diesem Backend eine Anweisung, die eine Genehmigung erfordert, ab, statt nachzufragen. Anweisungen, die keine Genehmigung erfordern, werden weiterhin ausgeführt.

## Explorer und Abfrage-Editor {#explorer-and-query-editor}

Die Ansicht **Explorer** enthält den Provider-Baum, den Abfrage-Editor und das Ergebnisraster.

![Der Explorer von StackQL Workbench mit aufgeklapptem Provider github, einer Abfrage im Editor und ihren Ergebnissen](/img/workbench/workbench-explorer.png)

Der Baum listet die installierten Provider auf und unter jedem seine Services, Ressourcen, Felder und Methoden. Eine Methode zeigt ihr SQL-Verb (`SELECT`, `INSERT`, `UPDATE`, `DELETE`, `EXEC`) und ihre **Inputs**, wobei die erforderlichen markiert sind, sowie ihre **Outputs**. Der Baum wird beim Aufklappen mit `SHOW`- und `DESCRIBE`-Anweisungen aus der Engine gelesen. Ein Provider, für den es in der Registry eine neuere Version gibt, trägt die Markierung **UPDATE**. Im Explorer können Sie außerdem:

- einen Provider aus der Registry hinzufügen (**Providers -> Add from Registry...**) oder einen über sein Kontextmenü aktualisieren
- mit **Go to Resource** (Ctrl+P) über den Namen zu einer Ressource springen oder den Baum filtern
- eine Anweisung über das Kontextmenü einer Ressource (**Generate SELECT**) oder einer Methode (**Generate SELECT statement**, **Generate INSERT statement** usw.) erzeugen. Sie öffnet sich als Vorlage in einem neuen Editor-Tab, mit `<name>`, wo ein Wert benötigt wird, und wird nicht ausgeführt
- `DESCRIBE EXTENDED` für eine Ressource ausführen, einen Feldnamen in den Editor einfügen oder einen qualifizierten Namen kopieren

Der Editor hat Tabs, SQL-Syntaxhervorhebung und eine Vervollständigung von Provider-, Service-, Ressourcen- und Feldnamen aus dem, was der Explorer geladen hat. **Run** (Ctrl+Enter) führt die Anweisungen des Editors nacheinander aus; Ctrl+Shift+Enter führt die Auswahl oder die Anweisung unter dem Cursor aus. Der Anweisungsverlauf listet auf, was Sie ausgeführt haben, die neueste Anweisung zuerst, und öffnet eine Anweisung in einem neuen Tab. **Copy as CLI** kopiert einen `stackql exec`-Befehl für die Anweisung, für PowerShell unter Windows und eine POSIX-Shell unter macOS.

Klicken Sie im Ergebnisraster auf eine Spalte, um danach zu sortieren. Verschachtelte JSON-Werte öffnen sich in einem Zellenbetrachter mit formatierter Darstellung und Kopierfunktion. Ein Ergebnis kann als CSV oder JSON exportiert oder als Markdown-Tabelle kopiert werden. **Messages** zeigt die Hinweise der Engine zur Anweisung; dort erscheint auch der Grund eines Providers für ein leeres Ergebnis. Die Engine kann eine laufende Anweisung nicht abbrechen, daher bietet eine lange Abfrage **Stop waiting** an, und die Anweisung kann in der Engine trotzdem noch abgeschlossen werden.

## Query Library {#query-library}

Die Ansicht **Library** listet die Einträge der [StackQL Query Library](pathname:///docs/query-library/) nach Anwendungsfall gruppiert auf, mit einer Suche und einer Option, nur Einträge anzuzeigen, deren Provider installiert sind. Ein Eintrag zeigt seine Beschreibung, seine Provider, die auszufüllenden Werte sowie seine Abfrage und deren Varianten. **Open in editor** öffnet die Anweisung in einem neuen Editor-Tab, mit `{{name}}`, wo ein Wert hingehört. Nichts wird ausgefüllt oder ausgeführt.

![Die Query Library von StackQL Workbench mit einem geöffneten Eintrag](/img/workbench/workbench-library.png)

Die Query Library wird aus ihrem Repository abgerufen und zwischengespeichert; ist dieses nicht erreichbar, wird die zwischengespeicherte Kopie angezeigt und als solche gekennzeichnet.

## Aktivität {#activity}

Die Ansicht **Activity** listet jede aus dem Editor ausgeführte Anweisung und jeden Tool-Aufruf des Assistenten auf, die neuesten zuerst, mit der Uhrzeit, wer sie ausgeführt hat (**You** oder **Agent**), dem Sicherheitsmodus, der Anweisung, der Dauer, der Zeilenanzahl und dem Ausgang (ausgeführt, fehlgeschlagen, abgelehnt, genehmigt, nicht genehmigt oder Warten beendet). Sie lässt sich danach filtern, wer eine Anweisung ausgeführt hat, und nach Ausgang, und die angezeigte Liste kann als JSONL gespeichert werden.

![Das Aktivitätsprotokoll von StackQL Workbench](/img/workbench/workbench-activity.png)

Die Einträge des Assistenten stammen aus dem [Audit-Log](/command-line-usage/mcp#audit-log) des MCP-Servers der Engine, daher ist der Ausgang die eigene Entscheidung der Engine. Das Audit-Log enthält keine Zeilenanzahl, daher zeigen die Zeilen des Agenten keine an.

## Anmeldedaten {#credentials}

Die Anmeldedaten der Provider sind die Umgebungsvariablen, die die Engine liest, wie beim Befehl `stackql`. Welche Variablen ein Provider benötigt, finden Sie in seiner Dokumentation. Workbench zeigt an, welche Variablen gesetzt sind, und zeigt nie ihre Werte.

- **Windows**: Die Engine erhält die Variablen Ihres Benutzerkontos und des Rechners. Eine Variable, die gesetzt wird, während Workbench geöffnet ist, mit `setx` oder in den Systemeinstellungen, wird nach **Providers -> Reload Credentials** verwendet, was die Engine neu startet. Workbench muss dafür nicht geschlossen werden.
- **macOS**: Eine aus dem Finder oder dem Dock gestartete App sieht keine Variablen, die in einem Shell-Profil exportiert werden; verwenden Sie daher eine Datei mit Anmeldedaten.

Eine Datei mit Anmeldedaten wird unter **Settings -> Credentials file** festgelegt und mit [`--env.file`](/command-line-usage/global-flags) an die Engine übergeben. Eine dotenv-Datei enthält ein `KEY=VALUE` pro Zeile, daher stoppt ein Wert, der sich über mehrere Zeilen erstreckt, etwa der Schlüssel eines Google-Dienstkontos, die Engine beim Start mit `expected KEY=VALUE on line N`. Schreiben Sie einen solchen Wert in eine Zeile, oder verwenden Sie eine `.json`-, `.yaml`- oder `.toml`-Datei mit einer flachen Zuordnung von Namen zu Werten. Das Speichern der Einstellung startet die Engine neu.

## Einstellungen {#settings}

**Settings** (Ctrl+,) hat zwei Abschnitte. Jeder Pfad kann eingegeben oder mit **Browse** ausgewählt werden.

- **Engine**: der Speicherort von `stackql`, der Datenordner der Engine und die Datei mit Anmeldedaten. Im Datenordner speichert die Engine die Provider, die sie geladen hat. Standardmäßig ist das der Ordner `.stackql` in Ihrem Home-Verzeichnis, den auch der Befehl `stackql` verwendet, sodass ein Provider, den einer der beiden geladen hat, auch im anderen verfügbar ist. Das Speichern der Engine-Einstellungen startet die Engine neu.
- **Model backend**: siehe [Modell-Backends](#model-backends).

Workbench schreibt nichts in den Ordner, in dem die App installiert ist. Den Zustand speichert Workbench pro Benutzer:

| Was | Windows | macOS |
|---|---|---|
| Einstellungen, Anweisungsverlauf, das Audit-Log des Agenten und das Log der App | `%APPDATA%\io.stackql.workbench` | `~/Library/Application Support/io.stackql.workbench` |
| Zwischengespeicherte Provider-Symbole und Query Library | `%LOCALAPPDATA%\io.stackql.workbench` | `~/Library/Caches/io.stackql.workbench` |
| Von der Engine geladene Provider | `%USERPROFILE%\.stackql` | `~/.stackql` |

## Tastenkombinationen {#keyboard-shortcuts}

Verwenden Sie unter macOS Cmd statt Ctrl.

| Tastenkombination | Aktion |
|---|---|
| Ctrl+N | Neuer Chat |
| Ctrl+1, Ctrl+2, Ctrl+3, Ctrl+4 | Chat, Explorer, Activity, Library |
| Ctrl+P | Zu einer Ressource springen |
| Ctrl+B | Seitenmenü ein- oder ausblenden |
| Ctrl+T | Neuer Editor-Tab |
| Ctrl+Enter | Ausführen |
| Ctrl+Shift+Enter | Auswahl oder aktuelle Anweisung ausführen |
| Ctrl+, | Einstellungen |

Probleme und Funktionswünsche melden Sie unter [stackql/stackql-workbench](https://github.com/stackql/stackql-workbench/issues), auch erreichbar über **Help -> Report an Issue**.
