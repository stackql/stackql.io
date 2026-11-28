---
title: JSON
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - kiểm kê đám mây
description: "Hàm JSON trong StackQL: kiểm tra tính hợp lệ của một giá trị JSON và trả về nó ở dạng rút gọn chuẩn tắc, chấp nhận đầu vào JSON5."
image: "/img/stackql-featured-image.png"
---
Kiểm tra đối số có phải là JSON hợp lệ hay không, rồi trả về nó ở dạng chuẩn tắc, rút gọn.  Đầu vào JSON5, chẳng hạn như khóa không có dấu nháy, được chấp nhận và chuyển đổi thành JSON chuẩn.

Xem thêm:  
[[` SELECT `]](/language-spec/select) [[` JSON_VALID `]](/language-spec/functions/json/json_valid) [[` JSON_PRETTY `]](/language-spec/functions/json/json_pretty)

* * * 

## Cú pháp {#syntax}

```sql
SELECT JSON(json_value) FROM <multipartIdentifier>;
```

## Đối số {#arguments}

__*json_value*__  
Một chuỗi JSON hoặc JSON5.

## Giá trị trả về {#return-values}
Trả về một chuỗi JSON.  Một đối số không phải JSON hoặc JSON5 hợp lệ sẽ làm hàm báo lỗi; hãy dùng [`JSON_VALID`](/language-spec/functions/json/json_valid) để kiểm tra giá trị trước.

* * *

## Ví dụ {#examples}

### Rút gọn một giá trị JSON {#minify-a-json-value}

Khoảng trắng được loại bỏ:

```sql
SELECT JSON(' { "a" : [1, 2] } ') AS v;
```

```
|-------------|
|      v      |
|-------------|
| {"a":[1,2]} |
|-------------|
```

### Chuyển đổi JSON5 thành JSON {#convert-json5-to-json}

Khóa không có dấu nháy được đặt trong dấu nháy ở kết quả:

```sql
SELECT JSON('{a:1}') AS v;
```

```
|---------|
|    v    |
|---------|
| {"a":1} |
|---------|
```

Để biết thêm thông tin, hãy xem [https://www.sqlite.org/json1.html#jmini](https://www.sqlite.org/json1.html#jmini)
