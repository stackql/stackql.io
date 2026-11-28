---
title: CONCAT_WS
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaris cloud
description: "Fungsi CONCAT_WS di StackQL: menggabungkan nilai menjadi satu string dengan pemisah di antaranya, dengan melewati nilai NULL."
image: "/img/stackql-featured-image.png"
---
Menggabungkan argumen setelah argumen pertama menjadi satu string, dengan argumen pertama ditempatkan di antaranya sebagai pemisah.  Nilai `NULL` dilewati, bersama dengan pemisahnya.

Lihat juga:  
[[` SELECT `]](/language-spec/select) [[` CONCAT `]](/language-spec/functions/string/concat) [[ Penggabungan ]](/language-spec/functions/string/concatenation)

* * * 

## Sintaksis {#syntax}

```sql
SELECT CONCAT_WS(separator, value [, value ...]) FROM <multipartIdentifier>;
```

## Argumen {#arguments}

__*separator*__  
String yang ditempatkan di antara nilai yang berurutan.

__*value*__  
Satu atau beberapa ekspresi.  Angka dikonversi menjadi teks.

## Nilai yang dikembalikan {#return-values}
Mengembalikan string.  Hasilnya `NULL` jika *separator* adalah `NULL`.

* * *

## Contoh {#examples}

### Menggabungkan nilai dengan pemisah {#join-values-with-a-separator}

Nilai `NULL` dan pemisahnya dihilangkan:

```sql
SELECT CONCAT_WS('-', 'a', 'b', NULL, 'c') AS v;
```

```
|-------|
|   v   |
|-------|
| a-b-c |
|-------|
```

### Membuat jalur dari kolom {#build-a-path-from-columns}

Kueri berikut membuat jalur `owner/repository/branch` untuk setiap repositori di organisasi GitHub:

```sql
SELECT CONCAT_WS('/', 'stackql-labs', name, default_branch) AS repo_path
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Untuk informasi selengkapnya, lihat [https://www.sqlite.org/lang_corefunc.html#concat_ws](https://www.sqlite.org/lang_corefunc.html#concat_ws)
