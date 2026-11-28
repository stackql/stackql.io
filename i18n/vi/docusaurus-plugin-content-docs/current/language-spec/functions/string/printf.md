---
title: PRINTF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - kiểm kê đám mây
description: "Hàm PRINTF trong StackQL: định dạng các giá trị thành một chuỗi bằng chuỗi định dạng kiểu printf của C."
image: "/img/stackql-featured-image.png"
---
Định dạng các đối số thành một chuỗi theo một chuỗi định dạng kiểu `printf` của C.

Xem thêm:  
[[` SELECT `]](/language-spec/select) [[` CONCAT `]](/language-spec/functions/string/concat)

* * * 

## Cú pháp {#syntax}

```sql
SELECT PRINTF(format [, value ...]) FROM <multipartIdentifier>;
```

## Đối số {#arguments}

__*format*__  
Một chuỗi định dạng.  Các phép chuyển đổi gồm `%d` (số nguyên), `%f` (dấu phẩy động, ví dụ `%.2f`), `%s` (chuỗi), `%x` (thập lục phân), `%q` (chuỗi đặt trong dấu nháy theo kiểu SQL) và `%%` (một dấu phần trăm nguyên văn), với các cờ, độ rộng và độ chính xác tùy chọn như `%-30s` hoặc `%08d`.

__*value*__  
Các giá trị được thay vào các phép chuyển đổi, theo thứ tự.

> StackQL chỉ chấp nhận `PRINTF`; trình phân tích cú pháp StackQL không chấp nhận bí danh `FORMAT` mà SQLite cũng cung cấp.

## Giá trị trả về {#return-values}
Trả về một chuỗi.

* * *

## Ví dụ {#examples}

### Định dạng số {#format-numbers}

Truy vấn sau làm tròn đến hai chữ số thập phân kèm một dấu phần trăm nguyên văn, đệm số 0 vào trước một số nguyên và in một số ở dạng thập lục phân:

```sql
SELECT PRINTF('%.2f%%', 12.3456) AS pct, PRINTF('%08d', 42) AS padded, PRINTF('%x', 255) AS hex;
```

```
|-----|----------|--------|
| hex |  padded  |  pct   |
|-----|----------|--------|
| ff  | 00000042 | 12.35% |
|-----|----------|--------|
```

### Căn chỉnh cột trong một báo cáo văn bản {#align-columns-in-a-text-report}

Truy vấn sau đệm tên kho lưu trữ đến một độ rộng cố định và căn phải số sao của chúng:

```sql
SELECT PRINTF('%-35s %5d stars', name, stargazers_count) AS line
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Để biết thêm thông tin, hãy xem [https://www.sqlite.org/printf.html](https://www.sqlite.org/printf.html)
