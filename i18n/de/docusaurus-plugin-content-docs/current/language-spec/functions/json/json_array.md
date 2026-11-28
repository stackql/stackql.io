---
title: JSON_ARRAY
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - Cloud-Inventar
description: "Die Funktion JSON_ARRAY in StackQL: ein JSON-Array aus einer Liste von Werten erstellen."
image: "/img/stackql-featured-image.png"
---
Gibt ein JSON-Array zurück, dessen Elemente ihre Argumente sind.  Strings werden zu JSON-Strings, Zahlen zu JSON-Zahlen und `NULL` zu JSON-`null`; ein JSON-Wert, den eine andere JSON-Funktion erzeugt hat, wird als JSON und nicht als String eingebettet.

Siehe auch:  
[[` SELECT `]](/language-spec/select) [[` JSON_OBJECT `]](/language-spec/functions/json/json_object) [[` JSON_GROUP_ARRAY `]](/language-spec/functions/json/json_group_array)

* * * 

## Syntax {#syntax}

```sql
SELECT JSON_ARRAY([value, ...]) FROM <multipartIdentifier>;
```

## Argumente {#arguments}

__*value*__  
Null oder mehr Werte.

## Rückgabewert(e) {#return-values}
Gibt einen JSON-Array-String zurück.

* * *

## Beispiele {#examples}

### Ein Array aus Literalen erstellen {#build-an-array-from-literals}

Das letzte Element wird als Array eingebettet, weil es aus der Funktion `JSON` stammt:

```sql
SELECT JSON_ARRAY(1, 2.5, 'three', NULL, JSON('[4]')) AS v;
```

```
|----------------------------|
|             v              |
|----------------------------|
| [1,2.5,"three",null,[4]]   |
|----------------------------|
```

### Ein Array aus Spalten erstellen {#build-an-array-from-columns}

Die folgende Abfrage gibt für jedes Repository einer GitHub-Organisation den Namen, die Anzahl der Sterne und die Anzahl der Forks als ein Array zurück:

```sql
SELECT name, JSON_ARRAY(name, stargazers_count, forks_count) AS stats
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Weitere Informationen finden Sie unter [https://www.sqlite.org/json1.html#jarray](https://www.sqlite.org/json1.html#jarray)
