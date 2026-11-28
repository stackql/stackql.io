---
title: JSON_ARRAY_INSERT
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - kiểm kê đám mây
description: "Hàm JSON_ARRAY_INSERT trong StackQL: chèn các giá trị vào một mảng JSON tại các vị trí cho trước, dịch chuyển các phần tử phía sau."
image: "/img/stackql-featured-image.png"
---
Chèn một hoặc nhiều giá trị vào một mảng JSON tại các vị trí cho trước.  Các phần tử hiện có tại và sau một vị trí dịch sang phải một vị trí; `$[#]` thêm vào cuối mảng.

Xem thêm:  
[[` SELECT `]](/language-spec/select) [[` JSON_INSERT `]](/language-spec/functions/json/json_insert) [[` JSON_ARRAY_LENGTH `]](/language-spec/functions/json/json_array_length)

* * * 

## Cú pháp {#syntax}

```sql
SELECT JSON_ARRAY_INSERT(json_array, path, value [, path, value ...]) FROM <multipartIdentifier>;
```

## Đối số {#arguments}

__*json_array*__  
Một giá trị JSON chứa mảng.

__*path*__  
Đường dẫn JSON của vị trí chèn, ví dụ `$[0]`, `$[1]` hoặc `$[#]` (sau phần tử cuối cùng).

__*value*__  
Giá trị được chèn tại vị trí đó.

## Giá trị trả về {#return-values}
Trả về chuỗi JSON đã được sửa đổi.

* * *

## Ví dụ {#examples}

### Chèn và thêm vào cuối {#insert-and-append}

Lời gọi hàm thứ nhất chèn vào vị trí thứ hai, lời gọi hàm thứ hai thêm vào cuối:

```sql
SELECT JSON_ARRAY_INSERT('[1, 2, 3]', '$[1]', 'x') AS a,
JSON_ARRAY_INSERT('[1, 2, 3]', '$[#]', 'end') AS b;
```

```
|---------------|-----------------|
|       a       |        b        |
|---------------|-----------------|
| [1,"x",2,3]   | [1,2,3,"end"]   |
|---------------|-----------------|
```

### Thêm vào đầu một trường mảng {#prepend-to-an-array-field}

Truy vấn sau thêm một giá trị vào đầu mảng `topics` của mỗi kho lưu trữ trong một tổ chức GitHub:

```sql
SELECT name, JSON_ARRAY_INSERT(topics, '$[0]', 'stackql') AS topics
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Để biết thêm thông tin, hãy xem [https://www.sqlite.org/json1.html#jarrayins](https://www.sqlite.org/json1.html#jarrayins)
