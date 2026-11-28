---
title: Giao dịch
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - giao dịch
  - begin
  - commit
  - rollback
  - bù trừ
description: "BEGIN, COMMIT và ROLLBACK trong StackQL: nhóm các câu lệnh INSERT của provider để rollback hủy bỏ hoặc xóa tài nguyên chúng sẽ tạo, với journal bền vững, khôi phục và cấu hình theo phiên."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

Nhóm các câu lệnh provider để chúng được commit cùng nhau, hoặc được rollback bằng cách xóa các tài nguyên mà chúng đã tạo.  Có từ StackQL `v1.1.959` trở đi.

Xem thêm:  
[[` INSERT `]](/language-spec/insert) [[` SET `]](/language-spec/set) [[ IaC gốc (bản xem trước) ]](/getting-started/native-iac) [[ Cờ toàn cục ]](/command-line-usage/global-flags)

* * *

## Cú pháp {#syntax}

*beginStatement::=*

<RailroadDiagram
type="begin"
/>

*commitStatement::=*

<RailroadDiagram
type="commit"
/>

*rollbackStatement::=*

<RailroadDiagram
type="rollback"
/>

&nbsp;  
&nbsp;  

```sql
{ BEGIN | START TRANSACTION };
COMMIT;
ROLLBACK;
```

Các API đám mây không có giao dịch riêng, vì vậy StackQL hiện thực giao dịch dưới dạng bù trừ: mọi thao tác thay đổi dữ liệu của provider trong giao dịch được ghi vào một journal bền vững, và `ROLLBACK` hoàn tác các thao tác thay đổi dữ liệu đã thực thi bằng cách gọi thao tác đảo ngược mà provider khai báo (với thao tác tạo, đó là thao tác xóa).  Đây không phải là cơ chế cô lập của cơ sở dữ liệu: các ứng dụng khách khác thấy từng thay đổi ngay khi provider áp dụng nó, và không có cơ chế cô lập nào được mô phỏng cho backend SQL.

Từ `v1.1.959`, mọi giao dịch đều được chạy bởi cơ chế hỗ trợ giao dịch `omnisdk` của công cụ truy vấn mà không cần cấu hình.  Các bộ điều phối giao dịch trước đây và cờ `--acid` đã bị loại bỏ trong bản phát hành đó.

## Hành vi {#behaviour}

Ở chế độ trì hoãn (`lazy`) mặc định, một thao tác thay đổi dữ liệu bên trong giao dịch được đưa vào hàng đợi thay vì được gửi đi, và `ROLLBACK` hủy bỏ hàng đợi, vì vậy các câu lệnh sau không gửi gì đến provider:

```sql
BEGIN;
INSERT INTO google.compute.networks (project, data__name, data__autoCreateSubnetworks)
SELECT 'my-project', 'txn-network-01', false;
ROLLBACK;
```

```
transaction begun: Y2JI4I55B3LQLDIFFS2VUCYNT5
mutating statement queued
Rollback OK
```

