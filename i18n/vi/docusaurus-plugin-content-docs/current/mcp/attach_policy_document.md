---
title: attach_policy_document
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - mcp
  - attach_policy_document
  - tải tệp lên
  - model context protocol
description: Công cụ MCP nhận nội tuyến một tài liệu chính sách hoặc tài liệu tuân thủ và cung cấp nó dưới dạng tài nguyên MCP chỉ đọc, được công bố khi bật phần mở rộng tệp
image: "/img/stackql-featured-image.png"
---

Nhận một tài liệu chính sách hoặc tài liệu tuân thủ dưới dạng văn bản, chẳng hạn một chính sách OPA/Rego, một bộ biện pháp kiểm soát tuân thủ hoặc một tài liệu GRC khác, và cung cấp nó ở chế độ chỉ đọc dưới dạng tài nguyên MCP `stackql://policies/<id>`, để tác nhân có thể đọc lại tài liệu trong khi đối chiếu hạ tầng đang chạy với nó.  Tài liệu chỉ được lưu trong bộ nhớ của máy chủ.  Có từ StackQL `v1.1.975` trở đi.

Công cụ chỉ được công bố khi máy chủ chạy với [phần mở rộng tệp](/command-line-usage/mcp#file-uploads) được bật (`server.extensions.files.enabled: true`).

Xem thêm:
[[ Tổng quan về MCP ]](/command-line-usage/mcp) [[ Phần mở rộng MCP ]](/command-line-usage/mcp#mcp-extensions) [[ `run_select_query` ]](/mcp/run_select_query)

* * *

## Đầu vào {#inputs}

| Đối số | Bắt buộc | Mô tả |
|--|--|--|
|`document`|Có|Tệp dưới dạng `FileInput` của MCP với các byte nội tuyến: `id`, `mimeType` và `size` là bắt buộc, `data` chứa nội dung được mã hóa base64 (RFC 4648, bảng chữ cái chuẩn, có đệm), còn `name` và `digest` (`{"algorithm": "sha-256", "value": "<base64url, unpadded>"}`) là không bắt buộc.|
|`label`|Không|Tên cho tài liệu.|

<br/>

Các tệp được chấp nhận là `.rego`, `.yaml`, `.yml`, `.json`, `.md`, `.txt` và `.csv`, với kiểu phương tiện dạng văn bản (`text/*`, `application/json`, `application/yaml` hoặc `application/octet-stream` được xét theo nội dung).  Tài liệu phải là văn bản UTF-8 không rỗng và không lớn hơn `server.extensions.files.max_inline_bytes` (theo mặc định là 1 MiB, tối đa 2 MiB).  Thiếu `data`, base64 không hợp lệ, `size` không khớp với số byte đã giải mã, tệp vượt quá giới hạn, hash sai, nội dung nhị phân hoặc tệp rỗng đều trả về lỗi công cụ và không lưu gì cả.

* * *

## Đầu ra {#output}

| Trình hiển thị | Dạng |
|--|--|
| Văn bản + liên kết tài nguyên | Một bản tóm tắt một dòng và một `resource_link` tới `stackql://policies/<id>`, trong đó `<id>` do máy chủ tạo |

<br/>

Đọc lại tài liệu bằng `resources/read` trên URI được trả về.  Tài liệu đã lưu không còn sau khi khởi động lại, và khi vượt quá 100 tài liệu, tài liệu cũ nhất sẽ bị loại bỏ.

* * *

## Kiểm soát {#gating}

Được cho phép ở mọi chế độ máy chủ.  Công cụ không tác động đến tài nguyên đám mây nào và chỉ ghi vào bộ nhớ máy chủ, nên được phân loại như một thao tác đọc.  Bản ghi kiểm tra giữ tên, kiểu phương tiện, kích thước và hash của tài liệu, không bao giờ giữ nội dung.
