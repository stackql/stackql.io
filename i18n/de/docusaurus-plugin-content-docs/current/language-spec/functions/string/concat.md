---
title: CONCAT
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - Cloud-Inventar
description: "Die Funktion CONCAT in StackQL: beliebig viele Werte zu einem String verbinden und dabei NULL-Argumente überspringen."
image: "/img/stackql-featured-image.png"
---
Verkettet ihre Argumente zu einem String.  `NULL`-Argumente werden übersprungen, anders als beim [Operator `||`](/language-spec/functions/string/concatenation), der `NULL` zurückgibt, wenn einer der Operanden `NULL` ist.

Siehe auch:  
[[` SELECT `]](/language-spec/select) [[` CONCAT_WS `]](/language-spec/functions/string/concat_ws) [[ Verkettungsoperator ]](/language-spec/functions/string/concatenation)

* * * 

## Syntax {#syntax}

```sql
SELECT CONCAT(value [, value ...]) FROM <multipartIdentifier>;
```

## Argumente {#arguments}

__*value*__  
Ein oder mehrere Ausdrücke.  Zahlen werden in Text umgewandelt.

## Rückgabewert(e) {#return-values}
Gibt einen String zurück.  Wenn jedes Argument `NULL` ist, ist das Ergebnis ein leerer String.

* * *

## Beispiele {#examples}

### NULL-Werte überspringen {#skip-null-values}

Das Argument `NULL` trägt nichts zum Ergebnis bei:

```sql
SELECT CONCAT('stackql', '-', NULL, 'labs') AS v;
```

```
|--------------|
|      v       |
|--------------|
| stackql-labs |
|--------------|
```

### Eine Bezeichnung aus Spalten erstellen {#build-a-label-from-columns}

Die folgende Abfrage versieht jedes Repository einer GitHub-Organisation mit einer Bezeichnung, die seine Hauptsprache enthält:

```sql
SELECT name, CONCAT(name, ' (', language, ')') AS label
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Weitere Informationen finden Sie unter [https://www.sqlite.org/lang_corefunc.html#concat](https://www.sqlite.org/lang_corefunc.html#concat)
