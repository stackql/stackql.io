---
title: IaC gốc (bản xem trước)
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - hạ tầng dưới dạng mã
  - iac
  - trạng thái mong muốn
  - làm hội tụ
  - bản xem trước
description: "Làm hội tụ, xem trước, áp dụng, dỡ bỏ và khôi phục triển khai đám mây từ đặc tả trạng thái mong muốn bằng câu lệnh SQL trên các quan hệ stackql_preview.iac, một tính năng xem trước."
image: "/img/stackql-featured-image.png"
---

Xem thêm:  
[[ Giao dịch ]](/language-spec/transactions) [[ Phiên provider và bí mật ]](/getting-started/provider-sessions) [[` mcp `]](/command-line-usage/mcp) [[ Cờ toàn cục ]](/command-line-usage/global-flags)

StackQL cung cấp một công cụ trạng thái mong muốn dưới dạng các quan hệ SQL trong `stackql_preview.iac`.  Một tập hợp tài nguyên được đặt tên, được khai báo trong một đặc tả tài nguyên JSON hoặc được tạo từ một blueprint tích hợp sẵn, được làm hội tụ bằng `INSERT`, xem trước bằng `SELECT`, dỡ bỏ bằng `DELETE` và khôi phục bằng `UPDATE`.  StackQL ghi lại những tài nguyên mà nó quản lý, cùng danh tính và phần phụ thuộc của chúng, trong một sổ cái cục bộ, và các lần chạy sau trên cùng tập hợp dùng sổ cái đó để cập nhật hoặc xóa đúng các tài nguyên ấy.  Sổ cái lưu quyền sở hữu và tiến độ, không lưu bản sao các thuộc tính của tài nguyên: trạng thái mong muốn được so sánh với trạng thái thực tế của provider ở mỗi lần chạy.

:::caution[Bản xem trước]

IaC gốc là một tính năng xem trước: hành vi, cú pháp và đầu ra có thể thay đổi giữa các bản phát hành mà không báo trước, vì vậy đừng dựa vào nó trong môi trường sản xuất.  Các động từ SQL được mô tả ở đây có từ StackQL `v1.1.975` trở đi.  Các bản phát hành từ `v1.0` đến `v1.1.959` thay vào đó dùng `SELECT` trên `stackql_preview.iac.run` và `stackql_preview.iac.destroy`; cả hai dạng này đều không còn được chấp nhận.

:::

