---
title: describe_method
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - mcp
  - describe_method
  - model context protocol
description: Công cụ MCP trả về hợp đồng I/O có kiểu cho một phương thức truy cập StackQL, với lược đồ lồng nhau được mở rộng theo độ sâu hoặc đường dẫn
image: "/img/stackql-featured-image.png"
---

Trả về hợp đồng I/O có kiểu cho một phương thức truy cập: các đầu vào của nó, gồm cả các trường phần thân yêu cầu, và các trường phản hồi của mỗi hàng.  Đây là nơi tác nhân lấy tên cột: mỗi hàng mang một `param_type` là `input_required` (một vị từ `WHERE` bắt buộc, khớp chính xác), `input_optional` hoặc `output` (một trường mà `SELECT` hoặc `RETURNING` có thể tham chiếu).  Một tài nguyên không có một danh sách trường duy nhất, vì mỗi phương thức trả về dạng riêng của nó, nên hãy gọi công cụ này cho phương thức đã chọn từ [`list_methods`](/mcp/list_methods) trước truy vấn đầu tiên nhắm vào phương thức đó.

Từ `v1.1.959`, kết quả theo mặc định ở dạng nông: các đối tượng và mảng lồng nhau được mở rộng một cấp, kèm số lượng nút con và dấu cắt bớt ở những chỗ lược đồ còn tiếp tục, và phần mô tả được lược bỏ.  Dùng `depth` và `path` để đi sâu vào một trường lồng nhau, và `descriptions` để bao gồm phần mô tả của trường.  Việc khám phá đọc các tài liệu provider đã được xác minh và không thực hiện lệnh gọi API provider nào.  Trong các bản phát hành trước, công cụ luôn trả về hợp đồng đầy đủ, ở dạng mở rộng.

Xem thêm:
[[ Tổng quan về MCP ]](/command-line-usage/mcp) [[ `list_methods` ]](/mcp/list_methods) [[ `run_select_query` ]](/mcp/run_select_query)

* * *

## Đầu vào {#inputs}

| Đối số | Bắt buộc | Mô tả |
|--|--|--|
|`provider`|Có|Tên provider.|
|`service`|Có|Dịch vụ thuộc provider đó.|
|`resource`|Có|Tài nguyên thuộc `provider.service`.|
|`method`|Có|Tên phương thức do [`list_methods`](/mcp/list_methods) trả về.|
|`depth`|Không|Số cấp lược đồ lồng nhau cần mở rộng.  Mặc định `1`, tối đa `32`.|
|`path`|Không|Một đường dẫn phân cách bằng dấu chấm tới một trường lồng nhau cần mở rộng thay cho toàn bộ hợp đồng, ví dụ `data__networkInterfaces.accessConfigs`.  Các phần tử mảng được duyệt qua một cách ngầm định.|
|`descriptions`|Không|`true` bao gồm phần mô tả của trường.  Mặc định `false`.|
|`param_type`|Không|Chỉ trả về các trường `input`, `output`, `input_required` hoặc `input_optional`.|
|`include_global`|Không|`true` bao gồm các điều khiển truy vấn không bắt buộc mà một tài liệu provider khai báo ở cấp toàn cục thay vì cho từng phương thức.  Mặc định `false`.|
|`format`|Không|Định dạng hiển thị văn bản: `markdown` hoặc `json`.  Khi bỏ qua, dùng thiết lập hiển thị của máy chủ.|

<br/>

Mỗi kết quả được giới hạn ở 4096 nút lược đồ; kết quả lớn hơn thất bại với lỗi yêu cầu `path` hoặc `depth` hẹp hơn.  Kết quả tương tự cũng có trong SQL thông qua [`DESCRIBE METHOD`](/language-spec/describe) và quan hệ `stackql_preview.metadata.method_fields`.

<br/>

:::info

Định danh không được chứa khoảng trắng, dấu chấm phẩy hoặc dấu gạch chéo ngược; đầu vào như vậy bị từ chối trước khi bất kỳ câu lệnh nào được tạo.  Từ `v1.2.1025`, tên provider cũng không được chứa dấu nháy, dấu backtick, dấu gạch chéo hoặc `..`, và bị từ chối với `forbidden characters in provider`.

:::

* * *

## Đầu ra {#output}

| Trình hiển thị | Dạng |
|--|--|
| KV | Một hàng cho mỗi trường đầu vào và đầu ra: tên, kiểu, `param_type` (`input_required`, `input_optional` hoặc `output`), `shape` (một tập con của JSON Schema với thuộc tính hoặc phần tử, giá trị enum, định dạng, tên wire, số lượng nút con và dấu cắt bớt) và, khi có `descriptions`, phần mô tả |

* * *

## Kiểm soát {#gating}

Được cho phép ở mọi chế độ máy chủ.  Chỉ đọc.

* * *

## Ví dụ {#example}

Hãy thử lời nhắc này với bất kỳ ứng dụng khách MCP nào đã đăng ký máy chủ MCP StackQL:

```
Show me everything I need to know to call the insert method  
on Google Compute networks -- required parameters,  
optional parameters, and the request body shape.
```

Dưới đây là một ví dụ trong Claude Desktop:

<video autoPlay loop muted playsInline style={{maxWidth: '600px', width: '100%', display: 'block', margin: '0 auto', border: 'none', outline: 'none'}}>
  <source src="/img/videos/claude_desktop_mcp_describe_method_web.webm" type="video/webm" />
  <source src="/img/videos/claude_desktop_mcp_describe_method_web.mp4" type="video/mp4" />
</video>
