---
title: TYPEOF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaris cloud
description: "Fungsi TYPEOF di StackQL: tipe penyimpanan suatu nilai, salah satu dari null, integer, real, text, atau blob."
image: "/img/stackql-featured-image.png"
---
Mengembalikan tipe penyimpanan suatu nilai: `null`, `integer`, `real`, `text`, atau `blob`.  Field objek dan array dari respons provider disimpan sebagai teks JSON, sehingga melaporkan `text`.

Lihat juga:  
[[` SELECT `]](/language-spec/select) [[ Tipe data ]](/language-spec/data-types) [[` JSON_TYPE `]](/language-spec/functions/json/json_type)

* * * 

## Sintaksis {#syntax}

```sql
SELECT TYPEOF(expression) FROM <multipartIdentifier>;
```

## Argumen {#arguments}

__*expression*__  
Ekspresi apa pun.

## Nilai yang dikembalikan {#return-values}
Mengembalikan string.

* * *

## Contoh {#examples}

### Tipe nilai literal {#types-of-literal-values}

Setiap literal melaporkan tipenya sendiri:

```sql
SELECT TYPEOF(42) AS i, TYPEOF(4.2) AS r, TYPEOF('42') AS t, TYPEOF(NULL) AS n, TYPEOF(x'00') AS b;
```

```
|------|---------|------|------|------|
|  b   |    i    |  n   |  r   |  t   |
|------|---------|------|------|------|
| blob | integer | null | real | text |
|------|---------|------|------|------|
```

### Tipe field provider {#types-of-provider-fields}

Kueri berikut menunjukkan tipe field bilangan bulat, field array, dan field objek yang terkadang tidak ada di baris repositori GitHub:

```sql
SELECT name,
TYPEOF(stargazers_count) AS stars_type,
TYPEOF(topics) AS topics_type,
TYPEOF(license) AS license_type
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Untuk informasi selengkapnya, lihat [https://www.sqlite.org/lang_corefunc.html#typeof](https://www.sqlite.org/lang_corefunc.html#typeof)
