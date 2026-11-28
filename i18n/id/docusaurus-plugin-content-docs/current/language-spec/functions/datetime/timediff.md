---
title: TIMEDIFF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaris cloud
description: "Fungsi TIMEDIFF di StackQL: selisih antara dua nilai waktu sebagai string bertanda berisi tahun, bulan, hari, dan waktu."
image: "/img/stackql-featured-image.png"
---
Mengembalikan selisih antara dua nilai waktu sebagai string berbentuk `(+|-)YYYY-MM-DD HH:MM:SS.SSS`, yaitu jumlah waktu yang harus ditambahkan ke nilai kedua untuk mencapai nilai pertama.

Lihat juga:  
[[` SELECT `]](/language-spec/select) [[` JULIANDAY `]](/language-spec/functions/datetime/julianday) [[` UNIXEPOCH `]](/language-spec/functions/datetime/unixepoch)

* * * 

## Sintaksis {#syntax}

```sql
SELECT TIMEDIFF(time_value1, time_value2) FROM <multipartIdentifier>;
```

## Argumen {#arguments}

__*time_value1*__  
Nilai waktu yang lebih akhir, dalam format apa pun yang diterima oleh fungsi tanggal dan waktu.

__*time_value2*__  
Nilai waktu yang lebih awal.

## Nilai yang dikembalikan {#return-values}
Mengembalikan string, bernilai negatif jika *time_value1* lebih awal daripada *time_value2*.  Hasilnya `NULL` untuk nilai waktu yang tidak valid.

* * *

## Contoh {#examples}

### Selisih antara nilai waktu {#differences-between-time-values}

Bagian bulan bergantung pada kalender, sehingga selisih yang dibalik tidak memiliki besaran yang sama:

```sql
SELECT TIMEDIFF('2024-03-01', '2024-01-15') AS a,
TIMEDIFF('2024-01-15', '2024-03-01') AS b,
TIMEDIFF('2024-01-01 12:00:00', '2024-01-01 09:30:15') AS c;
```

```
|--------------------------|--------------------------|--------------------------|
|            a             |            b             |            c             |
|--------------------------|--------------------------|--------------------------|
| +0000-01-15 00:00:00.000 | -0000-01-17 00:00:00.000 | +0000-00-00 02:29:45.000 |
|--------------------------|--------------------------|--------------------------|
```

### Usia sumber daya {#age-of-a-resource}

Kueri berikut menunjukkan berapa lama setelah dibuat setiap repositori di organisasi GitHub terakhir menerima push:

```sql
SELECT name, TIMEDIFF(pushed_at, created_at) AS active_for
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Untuk informasi selengkapnya, lihat [https://www.sqlite.org/lang_datefunc.html](https://www.sqlite.org/lang_datefunc.html)
