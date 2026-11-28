---
title: JSON_ARRAY_INSERT
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaris cloud
description: "Fungsi JSON_ARRAY_INSERT di StackQL: menyisipkan nilai ke dalam array JSON pada posisi tertentu, dengan menggeser elemen setelahnya."
image: "/img/stackql-featured-image.png"
---
Menyisipkan satu atau beberapa nilai ke dalam array JSON pada posisi yang diberikan.  Elemen yang sudah ada pada posisi tersebut dan sesudahnya bergeser satu tempat ke kanan; `$[#]` menambahkan nilai di akhir.

Lihat juga:  
[[` SELECT `]](/language-spec/select) [[` JSON_INSERT `]](/language-spec/functions/json/json_insert) [[` JSON_ARRAY_LENGTH `]](/language-spec/functions/json/json_array_length)

* * * 

## Sintaksis {#syntax}

```sql
SELECT JSON_ARRAY_INSERT(json_array, path, value [, path, value ...]) FROM <multipartIdentifier>;
```

## Argumen {#arguments}

__*json_array*__  
Nilai JSON yang berisi array.

__*path*__  
Jalur JSON posisi penyisipan, misalnya `$[0]`, `$[1]`, atau `$[#]` (setelah elemen terakhir).

__*value*__  
Nilai yang disisipkan pada posisi tersebut.

## Nilai yang dikembalikan {#return-values}
Mengembalikan string JSON yang telah diubah.

* * *

## Contoh {#examples}

### Menyisipkan dan menambahkan di akhir {#insert-and-append}

Panggilan pertama menyisipkan nilai pada posisi kedua, panggilan kedua menambahkannya di akhir:

```sql
SELECT JSON_ARRAY_INSERT('[1, 2, 3]', '$[1]', 'x') AS a,
JSON_ARRAY_INSERT('[1, 2, 3]', '$[#]', 'end') AS b;
```

```
|---------------|-----------------|
|       a       |        b        |
|---------------|-----------------|
| [1,"x",2,3]   | [1,2,3,"end"]   |
|---------------|-----------------|
```

### Menambahkan di awal field array {#prepend-to-an-array-field}

Kueri berikut menambahkan nilai di awal array `topics` setiap repositori di organisasi GitHub:

```sql
SELECT name, JSON_ARRAY_INSERT(topics, '$[0]', 'stackql') AS topics
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Untuk informasi selengkapnya, lihat [https://www.sqlite.org/json1.html#jarrayins](https://www.sqlite.org/json1.html#jarrayins)
