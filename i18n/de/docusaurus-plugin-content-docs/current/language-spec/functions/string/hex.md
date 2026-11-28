---
title: HEX
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - Cloud-Inventar
description: "Die Funktion HEX in StackQL: die hexadezimale Darstellung der Bytes eines Werts in Großbuchstaben."
image: "/img/stackql-featured-image.png"
---
Gibt die Bytes eines Werts als hexadezimalen String in Großbuchstaben zurück.  Eine Zahl wird zuerst in ihre Textform umgewandelt, daher kodiert `HEX(255)` die Zeichen `255`, nicht die Ganzzahl.

Siehe auch:  
[[` SELECT `]](/language-spec/select) [[` PRINTF `]](/language-spec/functions/string/printf) [[ MD5 ]](/language-spec/functions/hash/md5)

* * * 

## Syntax {#syntax}

```sql
SELECT HEX(value) FROM <multipartIdentifier>;
```

## Argumente {#arguments}

__*value*__  
Ein String, eine Zahl oder ein BLOB.

## Rückgabewert(e) {#return-values}
Gibt einen String zurück.  `HEX(NULL)` gibt einen leeren String zurück.

* * *

## Beispiele {#examples}

### Werte hexadezimal kodieren {#encode-values-as-hexadecimal}

Die folgende Abfrage kodiert einen String und eine Zahl:

```sql
SELECT HEX('stackql') AS h, HEX(255) AS n;
```

```
|----------------|--------|
|       h        |   n    |
|----------------|--------|
| 737461636B716C | 323535 |
|----------------|--------|
```

Weitere Informationen finden Sie unter [https://www.sqlite.org/lang_corefunc.html#hex](https://www.sqlite.org/lang_corefunc.html#hex)
