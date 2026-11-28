---
title: JSON_ARRAY
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaris cloud
description: "Fungsi JSON_ARRAY di StackQL: membuat array JSON dari daftar nilai."
image: "/img/stackql-featured-image.png"
---
Mengembalikan array JSON yang elemennya adalah argumennya.  String menjadi string JSON, angka menjadi angka JSON, dan `NULL` menjadi `null` JSON; nilai JSON yang dihasilkan oleh fungsi JSON lain disematkan sebagai JSON, bukan sebagai string.

Lihat juga:  
[[` SELECT `]](/language-spec/select) [[` JSON_OBJECT `]](/language-spec/functions/json/json_object) [[` JSON_GROUP_ARRAY `]](/language-spec/functions/json/json_group_array)

* * * 

## Sintaksis {#syntax}

```sql
SELECT JSON_ARRAY([value, ...]) FROM <multipartIdentifier>;
```

## Argumen {#arguments}

__*value*__  
Nol atau beberapa nilai.

## Nilai yang dikembalikan {#return-values}
Mengembalikan string array JSON.

* * *

## Contoh {#examples}

### Membuat array dari literal {#build-an-array-from-literals}

Elemen terakhir disematkan sebagai array karena berasal dari fungsi `JSON`:

```sql
SELECT JSON_ARRAY(1, 2.5, 'three', NULL, JSON('[4]')) AS v;
```

```
|----------------------------|
|             v              |
|----------------------------|
| [1,2.5,"three",null,[4]]   |
|----------------------------|
```

### Membuat array dari kolom {#build-an-array-from-columns}

Kueri berikut mengembalikan nama, jumlah bintang, dan jumlah fork setiap repositori di organisasi GitHub sebagai satu array:

```sql
SELECT name, JSON_ARRAY(name, stargazers_count, forks_count) AS stats
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Untuk informasi selengkapnya, lihat [https://www.sqlite.org/json1.html#jarray](https://www.sqlite.org/json1.html#jarray)
