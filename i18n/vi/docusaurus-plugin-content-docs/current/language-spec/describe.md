---
title: DESCRIBE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - kiểm kê đám mây
description: "DESCRIBE trong StackQL: liệt kê các trường của một tài nguyên, hoặc các tham số và kiểu trả về của một phương thức cụ thể, trước khi bạn truy vấn hoặc thay đổi nó."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';
import Tabs from '@theme/Tabs';
import TabItem from '@theme/TabItem';

Mô tả một tài nguyên hoặc một phương thức cụ thể của một tài nguyên.

Xem thêm:
[[ Phân cấp tài nguyên StackQL ]](/getting-started/resource-hierarchy)

* * *

## Cú pháp {#syntax}

*describeStatement::=*

<RailroadDiagram
type="describe"
/>

&nbsp;
&nbsp;

```sql
DESCRIBE [ METHOD ] [ EXTENDED ] <multipartIdentifier> ;
DESC [ EXTENDED ] <multipartIdentifier> ;
```

`DESC` được chấp nhận làm bí danh của `DESCRIBE` khi mô tả một tài nguyên; `DESCRIBE METHOD` yêu cầu từ khóa đầy đủ.

## Phản hồi {#response}

<Tabs
  defaultValue="describe-resource"
  values={[
    { label: 'DESCRIBE', value: 'describe-resource', },
    { label: 'DESCRIBE METHOD', value: 'describe-method', },
  ]
}>
<TabItem value="describe-resource">

| Cột | Mô tả |
| --- | --- |
| `name` | Tên trường |
| `type` | Kiểu dữ liệu (`string`, `integer`, `boolean`, `number`, `object`, `array`) |
| `description` | Mô tả trường (nếu có chỉ định `EXTENDED`) |

</TabItem>
<TabItem value="describe-method">

| Cột | Mô tả |
| --- | --- |
| `name` | Tên trường |
| `type` | Kiểu dữ liệu (`string`, `integer`, `boolean`, `number`, `object`, `array`) |
| `param_type` | `input_required`, `input_optional` hoặc `output` |
| `shape` | Một đối tượng JSON mô tả trường: `type`, và khi áp dụng thì có thêm `format`, `enum`, `wire_name` (tên riêng của API cho trường đó), `child_count`, `properties`, `required` và `items`.  Các đối tượng và mảng lồng nhau được mở rộng một cấp; một nút có lược đồ còn tiếp tục sẽ mang `truncated: true`.  Với `EXTENDED`, có thêm `description` |
| `description` | Mô tả trường (nếu có chỉ định `EXTENDED`) |

</TabItem>
</Tabs>

* * *

## Ví dụ {#examples}

### Câu lệnh `DESCRIBE` cơ bản {#basic-describe-statement}
Chạy một câu lệnh `DESCRIBE` cơ bản để liệt kê các trường trong một tài nguyên từ một phiên đã xác thực.

```sql
-- Show the available fields in a Compute Engine resource
DESCRIBE google.compute.instances;
```

### Câu lệnh `DESCRIBE` mở rộng {#extended-describe-statement}
Chạy một câu lệnh `DESCRIBE` mở rộng để liệt kê các trường trong một tài nguyên cùng mô tả của chúng từ một phiên đã xác thực.

```sql
-- Show the available fields in a Compute Engine resource
DESCRIBE EXTENDED google.compute.instances;
```

### Bí danh `DESC` {#desc-alias}
`DESC` là dạng viết tắt của `DESCRIBE` trên một tài nguyên, có hoặc không có `EXTENDED`.  Câu lệnh này được coi là câu lệnh chỉ đọc ở mọi nơi `DESCRIBE` được coi như vậy, kể cả công cụ `run_select_query` của máy chủ MCP ở chế độ `read_only` và `safe`.

```sql
-- Same result as DESCRIBE EXTENDED google.compute.instances
DESC EXTENDED google.compute.instances;
```

### Câu lệnh `DESCRIBE METHOD` cơ bản {#basic-describe-method-statement}
Kiểm tra chi tiết một phương thức của một tài nguyên. Kết quả bao gồm các tham số đầu vào và các trường phản hồi, với cấp đầu tiên của cấu trúc lồng nhau được hiển thị trong cột `shape`.  Từ `v1.1.959`, `DESCRIBE METHOD` trả về dạng xem có kiểu dữ liệu và chỉ mở rộng một cấp này, đồng thời chỉ đọc các tài liệu provider đã được xác minh mà không gọi API của provider; `EXTENDED` bổ sung phần mô tả.

```sql
-- Show the inputs and outputs for the buckets.get method
DESCRIBE METHOD google.storage.buckets.get;
```

### Câu lệnh `DESCRIBE METHOD` mở rộng {#extended-describe-method-statement}
Chạy một câu lệnh `DESCRIBE METHOD` mở rộng để có thêm mô tả của từng trường bên cạnh dạng dữ liệu.

```sql
-- Show inputs, outputs, and descriptions for the buckets.insert method
DESCRIBE METHOD EXTENDED google.storage.buckets.insert;
```

### Khám phá payload của `INSERT` {#discovering-an-insert-payload}
`DESCRIBE METHOD` là cách chuẩn để tìm hiểu một `INSERT` (hoặc bất kỳ phương thức thay đổi dữ liệu nào) chấp nhận những trường nào. Các trường của phần thân yêu cầu xuất hiện dưới dạng các đầu vào `data__` với kiểu đã khai báo của chúng, và cột `shape` hiển thị cấp đầu tiên của mỗi trường lồng nhau.

```sql
-- See what google.compute.instances.insert accepts
DESCRIBE METHOD EXTENDED google.compute.instances.insert;
```

### Đi sâu vào một trường lồng nhau {#drilling-into-a-nested-field}
Quan hệ `stackql_preview.metadata.method_fields` trả về cùng dạng xem đó nhưng cho phép kiểm soát việc mở rộng, và không cần cờ `--preview`.  Quan hệ này nhận `SELECT *` và yêu cầu các vị từ `provider`, `service`, `resource` và `method`.  Các vị từ không bắt buộc là `path` (đường dẫn phân cách bằng dấu chấm đến trường cần mở rộng, trong đó các phần tử mảng được duyệt ngầm định), `depth` (số cấp cần mở rộng, mặc định `1`, tối đa `32`), `descriptions` (`'true'` để bao gồm phần mô tả), `param_type` (`input`, `output`, `input_required` hoặc `input_optional`) và `include_global` (`'true'` để bao gồm các tham số truy vấn không bắt buộc mà tài liệu provider khai báo ở cấp toàn cục).  Một dạng xem được giới hạn ở 4096 nút lược đồ.  Công cụ MCP [`describe_method`](/mcp/describe_method) nhận các tùy chọn tương tự.

Truy vấn sau mở rộng các cấu hình truy cập của các giao diện mạng của một instance sâu hai cấp, kèm phần mô tả, và chỉ hiển thị các đầu vào của yêu cầu:

```sql
SELECT * FROM stackql_preview.metadata.method_fields
WHERE provider = 'google' AND service = 'compute'
  AND resource = 'instances' AND method = 'insert'
  AND path = 'data__networkInterfaces.accessConfigs'
  AND depth = 2 AND descriptions = 'true' AND param_type = 'input';
```
