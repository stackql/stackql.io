---
title: TIMEDIFF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - kiểm kê đám mây
description: "Hàm TIMEDIFF trong StackQL: hiệu giữa hai giá trị thời gian dưới dạng chuỗi năm, tháng, ngày và giờ kèm dấu cộng hoặc trừ."
image: "/img/stackql-featured-image.png"
---
Trả về hiệu giữa hai giá trị thời gian dưới dạng chuỗi có dạng `(+|-)YYYY-MM-DD HH:MM:SS.SSS`, tức là lượng thời gian phải cộng vào giá trị thứ hai để đạt được giá trị thứ nhất.

Xem thêm:  
[[` SELECT `]](/language-spec/select) [[` JULIANDAY `]](/language-spec/functions/datetime/julianday) [[` UNIXEPOCH `]](/language-spec/functions/datetime/unixepoch)

* * * 

## Cú pháp {#syntax}

```sql
SELECT TIMEDIFF(time_value1, time_value2) FROM <multipartIdentifier>;
```

## Đối số {#arguments}

__*time_value1*__  
Giá trị thời gian muộn hơn, ở bất kỳ định dạng nào mà các hàm ngày giờ chấp nhận.

__*time_value2*__  
Giá trị thời gian sớm hơn.

## Giá trị trả về {#return-values}
Trả về một chuỗi, mang dấu âm khi *time_value1* sớm hơn *time_value2*.  Kết quả là `NULL` đối với giá trị thời gian không hợp lệ.

* * *

## Ví dụ {#examples}

### Hiệu giữa các giá trị thời gian {#differences-between-time-values}

Phần tháng phụ thuộc vào lịch, vì vậy hiệu theo chiều ngược lại không có cùng độ lớn:

```sql
SELECT TIMEDIFF('2024-03-01', '2024-01-15') AS a,
TIMEDIFF('2024-01-15', '2024-03-01') AS b,
TIMEDIFF('2024-01-01 12:00:00', '2024-01-01 09:30:15') AS c;
```

```
|--------------------------|--------------------------|--------------------------|
|            a             |            b             |            c             |
|--------------------------|--------------------------|--------------------------|
| +0000-01-15 00:00:00.000 | -0000-01-17 00:00:00.000 | +0000-00-00 02:29:45.000 |
|--------------------------|--------------------------|--------------------------|
```

### Tuổi của một tài nguyên {#age-of-a-resource}

Truy vấn sau cho biết mỗi kho lưu trữ trong một tổ chức GitHub nhận lần push cuối cùng bao lâu sau khi được tạo:

```sql
SELECT name, TIMEDIFF(pushed_at, created_at) AS active_for
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Để biết thêm thông tin, hãy xem [https://www.sqlite.org/lang_datefunc.html](https://www.sqlite.org/lang_datefunc.html)
