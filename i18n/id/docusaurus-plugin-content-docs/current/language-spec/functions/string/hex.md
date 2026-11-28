---
title: HEX
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaris cloud
description: "Fungsi HEX di StackQL: representasi heksadesimal huruf besar dari byte suatu nilai."
image: "/img/stackql-featured-image.png"
---
Mengembalikan byte suatu nilai sebagai string heksadesimal huruf besar.  Angka dikonversi terlebih dahulu ke bentuk teksnya, sehingga `HEX(255)` mengodekan karakter `255`, bukan bilangan bulatnya.

Lihat juga:  
[[` SELECT `]](/language-spec/select) [[` PRINTF `]](/language-spec/functions/string/printf) [[ MD5 ]](/language-spec/functions/hash/md5)

* * * 

## Sintaksis {#syntax}

```sql
SELECT HEX(value) FROM <multipartIdentifier>;
```

## Argumen {#arguments}

__*value*__  
String, angka, atau BLOB.

## Nilai yang dikembalikan {#return-values}
Mengembalikan string.  `HEX(NULL)` mengembalikan string kosong.

* * *

## Contoh {#examples}

### Mengodekan nilai sebagai heksadesimal {#encode-values-as-hexadecimal}

Kueri berikut mengodekan sebuah string dan sebuah angka:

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

Untuk informasi selengkapnya, lihat [https://www.sqlite.org/lang_corefunc.html#hex](https://www.sqlite.org/lang_corefunc.html#hex)
