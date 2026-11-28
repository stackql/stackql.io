---
title: EXP
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaris cloud
description: "Fungsi EXP di StackQL: e (bilangan Euler) dipangkatkan dengan argumen numerik."
image: "/img/stackql-featured-image.png"
---
Mengembalikan *e* (bilangan Euler, kira-kira 2.71828) dipangkatkan dengan argumen numerik.

Lihat juga:  
[[` SELECT `]](/language-spec/select) [[` LN `]](/language-spec/functions/math/logarithmic/ln) [[` POW `]](/language-spec/functions/math/pow)

* * * 

## Sintaksis {#syntax}

```sql
SELECT EXP(numeric_expression) FROM <multipartIdentifier>;
```

## Argumen {#arguments}

__*numeric_expression*__  
Ekspresi dari kategori tipe data numerik eksak atau numerik perkiraan.

## Nilai yang dikembalikan {#return-values}
Mengembalikan bilangan floating point.  Hasilnya `NULL` jika *numeric_expression* adalah `NULL`.

* * *

## Contoh {#examples}

### Nilai eksponensial {#exponential-values}

Kueri berikut mengembalikan *e*, *e* pangkat 0, dan *e* pangkat -1:

```sql
SELECT EXP(1) AS e, EXP(0) AS one, EXP(-1) AS inverse_e;
```

```
|-------------------|---------------------|-----|
|         e         |      inverse_e      | one |
|-------------------|---------------------|-----|
| 2.718281828459045 | 0.36787944117144233 | 1   |
|-------------------|---------------------|-----|
```

Untuk informasi selengkapnya, lihat [https://www.sqlite.org/lang_mathfunc.html#exp](https://www.sqlite.org/lang_mathfunc.html#exp)
