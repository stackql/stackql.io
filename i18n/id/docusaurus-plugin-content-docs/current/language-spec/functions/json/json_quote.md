---
title: JSON_QUOTE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaris cloud
description: "Fungsi JSON_QUOTE di StackQL: mengonversi nilai SQL menjadi representasi JSON-nya, dengan memberi tanda kutip dan meng-escape string."
image: "/img/stackql-featured-image.png"
---
Mengonversi nilai SQL menjadi representasi JSON-nya: string diapit tanda kutip ganda dengan karakter khusus di-escape, angka dikembalikan sebagai angka JSON, dan `NULL` sebagai `null` JSON.

Lihat juga:  
[[` SELECT `]](/language-spec/select) [[` QUOTE `]](/language-spec/functions/string/quote) [[` JSON_OBJECT `]](/language-spec/functions/json/json_object)

* * * 

## Sintaksis {#syntax}

```sql
SELECT JSON_QUOTE(value) FROM <multipartIdentifier>;
```

## Argumen {#arguments}

__*value*__  
String, angka, atau `NULL`.

## Nilai yang dikembalikan {#return-values}
Mengembalikan nilai JSON sebagai string.

* * *

## Contoh {#examples}

### Memberi tanda kutip pada nilai sebagai JSON {#quote-values-as-json}

Tanda kutip ganda di dalam string di-escape:

```sql
SELECT JSON_QUOTE('say "hi"') AS a, JSON_QUOTE(3.5) AS b, JSON_QUOTE(NULL) AS c;
```

```
|--------------|-----|------|
|      a       |  b  |  c   |
|--------------|-----|------|
| "say \"hi\"" | 3.5 | null |
|--------------|-----|------|
```

Untuk informasi selengkapnya, lihat [https://www.sqlite.org/json1.html#jquote](https://www.sqlite.org/json1.html#jquote)
