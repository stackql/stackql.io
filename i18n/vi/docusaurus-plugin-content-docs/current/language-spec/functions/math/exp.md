---
title: EXP
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - kiểm kê đám mây
description: "Hàm EXP trong StackQL: e (số Euler) lũy thừa một đối số dạng số."
image: "/img/stackql-featured-image.png"
---
Trả về *e* (số Euler, xấp xỉ 2.71828) lũy thừa một đối số dạng số.

Xem thêm:  
[[` SELECT `]](/language-spec/select) [[` LN `]](/language-spec/functions/math/logarithmic/ln) [[` POW `]](/language-spec/functions/math/pow)

* * * 

## Cú pháp {#syntax}

```sql
SELECT EXP(numeric_expression) FROM <multipartIdentifier>;
```

## Đối số {#arguments}

__*numeric_expression*__  
Một biểu thức thuộc nhóm kiểu dữ liệu số chính xác hoặc số gần đúng.

## Giá trị trả về {#return-values}
Trả về một số dấu phẩy động.  Kết quả là `NULL` nếu *numeric_expression* là `NULL`.

* * *

## Ví dụ {#examples}

### Giá trị hàm mũ {#exponential-values}

Truy vấn sau trả về *e*, *e* lũy thừa 0 và *e* lũy thừa -1:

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

Để biết thêm thông tin, hãy xem [https://www.sqlite.org/lang_mathfunc.html#exp](https://www.sqlite.org/lang_mathfunc.html#exp)
