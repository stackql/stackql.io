---
title: OCTET_LENGTH
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaris cloud
description: "Fungsi OCTET_LENGTH di StackQL: jumlah byte dalam pengodean UTF-8 suatu string."
image: "/img/stackql-featured-image.png"
---
Mengembalikan jumlah byte dalam pengodean suatu string, sedangkan [`LENGTH`](/language-spec/functions/string/length) menghitung karakter.

Lihat juga:  
[[` SELECT `]](/language-spec/select) [[` LENGTH `]](/language-spec/functions/string/length)

* * * 

## Sintaksis {#syntax}

```sql
SELECT OCTET_LENGTH(string) FROM <multipartIdentifier>;
```

## Argumen {#arguments}

__*string*__  
String atau BLOB.  Angka diukur dalam bentuk teksnya.

## Nilai yang dikembalikan {#return-values}
Mengembalikan bilangan bulat.  Hasilnya `NULL` jika *string* adalah `NULL`.

* * *

## Contoh {#examples}

### Karakter dan byte {#characters-and-bytes}

Karakter beraksen memerlukan dua byte dalam UTF-8:

```sql
SELECT LENGTH('héllo') AS chars, OCTET_LENGTH('héllo') AS bytes;
```

```
|-------|-------|
| bytes | chars |
|-------|-------|
| 6     | 5     |
|-------|-------|
```

Untuk informasi selengkapnya, lihat [https://www.sqlite.org/lang_corefunc.html#octet_length](https://www.sqlite.org/lang_corefunc.html#octet_length)
