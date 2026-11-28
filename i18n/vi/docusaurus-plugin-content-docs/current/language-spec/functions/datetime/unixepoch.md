---
title: UNIXEPOCH
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - kiểm kê đám mây
description: "Hàm UNIXEPOCH trong StackQL: chuyển đổi một giá trị thời gian, kèm các bộ điều chỉnh tùy chọn, thành số giây kể từ 1970-01-01 00:00:00 UTC."
image: "/img/stackql-featured-image.png"
---
Trả về một giá trị thời gian dưới dạng số giây kể từ 1970-01-01 00:00:00 UTC (một dấu thời gian Unix), sau khi áp dụng các bộ điều chỉnh nếu có.

Xem thêm:  
[[` SELECT `]](/language-spec/select) [[` DATETIME `]](/language-spec/functions/datetime/datetime-fn) [[` TIMEDIFF `]](/language-spec/functions/datetime/timediff)

* * * 

## Cú pháp {#syntax}

```sql
SELECT UNIXEPOCH(time_value [, modifier ...]) FROM <multipartIdentifier>;
```

## Đối số {#arguments}

__*time_value*__  
Một giá trị thời gian ở bất kỳ định dạng nào mà các hàm ngày giờ chấp nhận, chẳng hạn như `2024-01-01 00:00:00`, một dấu thời gian ISO 8601 như `2024-01-01T00:00:00Z` hoặc `now`.

__*modifier*__  
Các [bộ điều chỉnh ngày](/language-spec/functions/datetime/date_modifiers) tùy chọn, chẳng hạn như `+1 day` hoặc `-365 days`.  Bộ điều chỉnh `subsec` giữ lại phần lẻ của giây.

## Giá trị trả về {#return-values}
Trả về một số nguyên, hoặc một số dấu phẩy động khi dùng `subsec`.  Kết quả là `NULL` đối với giá trị thời gian không hợp lệ.

* * *

## Ví dụ {#examples}

### Chuyển đổi giá trị thời gian {#convert-time-values}

Hai giá trị đầu tiên là cùng một thời điểm ở hai định dạng; giá trị thứ ba cộng thêm một ngày:

```sql
SELECT UNIXEPOCH('2024-01-01 00:00:00') AS a,
UNIXEPOCH('2024-01-01T00:00:00Z') AS b,
UNIXEPOCH('2024-01-01', '+1 day') AS c;
```

```
|------------|------------|------------|
|     a      |     b      |     c      |
|------------|------------|------------|
| 1704067200 | 1704067200 | 1704153600 |
|------------|------------|------------|
```

### Lọc hàng theo tuổi {#filter-rows-by-age}

Truy vấn sau trả về các kho lưu trữ trong một tổ chức GitHub đã nhận push trong năm qua:

```sql
SELECT name
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND UNIXEPOCH(pushed_at) > UNIXEPOCH('now', '-365 days');
```

Để biết thêm thông tin, hãy xem [https://www.sqlite.org/lang_datefunc.html](https://www.sqlite.org/lang_datefunc.html)
