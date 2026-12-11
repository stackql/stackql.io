---
title: StackQL Workbench
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - stackql workbench
  - ứng dụng máy tính để bàn
  - trình soạn thảo truy vấn
  - ide sql
  - trò chuyện
  - tác nhân AI
  - mcp
  - github copilot
description: StackQL Workbench là ứng dụng máy tính để bàn cho Windows và macOS, gồm giao diện trò chuyện, trình khám phá provider, trình soạn thảo truy vấn, Query Library và nhật ký hoạt động.
image: "/img/workbench/workbench-chat-chart.png"
slug: /workbench
---

StackQL Workbench là một ứng dụng máy tính để bàn cho Windows và macOS, chạy trên công cụ `stackql` được cài đặt trên cùng máy. Ứng dụng có hai cách làm việc với provider: một giao diện trò chuyện, trong đó một mô hình viết và chạy các câu lệnh StackQL dưới các cơ chế kiểm soát an toàn của công cụ truy vấn, và một trình soạn thảo truy vấn kèm trình khám phá provider cho các câu lệnh do bạn tự viết. Cả hai đều hiển thị mọi câu lệnh dưới dạng SQL và ghi câu lệnh đó vào nhật ký hoạt động.

Workbench được cài đặt bởi các trình cài đặt MSI cho Windows và PKG cho macOS của StackQL, bên cạnh tệp nhị phân `stackql`. Mã nguồn nằm trong [stackql/stackql-workbench](https://github.com/stackql/stackql-workbench) trên GitHub (giấy phép MIT).

## Cài đặt {#installing}

Workbench không có trình cài đặt riêng. Cài đặt StackQL bằng tệp MSI hoặc PKG từ [trang cài đặt](/installing-stackql) và Workbench sẽ được cài đặt cùng với StackQL.

| Nền tảng | Trình cài đặt | Những gì Workbench cần |
|---|---|---|
| Windows x64 và arm64 | `stackql_windows_amd64.msi` hoặc `stackql_windows_arm64.msi`, cài đặt `stackql-workbench.exe` bên cạnh `stackql.exe`, kèm các lối tắt **StackQL Workbench** trong menu Start và trên màn hình nền. Gói Chocolatey cài đặt cùng tệp MSI này. | Runtime Microsoft Edge WebView2, là một phần của Windows 11 và có trên hầu hết các máy Windows 10. Nếu thiếu runtime này, Workbench sẽ báo khi khởi động, kèm liên kết đến hướng dẫn cài đặt của Microsoft. |
| macOS, Apple Silicon và Intel | `stackql_darwin_multiarch.pkg`, cài đặt `StackQL Workbench.app` vào `/Applications` và `stackql` vào `/usr/local/bin` | macOS 13 trở lên. Trên macOS cũ hơn, PKG chỉ cài đặt `stackql`. |

Các tệp nén ZIP, Homebrew, tập lệnh cài đặt PowerShell và các gói Linux chỉ cài đặt `stackql`. Các trình cài đặt có kèm Workbench kể từ StackQL [v1.1.959](https://github.com/stackql/stackql/releases/tag/v1.1.959). [v1.2.1028](https://github.com/stackql/stackql/releases/tag/v1.2.1028) đi kèm Workbench 0.2.0.

Workbench dùng công cụ truy vấn được cài đặt cùng với nó: `stackql.exe` trong cùng thư mục trên Windows, `/usr/local/bin/stackql` trên macOS. Một đường dẫn được đặt trong **Settings** sẽ thay thế công cụ này. Ứng dụng đã cài đặt không dùng biến môi trường `STACKQL_BIN`, và thanh trạng thái sẽ cho biết điều đó khi biến này được đặt.

## Cửa sổ ứng dụng {#the-window}

Workbench mở ở phần trò chuyện. Menu bên chuyển giữa **Chat**, **Explorer**, **Library** và **Activity**, và mở **Settings**. Thanh menu (**File**, **Edit**, **View**, **Query**, **Providers**, **Help**) lặp lại các mục đó, và **View** đặt chủ đề: sáng, tối hoặc theo thiết lập hệ thống.

Thanh trạng thái hiển thị trạng thái của công cụ truy vấn, phiên bản của nó và địa chỉ listener giao thức wire Postgres của nó trên `127.0.0.1`. Nhấp vào địa chỉ sẽ sao chép một chuỗi kết nối, `postgres://stackql@127.0.0.1:<port>/stackql?sslmode=disable`, mà bất kỳ ứng dụng khách Postgres nào trên cùng máy cũng có thể dùng trong khi Workbench đang chạy. Nhấp vào trạng thái sẽ hiển thị tệp nhị phân của công cụ truy vấn, thư mục dữ liệu của nó và nút **Restart**.

Workbench kết nối với công cụ truy vấn qua hai kênh riêng biệt. Trình khám phá và trình soạn thảo truy vấn gửi câu lệnh đến [`stackql srv`](/command-line-usage/srv) bằng giao thức wire Postgres trên `127.0.0.1`. Phần trò chuyện đi qua [máy chủ MCP](/command-line-usage/mcp) của công cụ truy vấn, `stackql mcp`, bằng stdio. Workbench tự khởi động và dừng cả hai tiến trình; không tiến trình nào tồn tại lâu hơn ứng dụng.

## Trò chuyện {#chat}

Đặt câu hỏi về các provider của bạn bằng ngôn ngữ thông thường. Trợ lý khám phá những gì provider cung cấp, viết các câu lệnh StackQL và chạy chúng thông qua [Công cụ MCP](/mcp) của công cụ truy vấn, rồi trả lời.

![Một lượt trò chuyện trong StackQL Workbench được trả lời bằng biểu đồ cột](/img/workbench/workbench-chat-chart.png)

Ngoài câu trả lời, một lượt có thể hiển thị:

- **Các bước**: những gì trợ lý đã làm trong quá trình trả lời, mỗi lệnh gọi công cụ kèm SQL hoặc đối số, số hàng và thời lượng của lệnh gọi đó. Danh sách mở ra trong khi lượt đang chạy và thu gọn lại khi lượt kết thúc. Dòng đầu danh sách cho biết lượng token mà lượt đã dùng theo báo cáo của nhà cung cấp mô hình: số token đầu vào, bao nhiêu token trong số đó được đọc từ cache lời nhắc và số token đầu ra.
- **Tập kết quả**: các hàng làm cơ sở cho câu trả lời, dưới dạng bảng. Nhấp vào một cột để sắp xếp theo cột đó. Các nút điều khiển trên thẻ hiển thị câu lệnh, tải các hàng xuống dưới dạng CSV hoặc mở chúng trong lưới kết quả của trình khám phá.
- **Biểu đồ**: hãy yêu cầu một biểu đồ, một đồ thị hoặc một xu hướng và trợ lý sẽ vẽ một biểu đồ từ kết quả: biểu đồ cột, đường, vùng, tròn hoặc phân tán. **Chart** và **Table** chuyển đổi giữa hai dạng xem của cùng các hàng.

![Các bước của một lượt trò chuyện đang mở, với câu lệnh SQL mà trợ lý đã chạy và bảng kết quả](/img/workbench/workbench-chat-steps.png)

Các chip phía trên một lượt cho biết backend và mô hình mà lượt đó đã dùng, chế độ an toàn và, với một tác nhân được ủy thác, các công cụ mà tác nhân đó được cung cấp. Một câu lệnh thất bại trên đường đến câu trả lời không được liệt kê trong cuộc trò chuyện: trợ lý sửa câu lệnh đó rồi tiếp tục, và lỗi được ghi vào nhật ký của ứng dụng (**Help -> Show Log File**). Dạng xem [Hoạt động](#activity) liệt kê mọi câu lệnh mà trợ lý đã chạy, dù thất bại hay không. Dưới một cuộc trò chuyện trống, Workbench gợi ý các câu hỏi lấy từ các mục [Query Library](#query-library) cho những provider bạn đã cài đặt.

### Backend mô hình {#model-backends}

Phần trò chuyện cần một backend mô hình. Trình khám phá, trình soạn thảo truy vấn, thư viện và nhật ký hoạt động vẫn dùng được khi không có backend. Lần đầu bạn gửi tin nhắn khi chưa đặt backend, thiết lập backend mô hình sẽ mở ra (**File -> Model Backend...**).

| Backend | Đăng nhập | Ghi chú |
|---|---|---|
| GitHub Copilot | Thông tin đăng nhập mà GitHub Copilot CLI đã có trên máy này. Cài đặt CLI và chạy `copilot login` một lần. Workbench không bao giờ thấy thông tin đăng nhập này. | Các yêu cầu được tính vào gói Copilot của bạn. **List models** hiển thị từng mô hình cùng chi phí của một yêu cầu. CLI chỉ được trao các công cụ mà công cụ truy vấn cung cấp, không gì khác: không có shell và không có quyền truy cập tệp. |
| Gemini | Khóa API | **List models** đọc các mô hình mà khóa có thể dùng. |
| Anthropic | Khóa API | Như trên. |
| OpenAI-compatible | Khóa API, hoặc không cần khóa với máy chủ cục bộ | Bao gồm OpenAI và các máy chủ suy luận cục bộ hiện thực Chat Completions API. Đặt URL cơ sở của máy chủ. |

Khóa API được lưu trong chuỗi khóa của hệ điều hành (Windows Credential Manager, Chuỗi khóa của macOS), mỗi backend một khóa, và không bao giờ được ghi vào tệp thiết lập hoặc hiển thị trong ứng dụng. Với một backend dùng khóa API, các truy vấn độc lập mà mô hình yêu cầu trong cùng một bước sẽ chạy đồng thời.

Backend GitHub Copilot có một thiết lập thử nghiệm, tắt theo mặc định, cho phép tác nhân giao các phần của một yêu cầu trải rộng trên nhiều provider, dịch vụ hoặc tài nguyên cho các tác nhân con. Một tác nhân con nhận cùng các công cụ của công cụ truy vấn và cùng chế độ an toàn, ngoài ra không có gì khác.

![Phần backend mô hình trong thiết lập của StackQL Workbench](/img/workbench/workbench-settings-model-backend.png)

### Chế độ an toàn và phê duyệt {#safety-modes-and-approvals}

Chế độ an toàn được chọn bên cạnh hộp tin nhắn và được chuyển đến máy chủ MCP của công cụ truy vấn làm [chế độ máy chủ](/command-line-usage/mcp#server-modes) của máy chủ đó. Công cụ truy vấn phân loại từng câu lệnh và thực thi chế độ; Workbench không chạy bộ phân loại riêng.

| Chế độ | `SELECT` và siêu dữ liệu | `INSERT`, `UPDATE`, `REPLACE` | `DELETE` | `EXEC` |
|---|---|---|---|---|
| Read only | chạy | bị từ chối | bị từ chối | bị từ chối |
| Safe (mặc định) | chạy | cần phê duyệt | cần phê duyệt | cần phê duyệt |
| Delete safe | chạy | chạy | cần phê duyệt | cần phê duyệt |
| Full access | chạy | chạy | chạy | chạy |

Với một backend dùng khóa API, câu lệnh cần phê duyệt sẽ xuất hiện dưới dạng thẻ phê duyệt trên bước đã đề xuất câu lệnh đó, kèm SQL chính xác, và chỉ chạy nếu bạn phê duyệt. GitHub Copilot CLI không chuyển tiếp yêu cầu phê duyệt của công cụ truy vấn, nên với backend đó, câu lệnh cần phê duyệt sẽ bị công cụ truy vấn từ chối thay vì được hỏi ý kiến bạn. Các câu lệnh không cần phê duyệt vẫn chạy.

## Trình khám phá và trình soạn thảo truy vấn {#explorer-and-query-editor}

Dạng xem **Explorer** chứa cây provider, trình soạn thảo truy vấn và lưới kết quả.

![Trình khám phá của StackQL Workbench với provider github được mở rộng, một truy vấn trong trình soạn thảo và kết quả của truy vấn đó](/img/workbench/workbench-explorer.png)

Cây liệt kê các provider đã cài đặt và, dưới mỗi provider, các dịch vụ, tài nguyên, trường và phương thức của provider đó. Một phương thức hiển thị động từ SQL của nó (`SELECT`, `INSERT`, `UPDATE`, `DELETE`, `EXEC`) cùng **Inputs**, với các đầu vào bắt buộc được đánh dấu, và **Outputs**. Cây được đọc từ công cụ truy vấn bằng các câu lệnh `SHOW` và `DESCRIBE` khi bạn mở rộng nó. Một provider có phiên bản mới hơn trong registry mang dấu **UPDATE**. Từ trình khám phá, bạn cũng có thể:

- thêm một provider từ registry (**Providers -> Add from Registry...**), hoặc cập nhật một provider từ menu ngữ cảnh của nó
- chuyển đến một tài nguyên theo tên bằng **Go to Resource** (Ctrl+P), hoặc lọc cây
- tạo một câu lệnh từ menu ngữ cảnh của một tài nguyên (**Generate SELECT**) hoặc của một phương thức (**Generate SELECT statement**, **Generate INSERT statement** và các mục tương tự). Câu lệnh mở trong một tab trình soạn thảo mới dưới dạng template, với `<name>` ở chỗ cần giá trị, và không được chạy
- chạy `DESCRIBE EXTENDED` trên một tài nguyên, chèn tên trường vào trình soạn thảo hoặc sao chép tên đủ điều kiện

Trình soạn thảo có các tab, tô sáng cú pháp SQL và tự động hoàn thành tên provider, dịch vụ, tài nguyên và trường dựa trên những gì trình khám phá đã tải. **Run** (Ctrl+Enter) chạy lần lượt từng câu lệnh trong trình soạn thảo; Ctrl+Shift+Enter chạy vùng chọn hoặc câu lệnh tại vị trí con trỏ. Lịch sử câu lệnh liệt kê những gì bạn đã chạy, mới nhất trước, và mở một câu lệnh trong tab mới. **Copy as CLI** sao chép một lệnh `stackql exec` cho câu lệnh, dành cho PowerShell trên Windows và shell POSIX trên macOS.

Trong lưới kết quả, nhấp vào một cột để sắp xếp theo cột đó. Các giá trị JSON lồng nhau mở trong một trình xem ô hỗ trợ định dạng dễ đọc và sao chép. Một kết quả có thể được xuất dưới dạng CSV hoặc JSON, hoặc được sao chép dưới dạng bảng Markdown. **Messages** hiển thị các thông báo của công cụ truy vấn cho câu lệnh; đây là nơi xuất hiện lý do mà provider đưa ra cho một kết quả rỗng. Công cụ truy vấn không thể hủy một câu lệnh đang chạy, nên một truy vấn dài sẽ có nút **Stop waiting**, và câu lệnh vẫn có thể hoàn tất trong công cụ truy vấn.

## Query Library {#query-library}

Dạng xem **Library** liệt kê các mục của [Query Library StackQL](pathname:///docs/query-library/), được nhóm theo trường hợp sử dụng, có tìm kiếm và tùy chọn chỉ hiển thị các mục có provider đã được cài đặt. Một mục hiển thị mô tả, các provider, các giá trị cần điền, truy vấn và các biến thể của mục đó. **Open in editor** mở câu lệnh trong một tab trình soạn thảo mới, với `{{name}}` ở chỗ cần điền giá trị. Không có gì được điền sẵn hay được chạy.

![Query Library trong StackQL Workbench với một mục đang mở](/img/workbench/workbench-library.png)

Thư viện được tải từ kho lưu trữ của Query Library và được lưu vào cache; khi không truy cập được kho lưu trữ, bản sao trong cache sẽ được hiển thị và được đánh dấu là bản cache.

## Hoạt động {#activity}

Dạng xem **Activity** liệt kê mọi câu lệnh được chạy từ trình soạn thảo và mọi lệnh gọi công cụ mà trợ lý đã thực hiện, mới nhất trước, kèm thời gian, người chạy (**You** hoặc **Agent**), chế độ an toàn, câu lệnh, thời lượng, số hàng và kết quả (đã chạy, thất bại, bị từ chối, được phê duyệt, không được phê duyệt hoặc đã ngừng chờ). Danh sách có thể được lọc theo người chạy câu lệnh và theo kết quả, và danh sách đang hiển thị có thể được lưu dưới dạng JSONL.

![Nhật ký hoạt động của StackQL Workbench](/img/workbench/workbench-activity.png)

Các mục của trợ lý đến từ [nhật ký kiểm tra](/command-line-usage/mcp#audit-log) MCP của công cụ truy vấn, nên kết quả là quyết định của chính công cụ truy vấn. Nhật ký kiểm tra không có số hàng, nên các hàng của tác nhân không hiển thị số hàng.

## Thông tin xác thực {#credentials}

Thông tin xác thực provider là các biến môi trường mà công cụ truy vấn đọc, giống như với lệnh `stackql`. Xem tài liệu của từng provider để biết các biến mà provider đó cần. Workbench hiển thị những biến nào đã được đặt và không bao giờ hiển thị giá trị của chúng.

- **Windows**: công cụ truy vấn nhận các biến của tài khoản người dùng của bạn và của máy. Một biến được đặt trong khi Workbench đang mở, bằng `setx` hoặc trong thiết lập hệ thống, sẽ được dùng sau khi chọn **Providers -> Reload Credentials**, thao tác này khởi động lại công cụ truy vấn. Không cần đóng Workbench.
- **macOS**: một ứng dụng được khởi động từ Finder hoặc Dock không thấy các biến được export trong tệp profile của shell, vì vậy hãy dùng tệp thông tin xác thực.

Tệp thông tin xác thực được đặt trong **Settings -> Credentials file** và được truyền cho công cụ truy vấn bằng cờ [`--env.file`](/command-line-usage/global-flags). Tệp dotenv nhận một `KEY=VALUE` trên mỗi dòng, nên một giá trị trải trên nhiều dòng, chẳng hạn khóa tài khoản dịch vụ Google, sẽ khiến công cụ truy vấn dừng khi khởi động với lỗi `expected KEY=VALUE on line N`. Hãy đặt giá trị như vậy trên một dòng, hoặc dùng tệp `.json`, `.yaml` hoặc `.toml` chứa một ánh xạ phẳng từ tên sang giá trị. Lưu thiết lập này sẽ khởi động lại công cụ truy vấn.

## Thiết lập {#settings}

**Settings** (Ctrl+,) có hai phần. Mọi đường dẫn đều có thể được nhập hoặc chọn bằng **Browse**.

- **Engine**: vị trí của `stackql`, thư mục dữ liệu của công cụ truy vấn và tệp thông tin xác thực. Thư mục dữ liệu là nơi công cụ truy vấn lưu các provider đã tải xuống. Theo mặc định, đó là `.stackql` trong thư mục chính của bạn, cũng là thư mục mà lệnh `stackql` dùng, nên một provider được tải xuống ở bên này sẽ dùng được ở bên kia. Khi lưu thiết lập của công cụ truy vấn, công cụ này sẽ khởi động lại.
- **Model backend**: xem [Backend mô hình](#model-backends).

Workbench không ghi gì vào thư mục cài đặt của nó. Ứng dụng lưu trạng thái theo từng người dùng:

| Nội dung | Windows | macOS |
|---|---|---|
| Thiết lập, lịch sử câu lệnh, nhật ký kiểm tra của tác nhân và nhật ký của ứng dụng | `%APPDATA%\io.stackql.workbench` | `~/Library/Application Support/io.stackql.workbench` |
| Biểu tượng provider và Query Library được lưu trong cache | `%LOCALAPPDATA%\io.stackql.workbench` | `~/Library/Caches/io.stackql.workbench` |
| Các provider do công cụ truy vấn tải xuống | `%USERPROFILE%\.stackql` | `~/.stackql` |

## Phím tắt {#keyboard-shortcuts}

Trên macOS, dùng Cmd thay cho Ctrl.

| Phím tắt | Hành động |
|---|---|
| Ctrl+N | Cuộc trò chuyện mới |
| Ctrl+1, Ctrl+2, Ctrl+3, Ctrl+4 | Chat, Explorer, Activity, Library |
| Ctrl+P | Chuyển đến một tài nguyên |
| Ctrl+B | Hiện hoặc ẩn menu bên |
| Ctrl+T | Tab trình soạn thảo mới |
| Ctrl+Enter | Chạy |
| Ctrl+Shift+Enter | Chạy vùng chọn hoặc câu lệnh hiện tại |
| Ctrl+, | Settings |

Hãy gửi issue và yêu cầu tính năng đến [stackql/stackql-workbench](https://github.com/stackql/stackql-workbench/issues), cũng có thể mở từ **Help -> Report an Issue**.
