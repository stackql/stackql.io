---
title: CEIL
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaris cloud
description: "Fungsi CEIL di StackQL: membulatkan argumen numerik ke atas ke bilangan bulat terdekat."
image: "/img/stackql-featured-image.png"
---
Membulatkan argumen numerik ke atas ke bilangan bulat terdekat.  `CEILING` diterima sebagai alias.

Lihat juga:  
[[`SELECT`]](/language-spec/select) 

* * * 

## Sintaksis {#syntax}

```sql
SELECT CEIL(numeric_expression) FROM <multipartIdentifier>;
```

## Argumen {#arguments}

__*numeric_expression*__  
Ekspresi dari kategori tipe data numerik eksak atau numerik perkiraan.

## Nilai yang dikembalikan {#return-values}
Mengembalikan bilangan bulat terkecil yang lebih besar dari atau sama dengan ekspresi numerik yang ditentukan.

* * *

## Contoh {#examples}

### Membulatkan bilangan floating point ke atas ke bilangan bulat terdekat (yang lebih besar) {#round-up-a-floating-point-number-to-the-closest-larger-integer}

```sql
SELECT name, timeCreated,
ceil(julianday('now')-julianday(timeCreated)) as days_since_ceiling
FROM google.storage.buckets WHERE project = 'stackql';
```
