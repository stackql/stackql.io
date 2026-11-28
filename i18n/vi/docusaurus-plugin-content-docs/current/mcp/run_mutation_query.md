---
title: run_mutation_query
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - mcp
  - run_mutation_query
  - model context protocol
description: Công cụ MCP thực thi INSERT, UPDATE, REPLACE hoặc DELETE đối với một provider thông qua StackQL
image: "/img/stackql-featured-image.png"
---

Thực thi `INSERT`, `UPDATE`, `REPLACE` hoặc `DELETE` đối với provider.  **Có tác dụng phụ thực sự** - một lệnh gọi thành công sẽ thay đổi trạng thái đám mây.

Được kiểm soát bởi [chế độ máy chủ](/command-line-usage/mcp#server-modes):

| Chế độ | `INSERT` / `UPDATE` / `REPLACE` | `DELETE` |
|--|--|--|
|`read_only`|bị từ chối|bị từ chối|
|`safe` (mặc định)|cần phê duyệt (elicitation)|cần phê duyệt|
|`delete_safe`|được cho phép|cần phê duyệt|
|`full_access`|được cho phép|được cho phép|

<br/>

:::info

Một payload chứa nhiều câu lệnh được kiểm soát theo câu lệnh có đặc quyền cao nhất trong đó

:::

Khi một thao tác thay đổi dữ liệu cần phê duyệt mà ứng dụng khách không công bố khả năng elicitation của MCP, lệnh gọi sẽ bị từ chối.

Xem thêm:
[[ Tổng quan về MCP ]](/command-line-usage/mcp) [[ `run_lifecycle_operation` ]](/mcp/run_lifecycle_operation) [[ `describe_method` ]](/mcp/describe_method) [[ INSERT trong đặc tả ngôn ngữ ]](/language-spec/insert) [[ DELETE trong đặc tả ngôn ngữ ]](/language-spec/delete)

* * *

## Đầu vào {#inputs}

| Đối số | Bắt buộc | Mô tả |
|--|--|--|
|`sql`|Có|Một câu lệnh `INSERT`, `UPDATE`, `REPLACE` hoặc `DELETE`.|
|`source`|Không|ID mục Query Library khi SQL đến từ [`query_library_get`](/mcp/query_library_get). Chỉ dùng để ghi nhận nguồn; không thay đổi việc thực thi hay phê duyệt.|
|`format`|Không|Định dạng hiển thị văn bản: `markdown` hoặc `json`. Khi không được cung cấp, công cụ dùng thiết lập hiển thị của máy chủ.|

* * *

## Đầu ra {#output}

| Trình hiển thị | Dạng |
|--|--|
| KV | `{messages: [...], timestamp}` - xác nhận đã gửi đi, không phải phần thân phản hồi của API; thêm `rows` khi câu lệnh trả về kết quả |

<br/>

Từ `v1.1.975`, một câu lệnh trả về hàng, chẳng hạn `INSERT ... RETURNING` hoặc một câu lệnh [IaC gốc](/getting-started/native-iac) với `RETURNING *`, sẽ đưa các hàng đó vào `rows`.

* * *

## Câu lệnh IaC gốc {#native-iac-statements}

Khi máy chủ được khởi động với `--preview '{"unstable":true}'`, công cụ này chạy các câu lệnh IaC gốc: `INSERT INTO` và `DELETE FROM stackql_preview.iac.run`, `INSERT INTO stackql_preview.iac.plan` và `UPDATE stackql_preview.iac.recover`.  Các câu lệnh này được kiểm soát theo động từ SQL của chúng như mọi thao tác thay đổi dữ liệu khác.  Khi máy chủ bật [phần mở rộng tác vụ](/command-line-usage/mcp#tasks) và ứng dụng khách khai báo phần mở rộng này, một câu lệnh `INSERT` hoặc `DELETE` đơn lẻ trên `stackql_preview.iac.run` hoặc `INSERT` trên `stackql_preview.iac.plan` sẽ chạy dưới dạng một tác vụ mà ứng dụng khách thăm dò, sau bước phê duyệt nếu có; các lệnh gọi khác là đồng bộ và chịu giới hạn `server.request_timeout`.  Mỗi lệnh gọi công cụ là một phiên mới, vì vậy câu lệnh `SET "$.document_merge" = ...;` mà một quá trình triển khai cần phải nằm trong cùng lô `sql`.

* * *

## Ví dụ {#example}

Hãy thử lời nhắc này với bất kỳ ứng dụng khách MCP nào hỗ trợ elicitation và đã đăng ký máy chủ MCP StackQL:

```
The firewall rule allow-test-old in project my-project  
is no longer needed.  Please remove it.
```

Ứng dụng khách MCP sẽ hiển thị yêu cầu phê duyệt trước khi thao tác xóa được gửi đi, trừ khi máy chủ đang chạy ở chế độ `full_access`.

Đoạn video sau cho thấy luồng elicitation khi máy chủ MCP StackQL đang chạy ở chế độ `safe` mặc định - ứng dụng khách được yêu cầu phê duyệt `DELETE` trước khi bất kỳ thay đổi nào phía đám mây được gửi đi.  Bạn có thể tái hiện điều này trên máy chủ MCP StackQL của riêng bạn bằng [MCP Inspector](https://github.com/modelcontextprotocol/inspector) chính thức thông qua `npx @modelcontextprotocol/inspector`:


<video autoPlay loop muted playsInline style={{width: 'calc(100% - 4rem)', display: 'block', margin: '0 auto', border: 'none', outline: 'none'}}>
  <source src="/img/videos/mcp_inspector_run_mutation_query_web.webm" type="video/webm" />
  <source src="/img/videos/mcp_inspector_run_mutation_query_web.mp4" type="video/mp4" />
</video>
