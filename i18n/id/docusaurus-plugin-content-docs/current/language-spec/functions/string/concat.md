---
title: CONCAT
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaris cloud
description: "Fungsi CONCAT di StackQL: menggabungkan sejumlah nilai menjadi satu string, dengan melewati argumen NULL."
image: "/img/stackql-featured-image.png"
---
Menggabungkan argumennya menjadi satu string.  Argumen `NULL` dilewati, tidak seperti [operator `||`](/language-spec/functions/string/concatenation), yang mengembalikan `NULL` jika salah satu operand bernilai `NULL`.

Lihat juga:  
[[` SELECT `]](/language-spec/select) [[` CONCAT_WS `]](/language-spec/functions/string/concat_ws) [[ Penggabungan ]](/language-spec/functions/string/concatenation)

* * * 

## Sintaksis {#syntax}

```sql
SELECT CONCAT(value [, value ...]) FROM <multipartIdentifier>;
```

## Argumen {#arguments}

__*value*__  
Satu atau beberapa ekspresi.  Angka dikonversi menjadi teks.

## Nilai yang dikembalikan {#return-values}
Mengembalikan string.  Jika semua argumen bernilai `NULL`, hasilnya string kosong.

* * *

## Contoh {#examples}

### Melewati nilai NULL {#skip-null-values}

Argumen `NULL` tidak menyumbang apa pun ke hasil:

```sql
SELECT CONCAT('stackql', '-', NULL, 'labs') AS v;
```

```
|--------------|
|      v       |
|--------------|
| stackql-labs |
|--------------|
```

### Membuat label dari kolom {#build-a-label-from-columns}

Kueri berikut memberi label pada setiap repositori di organisasi GitHub dengan bahasa utamanya:

```sql
SELECT name, CONCAT(name, ' (', language, ')') AS label
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Untuk informasi selengkapnya, lihat [https://www.sqlite.org/lang_corefunc.html#concat](https://www.sqlite.org/lang_corefunc.html#concat)
