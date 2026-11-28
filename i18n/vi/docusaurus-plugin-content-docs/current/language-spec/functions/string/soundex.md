---
title: SOUNDEX
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - kiểm kê đám mây
description: "Hàm SOUNDEX trong StackQL: mã Soundex bốn ký tự của một chuỗi, để so khớp các tên phát âm giống nhau."
image: "/img/stackql-featured-image.png"
---
Trả về mã Soundex bốn ký tự của một chuỗi, nhờ đó có thể so khớp các tên phát âm giống nhau trong tiếng Anh, chẳng hạn như `Robert` và `Rupert`.

Xem thêm:  
[[` SELECT `]](/language-spec/select) [[` LOWER `]](/language-spec/functions/string/lower)

* * * 

## Cú pháp {#syntax}

```sql
SELECT SOUNDEX(string) FROM <multipartIdentifier>;
```

## Đối số {#arguments}

__*string*__  
Một chuỗi.

## Giá trị trả về {#return-values}
Trả về một chuỗi bốn ký tự, gồm một chữ cái theo sau là ba chữ số.  Kết quả là `?000` với `NULL` hoặc với một chuỗi không có chữ cái ASCII nào.

* * *

## Ví dụ {#examples}

### So sánh tên theo cách phát âm {#compare-names-by-sound}

`Robert` và `Rupert` có cùng một mã:

```sql
SELECT SOUNDEX('Robert') AS a, SOUNDEX('Rupert') AS b, SOUNDEX('Tymczak') AS c;
```

```
|------|------|------|
|  a   |  b   |  c   |
|------|------|------|
| R163 | R163 | T522 |
|------|------|------|
```

Để biết thêm thông tin, hãy xem [https://www.sqlite.org/lang_corefunc.html#soundex](https://www.sqlite.org/lang_corefunc.html#soundex)
