---
title: JSON_VALID
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaris cloud
description: "Fungsi JSON_VALID dan JSON_ERROR_POSITION di StackQL: menguji apakah suatu nilai adalah JSON yang valid dan menemukan error sintaksis pertama."
image: "/img/stackql-featured-image.png"
---
Menguji apakah string adalah JSON yang berformat benar.  Sebagai gantinya, `JSON_ERROR_POSITION` mengembalikan posisi error sintaksis pertama.

Lihat juga:  
[[` SELECT `]](/language-spec/select) [[` JSON `]](/language-spec/functions/json/json-fn) [[` JSON_TYPE `]](/language-spec/functions/json/json_type)

* * * 

## Sintaksis {#syntax}

```sql
SELECT JSON_VALID(value) FROM <multipartIdentifier>;
SELECT JSON_ERROR_POSITION(value) FROM <multipartIdentifier>;
```

## Argumen {#arguments}

__*value*__  
String yang akan diuji.

## Nilai yang dikembalikan {#return-values}
`JSON_VALID` mengembalikan `1` untuk JSON yang berformat benar (RFC 8259) dan `0` jika tidak, termasuk untuk JSON5 seperti kunci tanpa tanda kutip; hasilnya `NULL` untuk `NULL`.  `JSON_ERROR_POSITION` mengembalikan `0` untuk JSON yang valid, jika tidak, posisi karakter error pertama (dihitung mulai dari satu).

* * *

## Contoh {#examples}

### Menguji nilai {#test-values}

Nilai kedua memiliki kunci tanpa tanda kutip, sehingga bukan JSON yang valid:

```sql
SELECT JSON_VALID('{"a": 1}') AS a, JSON_VALID('{a: 1}') AS b, JSON_VALID(NULL) AS c;
```

```
|---|---|------|
| a | b |  c   |
|---|---|------|
| 1 | 0 | null |
|---|---|------|
```

### Menemukan error sintaksis {#locate-a-syntax-error}

Nilai kedua tidak memiliki nilai setelah titik dua:

```sql
SELECT JSON_ERROR_POSITION('{"a": 1}') AS a, JSON_ERROR_POSITION('{"a": }') AS b;
```

```
|---|---|
| a | b |
|---|---|
| 0 | 6 |
|---|---|
```

Untuk informasi selengkapnya, lihat [https://www.sqlite.org/json1.html#jvalid](https://www.sqlite.org/json1.html#jvalid)