- `BEGIN` in ra `transaction begun: <id>`, một thao tác thay đổi dữ liệu được đưa vào hàng đợi in ra `mutating statement queued`, `COMMIT` in ra `transaction committed` và `ROLLBACK` in ra `Rollback OK`.
- Chỉ thao tác tạo mới có thể được commit: một câu lệnh `INSERT` thông qua một phương thức provider có khai báo `inverse` nêu tên phương thức xóa và trường phản hồi xác định tài nguyên được tạo.  `UPDATE`, `DELETE`, `REPLACE` và các thao tác thay đổi dữ liệu khác, cùng một câu lệnh `INSERT` thông qua phương thức không khai báo thao tác đảo ngược, sẽ thất bại trước khi bất kỳ thứ gì được gửi đến provider, tại `COMMIT` ở chế độ `lazy` hoặc khi được thực thi ở chế độ tức thì (`eager`).  Khai báo thao tác đảo ngược là tính năng mới, và hầu hết các phương thức provider đã phát hành chưa có khai báo này, vì vậy hãy kiểm tra provider trước khi dựa vào giao dịch cho provider đó.  Tác giả provider khai báo chúng như được mô tả trong [Phát triển provider StackQL](/developers/developing-stackql-providers#transaction-inverses).
- Ở chế độ `lazy`, các thao tác thay đổi dữ liệu trong hàng đợi được gửi khi `COMMIT`.  Một thao tác đọc, hoặc một câu lệnh có `RETURNING`, trước tiên sẽ gửi các thao tác thay đổi dữ liệu trong hàng đợi để thấy được tác động của chúng.  Ở chế độ `eager`, mỗi thao tác thay đổi dữ liệu được gửi khi được thực thi, và `ROLLBACK` xóa các tài nguyên đã được tạo.  Chế độ được đặt bằng [`$.transaction`](#transaction-configuration), hoặc bằng `rollback_type` trong cờ [`--session`](/command-line-usage/global-flags) (`nop`, giá trị mặc định, chọn `lazy`; `eager` chọn `eager`).
- Bên trong giao dịch, câu lệnh thất bại đầu tiên sẽ kết thúc lô.  Lỗi cú pháp hoặc câu lệnh DDL cục bộ (`CREATE TABLE`, `CREATE VIEW`, `CREATE MATERIALIZED VIEW`) bị từ chối và làm giao dịch bị hủy bỏ; sau đó `COMMIT` bị từ chối cho đến khi `ROLLBACK`.  Bên ngoài giao dịch, DDL cục bộ hoạt động như trước.
- `SET`, `UNSET` và các câu lệnh khác không phải là thao tác đọc hoặc tạo của provider bị từ chối bên trong giao dịch với `statement cannot execute inside a provider transaction`.  Hãy cấu hình phiên trước `BEGIN`.
- Giao dịch lồng nhau bị từ chối, và `COMMIT` hoặc `ROLLBACK` khi không có giao dịch đang mở sẽ thất bại với `no active provider transaction`.
- Lệnh `stackql exec` thoát với trạng thái `1` khi một câu lệnh trong giao dịch thất bại.
- Con trỏ đọc phải được dùng hết trước `COMMIT` hoặc `ROLLBACK`.  Các ứng dụng khách PostgreSQL mở giao dịch một cách ngầm định (SQLAlchemy, psycopg) cần một kết nối `AUTOCOMMIT` để chạy DDL cục bộ.

Journal và các bản ghi giao dịch được lưu cùng trạng thái [IaC gốc](/getting-started/native-iac#ledger-and-state-location) trong `<approot>/iac`: bản ghi giao dịch trong `ledger/<collection>/.transactions/` và journal trong `journal/txn-<id>.jsonl`.

## Trạng thái giao dịch {#transaction-status}

Quan hệ `stackql_preview.txn.status` trả về `id`, `status`, `version` và các thao tác thay đổi dữ liệu `pending` (một mảng JSON) của giao dịch đang mở, và không nhận vị từ nào:

```sql
BEGIN;
SELECT * FROM stackql_preview.txn.status;
ROLLBACK;
```

```
transaction begun: SHFQN2KCDNFPWNN6XXWPC22KX4
|----------------------------|--------|---------|---------|
|             id             | status | version | pending |
|----------------------------|--------|---------|---------|
| SHFQN2KCDNFPWNN6XXWPC22KX4 | active |       4 | null    |
|----------------------------|--------|---------|---------|
Rollback OK
```

## Cấu hình giao dịch {#transaction-configuration}

Theo mặc định, giao dịch dùng tập hợp `sql` trong thư mục gốc trạng thái IaC.  `SET "$.transaction"` thay thế cấu hình cho giao dịch tiếp theo của phiên; giá trị phải là một đối tượng JSON hoàn chỉnh, cần có `collection` và không thể thay đổi khi một giao dịch đang mở:

```sql
SET "$.transaction" = '{"collection": "demo", "mode": "lazy"}';
BEGIN;
SELECT * FROM stackql_preview.txn.status;
COMMIT;
```

| Khóa | Mô tả |
|--|--|
| `collection` | Bắt buộc.  Tập hợp trong sổ cái mà giao dịch ghi lại các tài nguyên của nó. |
| `state` | Thư mục không bắt buộc trong thư mục gốc trạng thái IaC, như với IaC gốc. |
| `mode` | `lazy` hoặc `eager`, ghi đè `rollback_type`. |
| `keys`, `targets` | Định địa chỉ tài nguyên một cách tường minh.  `targets` ánh xạ một quan hệ tới khóa tài nguyên, trường danh tính và tham số định địa chỉ của nó, ví dụ `{"aws.ec2.vpcs": {"key": "vpc", "identity": "VpcId", "addressed_by": "VpcId"}}`.  Chỉ cần khi danh tính của một thao tác tạo không thể suy ra từ thao tác đảo ngược mà provider khai báo. |
| `lease_seconds` | Lease được giữ trên tập hợp.  Mặc định `300`. |
| `timeout_seconds` | Thời gian thực thi tối đa.  Mặc định `900`. |
| `resume_id` | ID của một giao dịch trước đó cần tiếp tục; xem [Khôi phục](#recovery). |

<br/>

`UNSET "$.transaction"` khôi phục các giá trị mặc định.  Không thể dùng bí danh provider (`$.providers`) bên trong giao dịch.

## Khôi phục {#recovery}

Một tiến trình thoát khi đang có giao dịch mở sẽ để lại giao dịch đó trong journal, và lease của nó hết hạn sau `lease_seconds`.  Để hoàn tất giao dịch, hãy kết nối lại, đặt cùng tập hợp và trạng thái với `resume_id`, rồi `BEGIN`; đọc trạng thái trước mọi thao tác khác, rồi `COMMIT` hoặc `ROLLBACK`:

```sql
SET "$.transaction" = '{"collection": "demo", "resume_id": "SHFQN2KCDNFPWNN6XXWPC22KX4"}';
BEGIN;
SELECT * FROM stackql_preview.txn.status;
ROLLBACK;
```

Hãy dừng hoặc cô lập tiến trình trước đó trước: lease không thể ngăn chặn các yêu cầu provider đang được thực hiện.  Không thể tiếp tục một ID giao dịch đã đóng.

Khi kết quả của một thao tác thay đổi dữ liệu không chắc chắn, hãy xác minh trạng thái của provider, rồi ghi lại kết quả bằng `stackql_preview.txn.recover`, truyền `version` của giao dịch lấy từ trạng thái, một mảng JSON `resources` gồm `key`, `outcome` (`applied` hoặc `absent`), `version` đã quan sát được của tài nguyên và, với một thao tác tạo đã được áp dụng, `identity` đã được xác minh, cùng `continue`: `'true'` xác nhận rằng câu lệnh đã hoàn tất, `'false'` hủy bỏ nó để rollback sau đó.  Việc khôi phục không gửi yêu cầu nào đến provider:

```sql
SELECT * FROM stackql_preview.txn.recover
WHERE version = '7'
  AND resources = '[{"key": "item", "outcome": "applied", "version": "2", "identity": "id-0123"}]'
  AND continue = 'false';
ROLLBACK;
```

## Quyền {#permissions}

Khi [quản lý truy cập](/command-line-usage/access-management) được bật, `BEGIN`, `COMMIT` và `ROLLBACK` cần quyền `execute` trên `host/sql/begin`, `host/sql/commit` và `host/sql/rollback`, và các bước kiểm tra quyền sở hữu và quyền được áp dụng cho mọi thao tác trong giao dịch.  Khi không bật, một giao dịch đang mở được gắn với phiên của nó, nhưng một ID giao dịch bền vững không xác lập quyền sở hữu của một người dùng.
