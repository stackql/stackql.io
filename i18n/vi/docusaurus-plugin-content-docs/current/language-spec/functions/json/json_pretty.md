---
title: JSON_PRETTY
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - kiểm kê đám mây
description: "Hàm JSON_PRETTY trong StackQL: định dạng một giá trị JSON trên nhiều dòng có thụt lề để dễ đọc."
image: "/img/stackql-featured-image.png"
---
Trả về một giá trị JSON được định dạng trên nhiều dòng có thụt lề, để đọc các trường provider lồng nhau.

Xem thêm:  
[[` SELECT `]](/language-spec/select) [[` JSON `]](/language-spec/functions/json/json-fn) [[` JSON_EXTRACT `]](/language-spec/functions/json/json_extract)

* * * 

## Cú pháp {#syntax}

```sql
SELECT JSON_PRETTY(json_value [, indent]) FROM <multipartIdentifier>;
```

## Đối số {#arguments}

__*json_value*__  
Một chuỗi JSON.

__*indent*__  
Không bắt buộc.  Chuỗi dùng cho mỗi cấp thụt lề.  Khi bỏ qua, mặc định là bốn dấu cách.

## Giá trị trả về {#return-values}
Trả về một chuỗi JSON.  Một đối số không phải JSON hợp lệ sẽ làm hàm báo lỗi.

* * *

## Ví dụ {#examples}

### Thụt lề bằng hai dấu cách {#indent-with-two-spaces}

Đối số thứ hai xác định cách thụt lề:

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

### Đọc một trường provider lồng nhau {#read-a-nested-provider-field}

Truy vấn sau định dạng đối tượng `license` của một kho lưu trữ trong một tổ chức GitHub:

```sql
SELECT name, JSON_PRETTY(license) AS license
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND license IS NOT NULL
LIMIT 1;
```

Để biết thêm thông tin, hãy xem [https://www.sqlite.org/json1.html#jpretty](https://www.sqlite.org/json1.html#jpretty)
