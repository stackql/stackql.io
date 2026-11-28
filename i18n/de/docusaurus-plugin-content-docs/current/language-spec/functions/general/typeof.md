---
title: TYPEOF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - Cloud-Inventar
description: "Die Funktion TYPEOF in StackQL: der Speichertyp eines Werts, einer von null, integer, real, text oder blob."
image: "/img/stackql-featured-image.png"
---
Gibt den Speichertyp eines Werts zurück: `null`, `integer`, `real`, `text` oder `blob`.  Objekt- und Array-Felder aus Provider-Antworten werden als JSON-Text gespeichert und melden daher `text`.

Siehe auch:  
[[` SELECT `]](/language-spec/select) [[ Datentypen ]](/language-spec/data-types) [[` JSON_TYPE `]](/language-spec/functions/json/json_type)

* * * 

## Syntax {#syntax}

```sql
SELECT TYPEOF(expression) FROM <multipartIdentifier>;
```

## Argumente {#arguments}

__*expression*__  
Ein beliebiger Ausdruck.

## Rückgabewert(e) {#return-values}
Gibt einen String zurück.

* * *

## Beispiele {#examples}

### Typen von Literalwerten {#types-of-literal-values}

Jedes Literal meldet seinen eigenen Typ:

```sql
SELECT TYPEOF(42) AS i, TYPEOF(4.2) AS r, TYPEOF('42') AS t, TYPEOF(NULL) AS n, TYPEOF(x'00') AS b;
```

```
|------|---------|------|------|------|
|  b   |    i    |  n   |  r   |  t   |
|------|---------|------|------|------|
| blob | integer | null | real | text |
|------|---------|------|------|------|
```

### Typen von Provider-Feldern {#types-of-provider-fields}

Die folgende Abfrage zeigt die Typen eines Ganzzahlfelds, eines Array-Felds und eines Objektfelds, das in Zeilen von GitHub-Repositorys manchmal fehlt:

```sql
SELECT name,
TYPEOF(stargazers_count) AS stars_type,
TYPEOF(topics) AS topics_type,
TYPEOF(license) AS license_type
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Weitere Informationen finden Sie unter [https://www.sqlite.org/lang_corefunc.html#typeof](https://www.sqlite.org/lang_corefunc.html#typeof)
