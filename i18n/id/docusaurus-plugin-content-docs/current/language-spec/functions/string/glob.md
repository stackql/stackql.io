---
title: GLOB
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaris cloud
description: "Fungsi GLOB di StackQL: pencocokan string dengan pola menggunakan karakter pengganti gaya Unix yang peka huruf besar-kecil."
image: "/img/stackql-featured-image.png"
---
Menguji apakah string cocok dengan pola yang menggunakan karakter pengganti nama file Unix.  Pencocokan peka huruf besar-kecil: `*` cocok dengan urutan karakter apa pun, `?` cocok dengan satu karakter, dan `[...]` cocok dengan satu karakter dari suatu himpunan.

Lihat juga:  
[[` SELECT `]](/language-spec/select) [[` REGEXP_LIKE `]](/language-spec/functions/re/regexp_like) [[` INSTR `]](/language-spec/functions/string/instr)

* * * 

## Sintaksis {#syntax}

```sql
SELECT GLOB(pattern, string) FROM <multipartIdentifier>;
```

## Argumen {#arguments}

__*pattern*__  
Pola karakter pengganti.

__*string*__  
String yang diuji terhadap pola.

> Bentuk operator `string GLOB pattern` tidak diterima oleh parser StackQL; gunakan bentuk fungsi.

## Nilai yang dikembalikan {#return-values}
Mengembalikan nilai benar jika *string* cocok dengan *pattern*, jika tidak, nilai salah: `1` atau `0` dalam kueri tanpa relasi provider, `true` atau `false` saat dievaluasi atas baris provider.  Gunakan fungsi ini sebagai kondisi alih-alih membandingkan hasilnya dengan angka.

* * *

## Contoh {#examples}

### Pencocokan peka huruf besar-kecil {#case-sensitive-matching}

Pola kedua tidak cocok karena `GLOB` membedakan huruf besar-kecil:

```sql
SELECT GLOB('*.io', 'stackql.io') AS a, GLOB('*.IO', 'stackql.io') AS b;
```

```
|---|---|
| a | b |
|---|---|
| 1 | 0 |
|---|---|
```

### Memfilter baris berdasarkan pola nama {#filter-rows-by-a-name-pattern}

Kueri berikut mengembalikan repositori di organisasi GitHub yang namanya diawali dengan `docusaurus-plugin-`:

```sql
SELECT name
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND GLOB('docusaurus-plugin-*', name);
```

Untuk informasi selengkapnya, lihat [https://www.sqlite.org/lang_corefunc.html#glob](https://www.sqlite.org/lang_corefunc.html#glob)
