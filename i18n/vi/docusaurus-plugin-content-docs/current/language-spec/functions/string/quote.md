---
title: QUOTE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - kiểm kê đám mây
description: "Hàm QUOTE trong StackQL: văn bản literal SQL của một giá trị, với chuỗi trong dấu nháy đơn và các dấu nháy bên trong được nhân đôi."
image: "/img/stackql-featured-image.png"
---
Trả về văn bản của một giá trị dưới dạng literal SQL: chuỗi được đặt trong dấu nháy đơn với các dấu nháy đơn bên trong được nhân đôi, số được trả về nguyên dạng và `NULL` được trả về dưới dạng từ `NULL`.

Xem thêm:  
[[` SELECT `]](/language-spec/select) [[` JSON_QUOTE `]](/language-spec/functions/json/json_quote)

* * * 

## Cú pháp {#syntax}

```sql
SELECT QUOTE(value) FROM <multipartIdentifier>;
```

## Đối số {#arguments}

__*value*__  
Một giá trị bất kỳ.

## Giá trị trả về {#return-values}
Trả về một chuỗi.

* * *

## Ví dụ {#examples}

### Đặt giá trị trong dấu nháy dưới dạng literal SQL {#quote-values-as-sql-literals}

Truy vấn sau đặt trong dấu nháy một chuỗi chứa dấu nháy đơn, một số và `NULL`:

```sql
SELECT QUOTE('it''s') AS s, QUOTE(42) AS n, QUOTE(NULL) AS z;
```

```
|---------|----|------|
|    s    | n  |  z   |
|---------|----|------|
| 'it''s' | 42 | NULL |
|---------|----|------|
```

Để biết thêm thông tin, hãy xem [https://www.sqlite.org/lang_corefunc.html#quote](https://www.sqlite.org/lang_corefunc.html#quote)
