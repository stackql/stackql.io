---
title: UNICODE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - kiểm kê đám mây
description: "Hàm UNICODE trong StackQL: điểm mã Unicode của ký tự đầu tiên trong một chuỗi."
image: "/img/stackql-featured-image.png"
---
Trả về điểm mã Unicode dạng số của ký tự đầu tiên trong một chuỗi.

Xem thêm:  
[[` SELECT `]](/language-spec/select) [[` CHAR `]](/language-spec/functions/string/char)

* * * 

## Cú pháp {#syntax}

```sql
SELECT UNICODE(string) FROM <multipartIdentifier>;
```

## Đối số {#arguments}

__*string*__  
Một chuỗi.

## Giá trị trả về {#return-values}
Trả về một số nguyên.  Kết quả là `NULL` với `NULL` hoặc một chuỗi rỗng.

* * *

## Ví dụ {#examples}

### Điểm mã của ký tự đầu tiên {#code-point-of-the-first-character}

Truy vấn sau trả về điểm mã của `S` và `é`:

```sql
SELECT UNICODE('StackQL') AS a, UNICODE('é') AS b;
```

```
|----|-----|
| a  |  b  |
|----|-----|
| 83 | 233 |
|----|-----|
```

Để biết thêm thông tin, hãy xem [https://www.sqlite.org/lang_corefunc.html#unicode](https://www.sqlite.org/lang_corefunc.html#unicode)
