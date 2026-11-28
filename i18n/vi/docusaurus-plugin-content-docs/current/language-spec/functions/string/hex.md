---
title: HEX
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - kiểm kê đám mây
description: "Hàm HEX trong StackQL: biểu diễn thập lục phân chữ hoa của các byte trong một giá trị."
image: "/img/stackql-featured-image.png"
---
Trả về các byte của một giá trị dưới dạng chuỗi thập lục phân chữ hoa.  Số được chuyển đổi sang dạng văn bản trước, vì vậy `HEX(255)` mã hóa các ký tự `255`, không phải số nguyên.

Xem thêm:  
[[` SELECT `]](/language-spec/select) [[` PRINTF `]](/language-spec/functions/string/printf) [[ MD5 ]](/language-spec/functions/hash/md5)

* * * 

## Cú pháp {#syntax}

```sql
SELECT HEX(value) FROM <multipartIdentifier>;
```

## Đối số {#arguments}

__*value*__  
Một chuỗi, số hoặc BLOB.

## Giá trị trả về {#return-values}
Trả về một chuỗi.  `HEX(NULL)` trả về một chuỗi rỗng.

* * *

## Ví dụ {#examples}

### Mã hóa giá trị dưới dạng thập lục phân {#encode-values-as-hexadecimal}

Truy vấn sau mã hóa một chuỗi và một số:

```sql
SELECT HEX('stackql') AS h, HEX(255) AS n;
```

```
|----------------|--------|
|       h        |   n    |
|----------------|--------|
| 737461636B716C | 323535 |
|----------------|--------|
```

Để biết thêm thông tin, hãy xem [https://www.sqlite.org/lang_corefunc.html#hex](https://www.sqlite.org/lang_corefunc.html#hex)
