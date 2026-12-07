---
title: describe_method
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - mcp
  - describe_method
  - model context protocol
description: MCP-Tool, das den typisierten I/O-Vertrag einer StackQL-Zugriffsmethode zurückgibt, mit nach Tiefe oder Pfad aufgeklappten verschachtelten Schemas
image: "/img/stackql-featured-image.png"
---

Gibt den typisierten I/O-Vertrag einer einzelnen Zugriffsmethode zurück: ihre Eingaben, einschließlich der Felder des Request-Bodys, und die Antwortfelder jeder Zeile.  Hier erhält ein Agent die Spaltennamen: Jede Zeile trägt einen `param_type` von `input_required` (ein verpflichtendes `WHERE`-Prädikat mit exakter Übereinstimmung), `input_optional` oder `output` (ein Feld, auf das ein `SELECT` oder `RETURNING` verweisen kann).  Eine Ressource hat keine einzelne Feldliste, weil jede Methode ihre eigene Struktur zurückgibt; rufen Sie dieses Tool daher für die aus [`list_methods`](/mcp/list_methods) gewählte Methode auf, bevor Sie die erste Abfrage dagegen ausführen.

Ab `v1.1.959` ist das Ergebnis standardmäßig flach: Verschachtelte Objekte und Arrays werden um eine Ebene aufgeklappt, mit Anzahlen der Kindelemente und Kürzungsmarkierungen, wo das Schema weitergeht, und Beschreibungen werden weggelassen.  Verwenden Sie `depth` und `path`, um in ein verschachteltes Feld hineinzugehen, und `descriptions`, um Feldbeschreibungen einzuschließen.  Die Ermittlung liest verifizierte Provider-Dokumente und führt keine API-Aufrufe beim Provider aus.  In früheren Releases gab das Tool immer den vollständigen, erweiterten Vertrag zurück.

Siehe auch:
[[ MCP-Übersicht ]](/command-line-usage/mcp) [[ `list_methods` ]](/mcp/list_methods) [[ `run_select_query` ]](/mcp/run_select_query)

* * *

## Eingaben {#inputs}

| Argument | Erforderlich | Beschreibung |
|--|--|--|
|`provider`|Ja|Name des Providers.|
|`service`|Ja|Service unter diesem Provider.|
|`resource`|Ja|Ressource unter `provider.service`.|
|`method`|Ja|Name der Methode, wie von [`list_methods`](/mcp/list_methods) zurückgegeben.|
|`depth`|Nein|Wie viele Ebenen des verschachtelten Schemas aufgeklappt werden.  Standard `1`, Maximum `32`.|
|`path`|Nein|Ein Pfad in Punktnotation zu einem verschachtelten Feld, das statt des gesamten Vertrags aufgeklappt wird, zum Beispiel `data__networkInterfaces.accessConfigs`.  Array-Elemente werden implizit durchlaufen.|
|`descriptions`|Nein|`true` schließt Feldbeschreibungen ein.  Standard `false`.|
|`param_type`|Nein|Nur Felder vom Typ `input`, `output`, `input_required` oder `input_optional` zurückgeben.|
|`include_global`|Nein|`true` schließt die optionalen Abfragesteuerungen ein, die ein Provider-Dokument global statt pro Methode deklariert.  Standard `false`.|
|`format`|Nein|Textdarstellung: `markdown` oder `json`.  Ohne Angabe wird die Render-Einstellung des Servers verwendet.|

<br/>

Eine Ansicht ist auf 4096 Schemaknoten begrenzt; eine größere schlägt mit einem Fehler fehl, der einen engeren `path` oder eine geringere `depth` verlangt.  Dieselbe Ansicht ist in SQL über [`DESCRIBE METHOD`](/language-spec/describe) und die Relation `stackql_preview.metadata.method_fields` verfügbar.

<br/>

:::info

Bezeichner dürfen keine Whitespace-Zeichen, Semikolons oder Backslashes enthalten; solche Eingaben werden abgewiesen, bevor eine Anweisung erzeugt wird.  Ab `v1.2.1025` darf der Provider-Name außerdem keine Anführungszeichen, Backticks, Schrägstriche oder `..` enthalten und wird sonst mit `forbidden characters in provider` abgewiesen.

:::

* * *

## Ausgabe {#output}

| Renderer | Struktur |
|--|--|
| KV | Eine Zeile pro Eingabe- und Ausgabefeld: Name, Typ, `param_type` (`input_required`, `input_optional` oder `output`), `shape` (eine Teilmenge von JSON Schema mit Properties oder Items, Enums, Formaten, Wire-Namen, Anzahlen der Kindelemente und Kürzungsmarkierungen) und, mit `descriptions`, die Beschreibung |

* * *

## Freigabe {#gating}

In jedem Servermodus erlaubt.  Nur lesend.

* * *

## Beispiel {#example}

Probieren Sie diesen Prompt mit einem beliebigen MCP-Client aus, bei dem der StackQL-MCP-Server registriert ist:

```
Show me everything I need to know to call the insert method  
on Google Compute networks -- required parameters,  
optional parameters, and the request body shape.
```

Hier ein Beispiel in Claude Desktop:

<video autoPlay loop muted playsInline style={{maxWidth: '600px', width: '100%', display: 'block', margin: '0 auto', border: 'none', outline: 'none'}}>
  <source src="/img/videos/claude_desktop_mcp_describe_method_web.webm" type="video/webm" />
  <source src="/img/videos/claude_desktop_mcp_describe_method_web.mp4" type="video/mp4" />
</video>