IaC gốc tách biệt với [stackql-deploy](https://stackql-deploy.io/), framework triển khai của StackQL, vốn chạy các truy vấn StackQL thông thường từ một manifest và không giữ trạng thái riêng.

## Bật IaC gốc {#enabling-native-iac}

Các quan hệ chỉ tồn tại khi StackQL được khởi động với tùy chọn chủ động bật bản xem trước.  Nếu không có tùy chọn này, câu lệnh sẽ thất bại với `could not locate table`:

```bash
stackql shell --preview '{"unstable":true}'
```

Cùng cờ này hoạt động với `exec`, `srv` và `mcp`.  Khóa `iacStateRoot` của `--preview` chuyển sổ cái khỏi vị trí mặc định trong thư mục gốc ứng dụng (xem [Sổ cái và vị trí trạng thái](#ledger-and-state-location)):

```bash
stackql shell --preview '{"unstable":true,"iacStateRoot":"/srv/stackql/iac"}'
```

Làm hội tụ, xem trước và dỡ bỏ cũng cần thông tin xác thực cho các provider trong đặc tả, được phân giải như với mọi truy vấn khác.

## Quan hệ và động từ {#relations-and-verbs}

<div className="table-stack-mobile">

| Câu lệnh | Tác dụng |
|--|--|
| `INSERT INTO stackql_preview.iac.run` | Làm hội tụ một tập hợp về trạng thái mong muốn: tạo, cập nhật hoặc giữ nguyên từng tài nguyên. |
| `DELETE FROM stackql_preview.iac.run` | Dỡ bỏ các tài nguyên của tập hợp, dùng danh tính và phần phụ thuộc trong sổ cái.  Các tài nguyên phụ thuộc được xóa trước. |
| `SELECT ... FROM stackql_preview.iac.plan` | Xem trước một lần làm hội tụ: một hàng cho mỗi tài nguyên với hành động dự kiến và một bộ thay đổi.  Đọc sổ cái và trạng thái của provider; không gửi thao tác thay đổi dữ liệu nào và không ghi gì cả. |
| `INSERT INTO stackql_preview.iac.plan` | Áp dụng một bộ thay đổi do một lần xem trước trả về. |
| `UPDATE stackql_preview.iac.recover` | Ghi lại một kết quả đã được người vận hành xác minh cho một mục sổ cái đang chờ xử lý.  Chỉ sổ cái cục bộ; không có lệnh gọi provider. |
| `SELECT ... FROM stackql_preview.iac.ledger` | Đọc danh tính và giai đoạn của tài nguyên.  Không dùng cơ chế khóa, journal hay lệnh gọi provider. |
| `INSERT INTO stackql_preview.iac.run (blueprint, ...)` | Làm hội tụ một blueprint tích hợp sẵn như `aws_vpc_subnet`. |

</div>

<br/>

Mọi động từ khác bị từ chối với một thông báo nêu tên câu lệnh cần dùng, ví dụ `SELECT` từ `run`:

```sql
/*
SELECT * FROM stackql_preview.iac.run WHERE collection = 'demo';
-- FAILS with use INSERT INTO stackql_preview.iac.run to converge or DELETE FROM stackql_preview.iac.run to destroy
*/
```

### Khám phá {#discovery}

`SHOW` và `DESCRIBE` liệt kê các quan hệ và những gì chúng chấp nhận, không cần tập hợp và không thực hiện lệnh gọi provider nào:

```sql
SHOW RESOURCES IN stackql_preview.iac;
```

```
|----------------|------------------------------------|
|      name      |                 id                 |
|----------------|------------------------------------|
| run            | stackql_preview.iac.run            |
|----------------|------------------------------------|
| recover        | stackql_preview.iac.recover        |
|----------------|------------------------------------|
| ledger         | stackql_preview.iac.ledger         |
|----------------|------------------------------------|
| plan           | stackql_preview.iac.plan           |
|----------------|------------------------------------|
| aws_vpc_subnet | stackql_preview.iac.aws_vpc_subnet |
|----------------|------------------------------------|
```

`SHOW METHODS` cho biết các động từ và đầu vào bắt buộc của một quan hệ:

```sql
SHOW METHODS IN stackql_preview.iac.run;
```

```
|------------|------------------------------------|---------|
| MethodName |           RequiredParams           | SQLVerb |
|------------|------------------------------------|---------|
| run        | collection, one of                 | INSERT  |
|            | blueprint/resources/resources_file |         |
|------------|------------------------------------|---------|
| destroy    | collection                         | DELETE  |
|------------|------------------------------------|---------|
```

`SHOW METHODS IN stackql_preview.iac.plan` liệt kê `preview` (`SELECT`, yêu cầu `collection` và `resources`) và `apply` (`INSERT`, yêu cầu `collection` và `change_set`).  `DESCRIBE stackql_preview.iac.plan` liệt kê năm cột xem trước, và `DESCRIBE EXTENDED stackql_preview.iac.aws_vpc_subnet` liệt kê các đầu vào của một blueprint.  `DESCRIBE` trên `run`, `ledger` hoặc `recover` trả lời rằng quan hệ nhận một đặc tả thay vì các cột.

## Quy tắc câu lệnh {#statement-rules}

- Luôn dùng tên đủ điều kiện `stackql_preview.iac.<relation>`.
- Một câu lệnh `INSERT` cần danh sách cột và đúng một hàng `VALUES`.
- Mọi giá trị đều là literal chuỗi hoặc literal số; các biểu thức như `concat(...)` bị từ chối.  JSON được đặt trong một literal chuỗi SQL.  [Biến phiên](/getting-started/session-variables) (`$name`) được phân giải thành literal trước và được chấp nhận.
- `WHERE` chỉ chấp nhận các vị từ `column = literal` được nối bằng `AND`; `LIKE`, `>`, `OR` và `ORDER BY` bị từ chối.
- Với `RETURNING *`, câu lệnh trả về các hàng kết quả.  Nếu không có nó, một lần làm hội tụ hoặc dỡ bỏ vẫn chạy đến khi hoàn tất, không trả về hàng nào, và thất bại nếu có tài nguyên nào thất bại hoặc còn tồn đọng.
- Một tài nguyên thất bại, gặp lỗi hoặc còn tồn đọng làm câu lệnh thất bại, và lệnh `stackql exec` thoát với trạng thái `1`; các hàng chẩn đoán vẫn được trả về với `RETURNING *`.

## Tham số {#parameters}

| Tham số | Được dùng bởi | Quy tắc |
|--|--|--|
| `collection` | mọi câu lệnh | Bắt buộc.  Tiền tố khóa của sổ cái, phạm vi lease và cách các lần chạy sau định địa chỉ cùng các tài nguyên đó. |
| `resources` | `run` `INSERT`, `plan` `SELECT` | Một [đặc tả tài nguyên](#resource-specification) JSON nội tuyến.  Nguồn duy nhất mà một lần xem trước chấp nhận. |
| `resources_file` | `run` `INSERT` | Đường dẫn tới một tệp đặc tả JSON, do tiến trình StackQL đọc. |
| `blueprint` | `run` `INSERT` | Một định danh [blueprint](#blueprints), ví dụ `aws_vpc_subnet`; các đầu vào của nó là các cột bổ sung. |
| `inputs` | `run` `INSERT`, `plan` | Một đối tượng JSON gồm các đầu vào cho liên kết.  Số JSON giữ nguyên độ chính xác; chuỗi là giá trị literal, không phải SQL hay template. |
| `inputs_file` | `run` `INSERT`, `plan` | Đường dẫn tới một tệp chứa cùng đối tượng đó.  Cung cấp `inputs` hoặc `inputs_file`, không cả hai. |
| `state` | mọi câu lệnh | Tên thư mục không bắt buộc, tương đối so với và nằm trong thư mục gốc trạng thái IaC.  Mặc định: chính thư mục gốc. |
| `region` và mọi cột khác | `run`, `plan` | Không được StackQL sử dụng: được chuyển tiếp làm phạm vi thực thi của lần chạy (tham số provider).  Bị `ledger` và `recover` từ chối. |
| `run_id` | `run` | Không bắt buộc.  Khi bị bỏ qua, StackQL gắn cho mỗi lần thực thi một ID duy nhất dạng `<UTC timestamp>-<random>`; một ID tường minh phải là duy nhất trong thư mục trạng thái. |
| `prune` | `run` `INSERT`, `plan` `SELECT` | Không bắt buộc, `0` (mặc định) hoặc `1`.  Với `1`, các tài nguyên được ghi trong sổ cái của tập hợp nhưng không có trong đặc tả sẽ bị xóa.  Xem [Cắt tỉa tài nguyên bị lược bỏ](#pruning-omitted-resources).  Từ `v1.2.1025`. |
| `change_set` | `plan` `INSERT` | Bắt buộc.  Chuỗi `change_set` từ một hàng xem trước. |
| `keys` | `run` `DELETE` | Không bắt buộc.  Một mảng JSON không rỗng gồm các khóa tài nguyên cho thao tác dỡ bỏ một phần, ví dụ `'["aws/ec2/subnet"]'`. |
| `resource_key` | `ledger`, `recover` | Bộ lọc không bắt buộc trên `ledger`; bắt buộc trên `recover`. |
| `version`, `outcome`, `identity` | `recover` | Xem [Khôi phục](#recovery). |

<br/>

Câu lệnh `INSERT INTO stackql_preview.iac.run` cần đúng một trong số `blueprint`, `resources` hoặc `resources_file`.  `SELECT FROM stackql_preview.iac.plan` yêu cầu `collection` và `resources`.  `ledger` chỉ chấp nhận `collection`, `state` và `resource_key`.  `recover` chấp nhận `collection`, `state`, `resource_key` và `version` trong `WHERE`, và chỉ `outcome` và `identity` trong `SET`.

## Đặc tả tài nguyên {#resource-specification}

Một đặc tả là một danh sách JSON gồm các tài nguyên, hoặc một đối tượng có thành viên `resources` là danh sách đó.  Khóa tài nguyên phải là duy nhất.  Mỗi tài nguyên nêu tên provider của nó, địa chỉ `service.resource` mà tài nguyên được tạo thông qua, trường phản hồi chứa danh tính của tài nguyên và tham số yêu cầu dùng danh tính đó để định địa chỉ tài nguyên, cùng với các thuộc tính mong muốn và các phần phụ thuộc vào tài nguyên khác.  Đặc tả sau, từ [các ví dụ omnisdk](https://github.com/stackql-labs/omnisdk/tree/main/cicd/examples/aws-vpc-subnet), khai báo một AWS VPC và một subnet phụ thuộc vào nó:

```json
{
  "resources": [
    {
      "key": "aws/ec2/vpc",
      "provider": "aws",
      "address": "ec2.vpcs",
      "identity": "line_items.VpcId",
      "addressed_by": "VpcId",
      "write_once": {
        "TagSpecification.1.ResourceType": "vpc",
        "TagSpecification.1.Tag.1.Key": "resource-key"
      },
      "desired": {
        "CidrBlock": "10.42.0.0/16",
        "TagSpecification.1.Tag.1.Value": {"from": "self", "attribute": "key"}
      }
    },
    {
      "key": "aws/ec2/subnet",
      "provider": "aws",
      "address": "ec2.subnets",
      "identity": "line_items.SubnetId",
      "addressed_by": "SubnetId",
      "write_once": {
        "TagSpecification.1.ResourceType": "subnet",
        "TagSpecification.1.Tag.1.Key": "resource-key",
        "TagSpecification.1.Tag.1.Value": {"from": "self", "attribute": "key"}
      },
      "desired": {"CidrBlock": "10.42.1.0/24"},
      "inbound": [{"from": "aws/ec2/vpc", "as": "VpcId"}]
    }
  ]
}
```

| Trường | Ý nghĩa |
|--|--|
| `key` | Khóa tài nguyên duy nhất trong tập hợp. |
| `provider`, `address` | Provider và `service.resource` mà tài nguyên được tạo thông qua. |
| `identity` | Trường phản hồi chứa ID của tài nguyên. |
| `addressed_by` | Tham số yêu cầu nhận ID đó cho các thao tác đọc, cập nhật và xóa. |
| `write_once` | Các đầu vào yêu cầu chỉ được gửi khi tài nguyên được tạo. |
| `desired` | Các thuộc tính được duy trì ở mỗi lần làm hội tụ.  Một giá trị có thể là một liên kết có kiểu như `{"from": "self", "attribute": "key"}`, một đầu vào, một giá trị môi trường hoặc thuộc tính của một tài nguyên khác. |
| `inbound` | Phần phụ thuộc: `[{"from": "<key>", "as": "<parameter>"}]` truyền danh tính của tài nguyên `<key>` dưới dạng `<parameter>`, và sắp thứ tự các tài nguyên khi tạo và dỡ bỏ. |

<br/>

Các trường đã ngừng dùng `params` và `correlationParam` bị từ chối.  Định dạng đầy đủ được định nghĩa bởi [omnisdk](https://github.com/stackql-labs/omnisdk).

## Làm hội tụ {#converge}

Một câu lệnh `INSERT` vào `stackql_preview.iac.run` với một tệp đặc tả, tên tập hợp và phạm vi thực thi sẽ làm hội tụ tập hợp:

```sql
INSERT INTO stackql_preview.iac.run (resources_file, collection, state, region)
VALUES ('/path/to/resources.json', 'my-collection', 'demo', 'ap-southeast-2')
RETURNING *;
```

Các hàng kết quả có `key` (`<collection>/<resource_key>`), `status` và `identity`.  Chạy lại cùng câu lệnh sẽ kiểm tra tính lũy đẳng: danh tính không được thay đổi và không có gì bị trùng lặp.  `status = 'applied'` cũng được báo cáo cho một tài nguyên không cần thay đổi.  Hãy tiếp tục làm hội tụ với tài liệu trạng thái mong muốn mới nhất: áp dụng lại một tài liệu cũ hơn là một thay đổi, và có thể yêu cầu xóa các trường mà tài liệu cũ hơn không khai báo.

### Blueprint {#blueprints}

Một blueprint tạo ra một đặc tả từ một vài đầu vào.  `aws_vpc_subnet` là một VPC và một subnet bên trong nó; `region`, `vpc_cidr` và `subnet_cidr` là bắt buộc, còn `vpc_tags` và `subnet_tags` là các đối tượng JSON.  Các khối CIDR của nó là bất biến, vì vậy một thay đổi đối với chúng bị từ chối thay vì thay thế các tài nguyên, và tag được áp dụng khi tạo và không được làm hội tụ:

```sql
INSERT INTO stackql_preview.iac.run (blueprint, collection, region, vpc_cidr, subnet_cidr)
VALUES ('aws_vpc_subnet', 'my-vpc', 'ap-southeast-2', '10.42.0.0/16', '10.42.1.0/24')
RETURNING *;
```

Thiếu một đầu vào sẽ thất bại trước khi bất kỳ thứ gì được gửi đi, ví dụ `omnisdk: vpc_cidr is required`.

## Xem trước và áp dụng {#preview-and-apply}

Một câu lệnh `SELECT` trên `stackql_preview.iac.plan` với một đặc tả nội tuyến sẽ xem trước lần làm hội tụ mà không thay đổi gì:

```sql
SELECT resource_key, action, reason, depends_on, change_set
FROM stackql_preview.iac.plan
WHERE collection = 'my-collection' AND resources = '<inline JSON specification>';
```

`action` là `create`, `update`, `replace`, `no-op` hoặc `unknown` (được báo cáo, ví dụ, cho một tài nguyên phụ thuộc vào một tài nguyên chưa được tạo).  `depends_on` là một mảng JSON.  Mọi hàng đều mang cùng một `change_set`, mà một câu lệnh `INSERT` vào cùng quan hệ sẽ áp dụng:

```sql
INSERT INTO stackql_preview.iac.plan (collection, change_set)
VALUES ('my-collection', '<change_set>')
RETURNING status;
```

- Dùng cùng `collection`, `state`, các cột phạm vi và đầu vào như lần xem trước.
- Bước áp dụng kiểm tra lại kế hoạch dưới lease của tập hợp và bị từ chối vì đã cũ nếu trạng thái đã thay đổi kể từ lần xem trước; hãy xem trước lại.
- Bộ thay đổi là JSON bên trong một literal chuỗi SQL, vì vậy mọi `'` và mọi `\` trong đó phải được nhân đôi.

## Dỡ bỏ {#destroy}

Một câu lệnh `DELETE` từ `stackql_preview.iac.run` với cùng tập hợp, trạng thái và phạm vi như lần làm hội tụ sẽ dỡ bỏ tập hợp, các tài nguyên phụ thuộc trước:

```sql
DELETE FROM stackql_preview.iac.run
WHERE collection = 'my-collection' AND state = 'demo' AND region = 'ap-southeast-2'
RETURNING *;
```

Các hàng kết quả có `key`, `status` và, khi một tài nguyên chưa được dỡ bỏ, `reason`.  Một hàng có `status = 'outstanding'` nghĩa là tài nguyên vẫn còn, và câu lệnh thất bại với `IaC operation did not complete successfully for key <key> (status outstanding); inspect the journal`.

Thêm `keys` chỉ dỡ bỏ các tài nguyên được nêu tên.  Một lựa chọn rỗng là lỗi, và một tài nguyên mà các tài nguyên được giữ lại phụ thuộc vào sẽ không bị xóa:

```sql
DELETE FROM stackql_preview.iac.run
WHERE collection = 'my-collection' AND state = 'demo' AND region = 'ap-southeast-2'
  AND keys = '["aws/ec2/subnet"]'
RETURNING *;
```

Sau khi dỡ bỏ một phần, hãy xóa khai báo của các tài nguyên đã bị xóa khỏi đặc tả trước khi làm hội tụ lại: nếu không [cắt tỉa](#pruning-omitted-resources), bỏ một tài nguyên ra khỏi đặc tả không xóa nó, và áp dụng lại khai báo của nó sẽ tạo lại nó.

## Cắt tỉa tài nguyên bị lược bỏ {#pruning-omitted-resources}

Từ `v1.2.1025`, một lần làm hội tụ cũng có thể xóa những gì đặc tả không còn khai báo.  Truyền toàn bộ trạng thái mong muốn cùng với `prune = 1`.  Sổ cái cung cấp danh tính của từng tài nguyên bị lược bỏ; StackQL làm hội tụ các tài nguyên được giữ lại trước, rồi xóa các tài nguyên bị lược bỏ, các tài nguyên phụ thuộc trước:

```sql
INSERT INTO stackql_preview.iac.run (resources_file, collection, state, region, prune)
VALUES ('/path/to/smaller-collection.json', 'my-collection', 'demo', 'ap-southeast-2', 1)
RETURNING *;
```

Để xem xét các thao tác xóa trước, hãy thêm `prune = 1` vào lần xem trước.  Mỗi tài nguyên bị lược bỏ được trả về với `action = 'delete'` và `reason = 'Omitted from desired state'`, và bộ thay đổi được trả về mang theo phần cắt tỉa, vì vậy việc áp dụng nó bằng `INSERT INTO stackql_preview.iac.plan` sẽ xóa đúng những gì đã được xem trước:

```sql
SELECT resource_key, action, reason, change_set
FROM stackql_preview.iac.plan
WHERE collection = 'my-collection' AND resources = '<inline JSON specification>' AND prune = 1;
```

Thao tác cắt tỉa bị từ chối, trước khi bất kỳ thứ gì bị thay đổi, trong các trường hợp sau:

- Đặc tả rỗng: `omnisdk: pruning requires a nonempty desired state; use Destroy to remove the whole collection`.  Dùng [`DELETE FROM stackql_preview.iac.run`](#destroy) để xóa toàn bộ một tập hợp.
- Một tài nguyên bị lược bỏ không có danh tính đã được xác nhận trong sổ cái, ví dụ sau một lần chạy bị gián đoạn: `omnisdk: cannot prune <key> without a confirmed identity`.  Hãy giải quyết trước bằng [khôi phục](#recovery).
- Một tài nguyên được giữ lại phụ thuộc vào một tài nguyên bị lược bỏ: `omnisdk: cannot prune <key>: retained resource <key> depends on it`.

`prune` chỉ nhận `0` hoặc `1`; mọi giá trị khác thất bại với `IaC prune must be 0 or 1`.  Không truyền `prune` để giữ lại các tài nguyên không có trong đặc tả.

## Sổ cái và vị trí trạng thái {#ledger-and-state-location}

Thư mục gốc trạng thái là `<approot>/iac`, trong đó thư mục gốc ứng dụng mặc định là `.stackql` trong thư mục làm việc của tiến trình StackQL (hoặc giá trị [`--approot`](/command-line-usage/global-flags)); `iacStateRoot` trong `--preview` ghi đè nó.  Sổ cái được lưu trong `<root>/ledger/<collection>/` và journal của các lần chạy trong `<root>/journal/`; với `state = 'demo'`, chúng chuyển sang `<root>/demo/ledger/<collection>/` và `<root>/demo/journal/`.  Giá trị `state` phải là một tên tương đối nằm trong thư mục gốc.  Khi bật [quản lý truy cập](/command-line-usage/access-management), thư mục gốc được phân vùng thêm theo thuộc tính `tenant` hoặc ID principal của bên gọi.  Các đường dẫn tệp (`resources_file`, `inputs_file`, lớp phủ `@file`) tham chiếu đến hệ thống tệp của tiến trình StackQL, mà với máy chủ MCP hoặc máy chủ giao thức wire của PostgreSQL là máy chạy máy chủ.

Truy vấn sau đọc danh tính và giai đoạn của mọi tài nguyên trong một tập hợp:

```sql
SELECT resource_key, identity, phase, version
FROM stackql_preview.iac.ledger
WHERE collection = 'my-collection' AND state = 'demo';
```

Các cột của sổ cái là `address`, `addressed_by`, `collection`, `depends_on`, `identity`, `key`, `phase` (`live` hoặc `pending`), `provider`, `resource_key` và `version`.  `identity` của một hàng `pending` là danh tính đã được commit trước đó, không phải bằng chứng cho thấy thao tác đang chờ đã diễn ra.

Giữ nguyên `collection`, `state`, các cột phạm vi, thư mục gốc trạng thái và mọi [lớp phủ tài liệu](#provider-overlays) cho mọi lần chạy của một triển khai: một vị trí sổ cái khác có thể tạo ra tài nguyên trùng lặp.  Không bao giờ xóa, di chuyển hoặc chỉnh sửa sổ cái hay journal để vượt qua một lỗi, và không bao giờ chuyển sang tên tập hợp mới để né tránh lỗi; hãy kiểm tra các hàng được trả về và journal trước.

## Khôi phục {#recovery}

Một thao tác bị gián đoạn hoặc thất bại có thể để lại một mục sổ cái ở trạng thái `pending`, ví dụ một thao tác tạo có kết quả không xác định hoặc một thao tác xóa mà provider chưa hoàn tất.  Khi một mục đang chờ xử lý, thao tác dỡ bỏ thất bại với `<key> has unresolved intent; recover its outcome before destroying this collection`, và một lần xem trước có bao gồm khóa đó thất bại với `<key> has unresolved intent; recover it before planning`.  Không có gì được tự động thực hiện lại.

1. Đọc mục đó và ghi lại `version` của nó:

   ```sql
   SELECT resource_key, identity, phase, version
   FROM stackql_preview.iac.ledger
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet';
   ```

2. Xác định kết quả thực tế tại provider và xác nhận thao tác không còn đang diễn ra.  Xác minh việc hoàn tất và trạng thái sẵn sàng, không chỉ sự tồn tại; tag không phải là bằng chứng.

3. Ghi lại kết quả với phiên bản từ bước 1 (và `state` nếu triển khai có dùng).  `absent` xóa một thao tác tạo lần đầu chưa được giải quyết:

   ```sql
   UPDATE stackql_preview.iac.recover SET outcome = 'absent'
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet' AND version = '1'
   RETURNING *;
   ```

   `applied` ghi lại một thao tác đã hoàn tất cùng danh tính đã được xác minh của nó:

   ```sql
   UPDATE stackql_preview.iac.recover SET outcome = 'applied', identity = 'subnet-0123456789abcdef0'
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet' AND version = '3'
   RETURNING *;
   ```

4. Chạy lại lần làm hội tụ ban đầu với cùng tập hợp, trạng thái, đầu vào và đặc tả.

`absent` bị từ chối trừ khi mục đó là một thao tác tạo lần đầu không có danh tính trước đó và không có tài nguyên phụ thuộc.  `applied` cần `identity` và không thể thay thế danh tính trước đó.  Các hàng kết quả có `key`, `identity` và `status` (`recovered_absent` hoặc `recovered_applied`).  Một phiên bản đã cũ bị từ chối (`ledger: version conflict: recovery observed 2, current 1`), và một mục không ở trạng thái chờ cũng vậy (`<collection>/<key> is not pending`).  Mỗi lần khôi phục ghi một khẳng định bền vững vào journal.

## Lớp phủ provider {#provider-overlays}

Một triển khai cần thay đổi tài liệu provider, chẳng hạn một route cập nhật mà provider đã phát hành còn thiếu, có thể áp dụng một lớp phủ lên bản tài liệu provider mà phiên sử dụng bằng [`SET "$.document_merge"`](/getting-started/provider-sessions#document-merge) trước khi làm hội tụ:

```sql
SET "$.document_merge" = '@/absolute/path/merge.json';

INSERT INTO stackql_preview.iac.run (collection, region, resources_file, inputs_file)
VALUES ('my-collection', 'ap-southeast-2', '/path/to/resources.json', '/path/to/inputs.json')
RETURNING *;

UNSET "$.document_merge";
```

Lớp phủ có phạm vi phiên, vì vậy một shell được mở lại cần chạy lại `SET` trước khi tiếp tục triển khai.

## Thông qua máy chủ MCP {#through-the-mcp-server}

Khởi động [máy chủ MCP](/command-line-usage/mcp) với tùy chọn chủ động bật bản xem trước, ví dụ `stackql mcp --mcp.server.type=stdio --preview '{"unstable":true}'`.  [`run_select_query`](/mcp/run_select_query) chạy `SELECT` trên `plan` và `ledger`, `SHOW` và `DESCRIBE`; [`run_mutation_query`](/mcp/run_mutation_query) chạy các câu lệnh `INSERT`, `DELETE` và `UPDATE`.  Mỗi lệnh gọi công cụ là một phiên mới, vì vậy hãy đặt `SET "$.document_merge" = ...;` và câu lệnh cần nó trong cùng một lô `sql`.  Chế độ máy chủ quyết định từng lệnh gọi:

| Câu lệnh | Phân loại | `read_only` | `safe` (mặc định) | `delete_safe` | `full_access` |
|--|--|--|--|--|--|
| `SELECT` trên `plan` hoặc `ledger`, `SHOW`, `DESCRIBE` | `select` | cho phép | cho phép | cho phép | cho phép |
| `INSERT INTO` `run` hoặc `plan`, `UPDATE` `recover` | `mutation_create` | từ chối | cần phê duyệt | cho phép | cho phép |
| `DELETE FROM` `run`; `INSERT INTO` `run` có cột `prune` (từ `v1.2.1025`) | `mutation_delete` | từ chối | cần phê duyệt | cần phê duyệt | cho phép |
| Một lô chứa `SET` hoặc `UNSET` | `unknown` | từ chối | cần phê duyệt | cần phê duyệt | cho phép |

<br/>

Làm hội tụ và dỡ bỏ có thể mất nhiều thời gian hơn `request_timeout` của máy chủ.  Khi [phần mở rộng tác vụ](/command-line-usage/mcp#tasks) được bật trên máy chủ và được ứng dụng khách khai báo, một câu lệnh `INSERT` hoặc `DELETE` đơn lẻ trên `stackql_preview.iac.run` hoặc `INSERT` trên `stackql_preview.iac.plan` sẽ chạy dưới dạng một tác vụ với thời gian chờ riêng (mặc định 30 phút); một lô có chứa thêm `SET` sẽ chạy đồng bộ.  Một lần làm hội tụ hoặc dỡ bỏ đã hết thời gian chờ có thể đã thay đổi tài nguyên, vì vậy hãy đọc sổ cái trước khi thử lại.  Khi bật [phần mở rộng skill](/command-line-usage/mcp#skills), máy chủ cũng cung cấp một skill `stackql-iac` mô tả các câu lệnh này cho tác nhân.

## Quyền {#permissions}

Khi [quản lý truy cập](/command-line-usage/access-management) được bật, một lần làm hội tụ cần quyền `execute` trên `host/sql/insert` và `host/iac/run`, một lần dỡ bỏ cần `host/sql/delete` và `host/iac/destroy`, và một lần khôi phục cần `host/sql/update` và `host/iac/recover`, ngoài các quyền được trao cho thao tác provider và thông tin xác thực mà tài nguyên cần.  Một lần làm hội tụ với `prune = 1`, và một câu lệnh `INSERT` vào `plan` áp dụng một bộ thay đổi có cắt tỉa, cũng cần quyền `execute` trên `host/iac/destroy`.

## Khắc phục sự cố {#troubleshooting}

- `'state' must name a directory inside the iac state root`: dùng một tên tương đối không có `..`.
- `ledger accepts collection, state and optional resource_key predicates`: bỏ `region` và các cột phạm vi khác khỏi các truy vấn đọc sổ cái.
- Lỗi thông tin xác thực khi dỡ bỏ: cấu hình `--auth` chỉ được truyền cho provider của tài nguyên đầu tiên trong một lần làm hội tụ hoặc xem trước.  Một lần dỡ bỏ, và các provider sau provider đầu tiên, phân giải thông tin xác thực từ thiết lập riêng của tài liệu provider và từ biến môi trường.
- Một lần chạy thất bại báo cáo rằng các tài nguyên của nó đã được bù trừ và không có tài nguyên nào còn tồn đọng sẽ để lại bản ghi tombstone cho các khóa đó trong sổ cái.  Hãy xác minh các tài nguyên cũ đã không còn tại provider trước khi làm hội tụ lại.
