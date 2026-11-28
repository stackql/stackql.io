---
title: JSON
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaris cloud
description: "Fungsi JSON di StackQL: memvalidasi nilai JSON dan mengembalikannya dalam bentuk kanonis yang diminifikasi, dengan menerima input JSON5."
image: "/img/stackql-featured-image.png"
---
Memeriksa bahwa argumennya adalah JSON yang valid dan mengembalikannya dalam bentuk kanonis yang diminifikasi.  Input JSON5, seperti kunci tanpa tanda kutip, diterima dan dikonversi menjadi JSON standar.

Lihat juga:  
[[` SELECT `]](/language-spec/select) [[` JSON_VALID `]](/language-spec/functions/json/json_valid) [[` JSON_PRETTY `]](/language-spec/functions/json/json_pretty)

* * * 

## Sintaksis {#syntax}

```sql
SELECT JSON(json_value) FROM <multipartIdentifier>;
```

## Argumen {#arguments}

__*json_value*__  
String JSON atau JSON5.

## Nilai yang dikembalikan {#return-values}
Mengembalikan string JSON.  Argumen yang bukan JSON atau JSON5 yang valid menghasilkan error; gunakan [`JSON_VALID`](/language-spec/functions/json/json_valid) untuk menguji nilai terlebih dahulu.

* * *

## Contoh {#examples}

### Meminifikasi nilai JSON {#minify-a-json-value}

Spasi kosong dihapus:

```sql
SELECT JSON(' { "a" : [1, 2] } ') AS v;
```

```
|-------------|
|      v      |
|-------------|
| {"a":[1,2]} |
|-------------|
```

### Mengonversi JSON5 ke JSON {#convert-json5-to-json}

Kunci tanpa tanda kutip diberi tanda kutip di hasil:

```sql
SELECT JSON('{a:1}') AS v;
```

```
|---------|
|    v    |
|---------|
| {"a":1} |
|---------|
```

Untuk informasi selengkapnya, lihat [https://www.sqlite.org/json1.html#jmini](https://www.sqlite.org/json1.html#jmini)
