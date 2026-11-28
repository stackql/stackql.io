---
title: JSON_QUOTE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - kiểm kê đám mây
description: "Hàm JSON_QUOTE trong StackQL: chuyển đổi một giá trị SQL thành dạng biểu diễn JSON, đặt chuỗi trong dấu nháy và thoát các ký tự đặc biệt."
image: "/img/stackql-featured-image.png"
---
Chuyển đổi một giá trị SQL thành dạng biểu diễn JSON của nó: chuỗi được đặt trong dấu nháy kép với các ký tự đặc biệt được thoát, số được trả về dưới dạng số JSON và `NULL` dưới dạng `null` JSON.

Xem thêm:  
[[` SELECT `]](/language-spec/select) [[` QUOTE `]](/language-spec/functions/string/quote) [[` JSON_OBJECT `]](/language-spec/functions/json/json_object)

* * * 

## Cú pháp {#syntax}

```sql
SELECT JSON_QUOTE(value) FROM <multipartIdentifier>;
```

## Đối số {#arguments}

__*value*__  
Một chuỗi, số hoặc `NULL`.

## Giá trị trả về {#return-values}
Trả về một giá trị JSON dưới dạng chuỗi.

* * *

## Ví dụ {#examples}

### Đặt giá trị trong dấu nháy dưới dạng JSON {#quote-values-as-json}

Các dấu nháy kép bên trong được thoát:

```sql
SELECT JSON_QUOTE('say "hi"') AS a, JSON_QUOTE(3.5) AS b, JSON_QUOTE(NULL) AS c;
```

```
|--------------|-----|------|
|      a       |  b  |  c   |
|--------------|-----|------|
| "say \"hi\"" | 3.5 | null |
|--------------|-----|------|
```

Để biết thêm thông tin, hãy xem [https://www.sqlite.org/json1.html#jquote](https://www.sqlite.org/json1.html#jquote)
