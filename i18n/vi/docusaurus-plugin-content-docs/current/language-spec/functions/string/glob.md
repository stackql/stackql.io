---
title: GLOB
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - kiểm kê đám mây
description: "Hàm GLOB trong StackQL: so khớp một chuỗi với một mẫu ký tự đại diện kiểu Unix, có phân biệt chữ hoa chữ thường."
image: "/img/stackql-featured-image.png"
---
Kiểm tra một chuỗi có khớp với một mẫu dùng ký tự đại diện tên tệp của Unix hay không.  Phép so khớp phân biệt chữ hoa chữ thường: `*` khớp với một dãy ký tự bất kỳ, `?` khớp với một ký tự và `[...]` khớp với một ký tự trong một tập hợp.

Xem thêm:  
[[` SELECT `]](/language-spec/select) [[` REGEXP_LIKE `]](/language-spec/functions/re/regexp_like) [[` INSTR `]](/language-spec/functions/string/instr)

* * * 

## Cú pháp {#syntax}

```sql
SELECT GLOB(pattern, string) FROM <multipartIdentifier>;
```

## Đối số {#arguments}

__*pattern*__  
Mẫu ký tự đại diện.

__*string*__  
Chuỗi được kiểm tra với mẫu.

> Trình phân tích cú pháp StackQL không chấp nhận dạng toán tử `string GLOB pattern`; hãy dùng dạng hàm.

## Giá trị trả về {#return-values}
Trả về một giá trị đúng khi *string* khớp với *pattern*, ngược lại trả về một giá trị sai: `1` hoặc `0` trong một truy vấn không có quan hệ provider, `true` hoặc `false` khi được đánh giá trên các hàng của provider.  Hãy dùng hàm làm điều kiện thay vì so sánh kết quả với một số.

* * *

## Ví dụ {#examples}

### So khớp phân biệt chữ hoa chữ thường {#case-sensitive-matching}

Mẫu thứ hai không khớp vì `GLOB` phân biệt chữ hoa chữ thường:

```sql
SELECT GLOB('*.io', 'stackql.io') AS a, GLOB('*.IO', 'stackql.io') AS b;
```

```
|---|---|
| a | b |
|---|---|
| 1 | 0 |
|---|---|
```

### Lọc hàng theo mẫu tên {#filter-rows-by-a-name-pattern}

Truy vấn sau trả về các kho lưu trữ trong một tổ chức GitHub có tên bắt đầu bằng `docusaurus-plugin-`:

```sql
SELECT name
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND GLOB('docusaurus-plugin-*', name);
```

Để biết thêm thông tin, hãy xem [https://www.sqlite.org/lang_corefunc.html#glob](https://www.sqlite.org/lang_corefunc.html#glob)
