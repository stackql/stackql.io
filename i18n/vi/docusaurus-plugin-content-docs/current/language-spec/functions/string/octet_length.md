---
title: OCTET_LENGTH
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - kiểm kê đám mây
description: "Hàm OCTET_LENGTH trong StackQL: số byte trong dạng mã hóa UTF-8 của một chuỗi."
image: "/img/stackql-featured-image.png"
---
Trả về số byte trong dạng mã hóa của một chuỗi, trong khi [`LENGTH`](/language-spec/functions/string/length) đếm số ký tự.

Xem thêm:  
[[` SELECT `]](/language-spec/select) [[` LENGTH `]](/language-spec/functions/string/length)

* * * 

## Cú pháp {#syntax}

```sql
SELECT OCTET_LENGTH(string) FROM <multipartIdentifier>;
```

## Đối số {#arguments}

__*string*__  
Một chuỗi hoặc BLOB.  Số được đo theo dạng văn bản của nó.

## Giá trị trả về {#return-values}
Trả về một số nguyên.  Kết quả là `NULL` nếu *string* là `NULL`.

* * *

## Ví dụ {#examples}

### Ký tự và byte {#characters-and-bytes}

Ký tự có dấu chiếm hai byte trong UTF-8:

```sql
SELECT LENGTH('héllo') AS chars, OCTET_LENGTH('héllo') AS bytes;
```

```
|-------|-------|
| bytes | chars |
|-------|-------|
| 6     | 5     |
|-------|-------|
```

Để biết thêm thông tin, hãy xem [https://www.sqlite.org/lang_corefunc.html#octet_length](https://www.sqlite.org/lang_corefunc.html#octet_length)
