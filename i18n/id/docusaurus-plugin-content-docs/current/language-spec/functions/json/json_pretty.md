---
title: JSON_PRETTY
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaris cloud
description: "Fungsi JSON_PRETTY di StackQL: memformat nilai JSON ke beberapa baris dengan indentasi agar mudah dibaca."
image: "/img/stackql-featured-image.png"
---
Mengembalikan nilai JSON yang diformat ke beberapa baris dengan indentasi, untuk membaca field provider bersarang.

Lihat juga:  
[[` SELECT `]](/language-spec/select) [[` JSON `]](/language-spec/functions/json/json-fn) [[` JSON_EXTRACT `]](/language-spec/functions/json/json_extract)

* * * 

## Sintaksis {#syntax}

```sql
SELECT JSON_PRETTY(json_value [, indent]) FROM <multipartIdentifier>;
```

## Argumen {#arguments}

__*json_value*__  
String JSON.

__*indent*__  
Opsional.  String yang digunakan untuk setiap tingkat indentasi.  Empat spasi jika dihilangkan.

## Nilai yang dikembalikan {#return-values}
Mengembalikan string JSON.  Argumen yang bukan JSON yang valid menghasilkan error.

* * *

## Contoh {#examples}

### Membuat indentasi dengan dua spasi {#indent-with-two-spaces}

Argumen kedua menentukan indentasi:

```sql
SELECT JSON_PRETTY('{"a":[1,2]}', '  ') AS v;
```

```
{
  "a": [
    1,
    2
  ]
}
```

### Membaca field provider bersarang {#read-a-nested-provider-field}

Kueri berikut memformat objek `license` sebuah repositori di organisasi GitHub:

```sql
SELECT name, JSON_PRETTY(license) AS license
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND license IS NOT NULL
LIMIT 1;
```

Untuk informasi selengkapnya, lihat [https://www.sqlite.org/json1.html#jpretty](https://www.sqlite.org/json1.html#jpretty)
