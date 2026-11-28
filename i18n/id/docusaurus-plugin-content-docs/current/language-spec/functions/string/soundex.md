---
title: SOUNDEX
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaris cloud
description: "Fungsi SOUNDEX di StackQL: kode Soundex empat karakter dari suatu string, untuk mencocokkan nama yang terdengar mirip."
image: "/img/stackql-featured-image.png"
---
Mengembalikan kode Soundex empat karakter dari suatu string, sehingga nama yang terdengar mirip dalam bahasa Inggris, seperti `Robert` dan `Rupert`, dapat dicocokkan.

Lihat juga:  
[[` SELECT `]](/language-spec/select) [[` LOWER `]](/language-spec/functions/string/lower)

* * * 

## Sintaksis {#syntax}

```sql
SELECT SOUNDEX(string) FROM <multipartIdentifier>;
```

## Argumen {#arguments}

__*string*__  
String.

## Nilai yang dikembalikan {#return-values}
Mengembalikan string empat karakter, berupa huruf yang diikuti tiga digit.  Hasilnya `?000` untuk `NULL` atau untuk string tanpa huruf ASCII.

* * *

## Contoh {#examples}

### Membandingkan nama berdasarkan bunyi {#compare-names-by-sound}

`Robert` dan `Rupert` memiliki kode yang sama:

```sql
SELECT SOUNDEX('Robert') AS a, SOUNDEX('Rupert') AS b, SOUNDEX('Tymczak') AS c;
```

```
|------|------|------|
|  a   |  b   |  c   |
|------|------|------|
| R163 | R163 | T522 |
|------|------|------|
```

Untuk informasi selengkapnya, lihat [https://www.sqlite.org/lang_corefunc.html#soundex](https://www.sqlite.org/lang_corefunc.html#soundex)
