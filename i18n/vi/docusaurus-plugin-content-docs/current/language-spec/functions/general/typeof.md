---
title: TYPEOF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - kiểm kê đám mây
description: "Hàm TYPEOF trong StackQL: kiểu lưu trữ của một giá trị, là một trong null, integer, real, text hoặc blob."
image: "/img/stackql-featured-image.png"
---
Trả về kiểu lưu trữ của một giá trị: `null`, `integer`, `real`, `text` hoặc `blob`.  Các trường đối tượng và mảng trong phản hồi của provider được lưu dưới dạng văn bản JSON, vì vậy chúng cho kết quả `text`.

Xem thêm:  
[[` SELECT `]](/language-spec/select) [[ Kiểu dữ liệu ]](/language-spec/data-types) [[` JSON_TYPE `]](/language-spec/functions/json/json_type)

* * * 

## Cú pháp {#syntax}

```sql
SELECT TYPEOF(expression) FROM <multipartIdentifier>;
```

## Đối số {#arguments}

__*expression*__  
Một biểu thức bất kỳ.

## Giá trị trả về {#return-values}
Trả về một chuỗi.

* * *

## Ví dụ {#examples}

### Kiểu của các giá trị literal {#types-of-literal-values}

Mỗi literal cho biết kiểu của chính nó:

```sql
SELECT TYPEOF(42) AS i, TYPEOF(4.2) AS r, TYPEOF('42') AS t, TYPEOF(NULL) AS n, TYPEOF(x'00') AS b;
```

```
|------|---------|------|------|------|
|  b   |    i    |  n   |  r   |  t   |
|------|---------|------|------|------|
| blob | integer | null | real | text |
|------|---------|------|------|------|
```

### Kiểu của các trường provider {#types-of-provider-fields}

Truy vấn sau cho biết kiểu của một trường số nguyên, một trường mảng và một trường đối tượng đôi khi bị thiếu trong các hàng kho lưu trữ GitHub:

```sql
SELECT name,
TYPEOF(stargazers_count) AS stars_type,
TYPEOF(topics) AS topics_type,
TYPEOF(license) AS license_type
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Để biết thêm thông tin, hãy xem [https://www.sqlite.org/lang_corefunc.html#typeof](https://www.sqlite.org/lang_corefunc.html#typeof)
