---
title: CONCAT
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - kiểm kê đám mây
description: "Hàm CONCAT trong StackQL: nối số lượng giá trị bất kỳ thành một chuỗi, bỏ qua các đối số NULL."
image: "/img/stackql-featured-image.png"
---
Nối các đối số thành một chuỗi.  Hàm bỏ qua các đối số `NULL`, khác với [toán tử `||`](/language-spec/functions/string/concatenation), toán tử này trả về `NULL` khi một trong hai toán hạng là `NULL`.

Xem thêm:  
[[` SELECT `]](/language-spec/select) [[` CONCAT_WS `]](/language-spec/functions/string/concat_ws) [[ Toán tử nối chuỗi ]](/language-spec/functions/string/concatenation)

* * * 

## Cú pháp {#syntax}

```sql
SELECT CONCAT(value [, value ...]) FROM <multipartIdentifier>;
```

## Đối số {#arguments}

__*value*__  
Một hoặc nhiều biểu thức.  Số được chuyển đổi thành văn bản.

## Giá trị trả về {#return-values}
Trả về một chuỗi.  Nếu mọi đối số đều là `NULL`, kết quả là một chuỗi rỗng.

* * *

## Ví dụ {#examples}

### Bỏ qua các giá trị NULL {#skip-null-values}

Đối số `NULL` không đóng góp gì vào kết quả:

```sql
SELECT CONCAT('stackql', '-', NULL, 'labs') AS v;
```

```
|--------------|
|      v       |
|--------------|
| stackql-labs |
|--------------|
```

### Tạo nhãn từ các cột {#build-a-label-from-columns}

Truy vấn sau gắn cho mỗi kho lưu trữ trong một tổ chức GitHub một nhãn kèm ngôn ngữ chính của nó:

```sql
SELECT name, CONCAT(name, ' (', language, ')') AS label
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Để biết thêm thông tin, hãy xem [https://www.sqlite.org/lang_corefunc.html#concat](https://www.sqlite.org/lang_corefunc.html#concat)
