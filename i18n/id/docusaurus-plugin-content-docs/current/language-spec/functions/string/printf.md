---
title: PRINTF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaris cloud
description: "Fungsi PRINTF di StackQL: memformat nilai menjadi string dengan string format bergaya printf C."
image: "/img/stackql-featured-image.png"
---
Memformat argumennya menjadi string sesuai dengan string format bergaya `printf` C.

Lihat juga:  
[[` SELECT `]](/language-spec/select) [[` CONCAT `]](/language-spec/functions/string/concat)

* * * 

## Sintaksis {#syntax}

```sql
SELECT PRINTF(format [, value ...]) FROM <multipartIdentifier>;
```

## Argumen {#arguments}

__*format*__  
String format.  Konversi mencakup `%d` (bilangan bulat), `%f` (floating point, misalnya `%.2f`), `%s` (string), `%x` (heksadesimal), `%q` (string yang diberi tanda kutip SQL), dan `%%` (tanda persen literal), dengan flag, lebar, dan presisi opsional seperti `%-30s` atau `%08d`.

__*value*__  
Nilai yang disubstitusikan ke dalam konversi, secara berurutan.

> StackQL hanya menerima `PRINTF`; alias `FORMAT` yang juga disediakan SQLite tidak diterima oleh parser StackQL.

## Nilai yang dikembalikan {#return-values}
Mengembalikan string.

* * *

## Contoh {#examples}

### Memformat angka {#format-numbers}

Kueri berikut membulatkan ke dua tempat desimal dengan tanda persen literal, mengisi bilangan bulat dengan nol, dan mencetak angka dalam heksadesimal:

```sql
SELECT PRINTF('%.2f%%', 12.3456) AS pct, PRINTF('%08d', 42) AS padded, PRINTF('%x', 255) AS hex;
```

```
|-----|----------|--------|
| hex |  padded  |  pct   |
|-----|----------|--------|
| ff  | 00000042 | 12.35% |
|-----|----------|--------|
```

### Meratakan kolom dalam laporan teks {#align-columns-in-a-text-report}

Kueri berikut mengisi nama repositori hingga lebar tetap dan meratakan jumlah bintangnya ke kanan:

```sql
SELECT PRINTF('%-35s %5d stars', name, stargazers_count) AS line
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Untuk informasi selengkapnya, lihat [https://www.sqlite.org/printf.html](https://www.sqlite.org/printf.html)
