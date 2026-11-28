---
title: JSON_VALID
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - kiểm kê đám mây
description: "Các hàm JSON_VALID và JSON_ERROR_POSITION trong StackQL: kiểm tra một giá trị có phải là JSON hợp lệ không và xác định vị trí lỗi cú pháp đầu tiên."
image: "/img/stackql-featured-image.png"
---
Kiểm tra một chuỗi có phải là JSON đúng định dạng hay không.  `JSON_ERROR_POSITION` thay vào đó trả về vị trí của lỗi cú pháp đầu tiên.

Xem thêm:  
[[` SELECT `]](/language-spec/select) [[` JSON `]](/language-spec/functions/json/json-fn) [[` JSON_TYPE `]](/language-spec/functions/json/json_type)

* * * 

## Cú pháp {#syntax}

```sql
SELECT JSON_VALID(value) FROM <multipartIdentifier>;
SELECT JSON_ERROR_POSITION(value) FROM <multipartIdentifier>;
```

## Đối số {#arguments}

__*value*__  
Chuỗi cần kiểm tra.

## Giá trị trả về {#return-values}
`JSON_VALID` trả về `1` cho JSON đúng định dạng (RFC 8259) và `0` trong các trường hợp khác, kể cả với JSON5 như khóa không có dấu nháy; kết quả là `NULL` với `NULL`.  `JSON_ERROR_POSITION` trả về `0` cho JSON hợp lệ, nếu không thì trả về vị trí ký tự (đếm từ 1) của lỗi đầu tiên.

* * *

## Ví dụ {#examples}

### Kiểm tra các giá trị {#test-values}

Giá trị thứ hai có một khóa không có dấu nháy, vì vậy nó không phải là JSON hợp lệ:

```sql
SELECT JSON_VALID('{"a": 1}') AS a, JSON_VALID('{a: 1}') AS b, JSON_VALID(NULL) AS c;
```

```
|---|---|------|
| a | b |  c   |
|---|---|------|
| 1 | 0 | null |
|---|---|------|
```

### Xác định vị trí lỗi cú pháp {#locate-a-syntax-error}

Giá trị thứ hai thiếu giá trị sau dấu hai chấm:

```sql
SELECT JSON_ERROR_POSITION('{"a": 1}') AS a, JSON_ERROR_POSITION('{"a": }') AS b;
```

```
|---|---|
| a | b |
|---|---|
| 0 | 6 |
|---|---|
```

Để biết thêm thông tin, hãy xem [https://www.sqlite.org/json1.html#jvalid](https://www.sqlite.org/json1.html#jvalid)
