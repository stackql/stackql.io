---
title: CONCAT_WS
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - kiểm kê đám mây
description: "Hàm CONCAT_WS trong StackQL: nối các giá trị thành một chuỗi với dấu phân cách giữa chúng, bỏ qua các giá trị NULL."
image: "/img/stackql-featured-image.png"
---
Nối các đối số đứng sau đối số đầu tiên thành một chuỗi, với đối số đầu tiên được đặt giữa chúng làm dấu phân cách.  Các giá trị `NULL` được bỏ qua cùng với dấu phân cách của chúng.

Xem thêm:  
[[` SELECT `]](/language-spec/select) [[` CONCAT `]](/language-spec/functions/string/concat) [[ Toán tử nối chuỗi ]](/language-spec/functions/string/concatenation)

* * * 

## Cú pháp {#syntax}

```sql
SELECT CONCAT_WS(separator, value [, value ...]) FROM <multipartIdentifier>;
```

## Đối số {#arguments}

__*separator*__  
Chuỗi được đặt giữa các giá trị liên tiếp.

__*value*__  
Một hoặc nhiều biểu thức.  Số được chuyển đổi thành văn bản.

## Giá trị trả về {#return-values}
Trả về một chuỗi.  Kết quả là `NULL` nếu *separator* là `NULL`.

* * *

## Ví dụ {#examples}

### Nối các giá trị bằng dấu phân cách {#join-values-with-a-separator}

Giá trị `NULL` và dấu phân cách đi kèm được bỏ ra:

```sql
SELECT CONCAT_WS('-', 'a', 'b', NULL, 'c') AS v;
```

```
|-------|
|   v   |
|-------|
| a-b-c |
|-------|
```

### Tạo đường dẫn từ các cột {#build-a-path-from-columns}

Truy vấn sau tạo một đường dẫn `owner/repository/branch` cho mỗi kho lưu trữ trong một tổ chức GitHub:

```sql
SELECT CONCAT_WS('/', 'stackql-labs', name, default_branch) AS repo_path
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Để biết thêm thông tin, hãy xem [https://www.sqlite.org/lang_corefunc.html#concat_ws](https://www.sqlite.org/lang_corefunc.html#concat_ws)
