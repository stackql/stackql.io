---
title: JSON_ARRAY
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - kiểm kê đám mây
description: "Hàm JSON_ARRAY trong StackQL: tạo một mảng JSON từ một danh sách giá trị."
image: "/img/stackql-featured-image.png"
---
Trả về một mảng JSON có các phần tử là các đối số của hàm.  Chuỗi trở thành chuỗi JSON, số trở thành số JSON và `NULL` trở thành `null` JSON; một giá trị JSON do hàm JSON khác tạo ra được nhúng dưới dạng JSON thay vì dưới dạng chuỗi.

Xem thêm:  
[[` SELECT `]](/language-spec/select) [[` JSON_OBJECT `]](/language-spec/functions/json/json_object) [[` JSON_GROUP_ARRAY `]](/language-spec/functions/json/json_group_array)

* * * 

## Cú pháp {#syntax}

```sql
SELECT JSON_ARRAY([value, ...]) FROM <multipartIdentifier>;
```

## Đối số {#arguments}

__*value*__  
Không hoặc nhiều giá trị.

## Giá trị trả về {#return-values}
Trả về một chuỗi mảng JSON.

* * *

## Ví dụ {#examples}

### Tạo một mảng từ các literal {#build-an-array-from-literals}

Phần tử cuối cùng được nhúng dưới dạng mảng vì nó đến từ hàm `JSON`:

```sql
SELECT JSON_ARRAY(1, 2.5, 'three', NULL, JSON('[4]')) AS v;
```

```
|----------------------------|
|             v              |
|----------------------------|
| [1,2.5,"three",null,[4]]   |
|----------------------------|
```

### Tạo một mảng từ các cột {#build-an-array-from-columns}

Truy vấn sau trả về tên, số sao và số fork của mỗi kho lưu trữ trong một tổ chức GitHub dưới dạng một mảng:

```sql
SELECT name, JSON_ARRAY(name, stargazers_count, forks_count) AS stats
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Để biết thêm thông tin, hãy xem [https://www.sqlite.org/json1.html#jarray](https://www.sqlite.org/json1.html#jarray)
