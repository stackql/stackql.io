---
title: CONCAT_WS
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - Cloud-Inventar
description: "Die Funktion CONCAT_WS in StackQL: Werte mit einem Trennzeichen dazwischen zu einem String verbinden und dabei NULL-Werte überspringen."
image: "/img/stackql-featured-image.png"
---
Verkettet ihre Argumente nach dem ersten zu einem String, wobei das erste Argument als Trennzeichen zwischen ihnen steht.  `NULL`-Werte werden zusammen mit ihrem Trennzeichen übersprungen.

Siehe auch:  
[[` SELECT `]](/language-spec/select) [[` CONCAT `]](/language-spec/functions/string/concat) [[ Verkettungsoperator ]](/language-spec/functions/string/concatenation)

* * * 

## Syntax {#syntax}

```sql
SELECT CONCAT_WS(separator, value [, value ...]) FROM <multipartIdentifier>;
```

## Argumente {#arguments}

__*separator*__  
Der String, der zwischen aufeinanderfolgende Werte gesetzt wird.

__*value*__  
Ein oder mehrere Ausdrücke.  Zahlen werden in Text umgewandelt.

## Rückgabewert(e) {#return-values}
Gibt einen String zurück.  Das Ergebnis ist `NULL`, wenn *separator* `NULL` ist.

* * *

## Beispiele {#examples}

### Werte mit einem Trennzeichen verbinden {#join-values-with-a-separator}

Der Wert `NULL` und sein Trennzeichen werden ausgelassen:

```sql
SELECT CONCAT_WS('-', 'a', 'b', NULL, 'c') AS v;
```

```
|-------|
|   v   |
|-------|
| a-b-c |
|-------|
```

### Einen Pfad aus Spalten erstellen {#build-a-path-from-columns}

Die folgende Abfrage erstellt für jedes Repository einer GitHub-Organisation einen Pfad der Form `owner/repository/branch`:

```sql
SELECT CONCAT_WS('/', 'stackql-labs', name, default_branch) AS repo_path
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Weitere Informationen finden Sie unter [https://www.sqlite.org/lang_corefunc.html#concat_ws](https://www.sqlite.org/lang_corefunc.html#concat_ws)
