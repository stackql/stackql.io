---
title: UNICODE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaris cloud
description: "Fungsi UNICODE di StackQL: titik kode Unicode dari karakter pertama suatu string."
image: "/img/stackql-featured-image.png"
---
Mengembalikan titik kode Unicode numerik dari karakter pertama suatu string.

Lihat juga:  
[[` SELECT `]](/language-spec/select) [[` CHAR `]](/language-spec/functions/string/char)

* * * 

## Sintaksis {#syntax}

```sql
SELECT UNICODE(string) FROM <multipartIdentifier>;
```

## Argumen {#arguments}

__*string*__  
String.

## Nilai yang dikembalikan {#return-values}
Mengembalikan bilangan bulat.  Hasilnya `NULL` untuk `NULL` atau string kosong.

* * *

## Contoh {#examples}

### Titik kode karakter pertama {#code-point-of-the-first-character}

Kueri berikut mengembalikan titik kode `S` dan `é`:

```sql
SELECT UNICODE('StackQL') AS a, UNICODE('é') AS b;
```

```
|----|-----|
| a  |  b  |
|----|-----|
| 83 | 233 |
|----|-----|
```

Untuk informasi selengkapnya, lihat [https://www.sqlite.org/lang_corefunc.html#unicode](https://www.sqlite.org/lang_corefunc.html#unicode)
