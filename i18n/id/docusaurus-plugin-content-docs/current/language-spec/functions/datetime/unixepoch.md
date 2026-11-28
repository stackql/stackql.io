---
title: UNIXEPOCH
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaris cloud
description: "Fungsi UNIXEPOCH di StackQL: mengonversi nilai waktu, dengan pengubah opsional, menjadi jumlah detik sejak 1970-01-01 00:00:00 UTC."
image: "/img/stackql-featured-image.png"
---
Mengembalikan nilai waktu sebagai jumlah detik sejak 1970-01-01 00:00:00 UTC (stempel waktu Unix), setelah menerapkan pengubah apa pun.

Lihat juga:  
[[` SELECT `]](/language-spec/select) [[` DATETIME `]](/language-spec/functions/datetime/datetime-fn) [[` TIMEDIFF `]](/language-spec/functions/datetime/timediff)

* * * 

## Sintaksis {#syntax}

```sql
SELECT UNIXEPOCH(time_value [, modifier ...]) FROM <multipartIdentifier>;
```

## Argumen {#arguments}

__*time_value*__  
Nilai waktu dalam format apa pun yang diterima oleh fungsi tanggal dan waktu, seperti `2024-01-01 00:00:00`, stempel waktu ISO 8601 seperti `2024-01-01T00:00:00Z`, atau `now`.

__*modifier*__  
[Pengubah tanggal](/language-spec/functions/datetime/date_modifiers) opsional, seperti `+1 day` atau `-365 days`.  Pengubah `subsec` mempertahankan pecahan detik.

## Nilai yang dikembalikan {#return-values}
Mengembalikan bilangan bulat, atau bilangan floating point dengan `subsec`.  Hasilnya `NULL` untuk nilai waktu yang tidak valid.

* * *

## Contoh {#examples}

### Mengonversi nilai waktu {#convert-time-values}

Dua nilai pertama adalah saat yang sama dalam dua format; nilai ketiga menambahkan satu hari:

```sql
SELECT UNIXEPOCH('2024-01-01 00:00:00') AS a,
UNIXEPOCH('2024-01-01T00:00:00Z') AS b,
UNIXEPOCH('2024-01-01', '+1 day') AS c;
```

```
|------------|------------|------------|
|     a      |     b      |     c      |
|------------|------------|------------|
| 1704067200 | 1704067200 | 1704153600 |
|------------|------------|------------|
```

### Memfilter baris berdasarkan usia {#filter-rows-by-age}

Kueri berikut mengembalikan repositori di organisasi GitHub yang menerima push dalam satu tahun terakhir:

```sql
SELECT name
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND UNIXEPOCH(pushed_at) > UNIXEPOCH('now', '-365 days');
```

Untuk informasi selengkapnya, lihat [https://www.sqlite.org/lang_datefunc.html](https://www.sqlite.org/lang_datefunc.html)
