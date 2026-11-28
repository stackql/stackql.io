---
title: QUOTE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaris cloud
description: "Fungsi QUOTE di StackQL: teks literal SQL dari suatu nilai, dengan string diapit tanda kutip tunggal dan tanda kutip di dalamnya digandakan."
image: "/img/stackql-featured-image.png"
---
Mengembalikan teks suatu nilai sebagai literal SQL: string diapit tanda kutip tunggal dengan tanda kutip tunggal di dalamnya digandakan, angka dikembalikan apa adanya, dan `NULL` dikembalikan sebagai kata `NULL`.

Lihat juga:  
[[` SELECT `]](/language-spec/select) [[` JSON_QUOTE `]](/language-spec/functions/json/json_quote)

* * * 

## Sintaksis {#syntax}

```sql
SELECT QUOTE(value) FROM <multipartIdentifier>;
```

## Argumen {#arguments}

__*value*__  
Nilai apa pun.

## Nilai yang dikembalikan {#return-values}
Mengembalikan string.

* * *

## Contoh {#examples}

### Memberi tanda kutip pada nilai sebagai literal SQL {#quote-values-as-sql-literals}

Kueri berikut memberi tanda kutip pada string yang berisi apostrof, sebuah angka, dan `NULL`:

```sql
SELECT QUOTE('it''s') AS s, QUOTE(42) AS n, QUOTE(NULL) AS z;
```

```
|---------|----|------|
|    s    | n  |  z   |
|---------|----|------|
| 'it''s' | 42 | NULL |
|---------|----|------|
```

Untuk informasi selengkapnya, lihat [https://www.sqlite.org/lang_corefunc.html#quote](https://www.sqlite.org/lang_corefunc.html#quote)
