---
title: GLOB
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - Cloud-Inventar
description: "Die Funktion GLOB in StackQL: Abgleich eines Strings mit einem Muster aus Unix-Platzhaltern, unter Berücksichtigung der Groß- und Kleinschreibung."
image: "/img/stackql-featured-image.png"
---
Prüft, ob ein String einem Muster mit Unix-Platzhaltern für Dateinamen entspricht.  Der Abgleich unterscheidet zwischen Groß- und Kleinschreibung: `*` steht für eine beliebige Zeichenfolge, `?` für genau ein Zeichen und `[...]` für ein Zeichen aus einer Menge.

Siehe auch:  
[[` SELECT `]](/language-spec/select) [[` REGEXP_LIKE `]](/language-spec/functions/re/regexp_like) [[` INSTR `]](/language-spec/functions/string/instr)

* * * 

## Syntax {#syntax}

```sql
SELECT GLOB(pattern, string) FROM <multipartIdentifier>;
```

## Argumente {#arguments}

__*pattern*__  
Das Platzhaltermuster.

__*string*__  
Der String, der mit dem Muster abgeglichen wird.

> Die Operatorform `string GLOB pattern` wird vom StackQL-Parser nicht akzeptiert; verwenden Sie die Funktionsform.

## Rückgabewert(e) {#return-values}
Gibt einen wahren Wert zurück, wenn *string* dem *pattern* entspricht, andernfalls einen falschen Wert: `1` oder `0` in einer Abfrage ohne Provider-Relation, `true` oder `false` bei Auswertung über Provider-Zeilen.  Verwenden Sie die Funktion als Bedingung, statt das Ergebnis mit einer Zahl zu vergleichen.

* * *

## Beispiele {#examples}

### Abgleich unter Berücksichtigung der Groß- und Kleinschreibung {#case-sensitive-matching}

Das zweite Muster passt nicht, weil `GLOB` Groß- und Kleinschreibung unterscheidet:

```sql
SELECT GLOB('*.io', 'stackql.io') AS a, GLOB('*.IO', 'stackql.io') AS b;
```

```
|---|---|
| a | b |
|---|---|
| 1 | 0 |
|---|---|
```

### Zeilen nach einem Namensmuster filtern {#filter-rows-by-a-name-pattern}

Die folgende Abfrage gibt die Repositorys einer GitHub-Organisation zurück, deren Namen mit `docusaurus-plugin-` beginnen:

```sql
SELECT name
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND GLOB('docusaurus-plugin-*', name);
```

Weitere Informationen finden Sie unter [https://www.sqlite.org/lang_corefunc.html#glob](https://www.sqlite.org/lang_corefunc.html#glob)
