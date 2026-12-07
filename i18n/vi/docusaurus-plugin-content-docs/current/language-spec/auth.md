---
title: AUTH
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - auth login
  - auth revoke
  - oauth
  - aws iam identity center
  - sso
description: "AUTH trong StackQL: đăng nhập vào một provider cho phiên hiện tại bằng AUTH LOGIN ... INTERACTIVE, và kết thúc lần đăng nhập bằng AUTH REVOKE."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

Đăng nhập vào một provider cho phiên hiện tại, hoặc kết thúc một lần đăng nhập.  Đăng nhập tương tác có từ StackQL `v1.2.1025` trở đi.

Xem thêm:  
[[ Đăng nhập và liên kết danh tính ]](/getting-started/sign-in-and-federation) [[ Sử dụng provider ]](/getting-started/using-a-provider) [[` SET `]](/language-spec/set)

* * *

## Cú pháp {#syntax}

*authStatement::=*

<RailroadDiagram
type="auth"
/>

&nbsp;  
&nbsp;  

```sql
AUTH LOGIN <provider> [ INTERACTIVE ];
AUTH REVOKE <provider>;
```

__*provider*__  
Tên provider như được dùng trong truy vấn, ví dụ `aws`.  Bắt buộc.

__*INTERACTIVE*__  
Bắt đầu luồng đăng nhập mà mục [`--auth`](/command-line-usage/global-flags) của provider cấu hình, in địa chỉ cần mở (và, với luồng thiết bị, mã cần nhập) ra luồng chẩn đoán, rồi chờ quá trình đăng nhập hoàn tất:

| Mục `--auth` của provider | Luồng |
|--|--|
| `"type": "interactive"` với một URL ủy quyền | Mã ủy quyền OAuth 2.0 với PKCE, được hoàn tất bằng một callback đến một địa chỉ loopback trên máy cục bộ.  Xem [Đăng nhập OAuth](/getting-started/sign-in-and-federation#oauth-sign-in). |
| `"type": "aws_identity_center"` | Ủy quyền thiết bị của AWS IAM Identity Center, được hoàn tất trong bất kỳ trình duyệt nào.  Xem [AWS IAM Identity Center](/getting-started/sign-in-and-federation#aws-iam-identity-center). |

<br/>

`AUTH LOGIN <provider> INTERACTIVE` cho một provider không có mục như vậy sẽ thất bại với `auth: unknown type "interactive"`.  Khi không có `INTERACTIVE`, `AUTH LOGIN <provider>` vẫn bắt đầu đăng nhập bằng mã thiết bị cho một mục `aws_identity_center`; với một mục OAuth hoặc với thông tin xác thực dựa trên khóa, câu lệnh không bắt đầu lần đăng nhập nào và chỉ kiểm tra rằng thông tin xác thực đã cấu hình của provider có thể được tải.

`AUTH REVOKE <provider>` kết thúc lần đăng nhập OAuth mà phiên đang giữ, và với AWS IAM Identity Center thì xóa thông tin đăng nhập đã lưu, nên truy vấn tiếp theo cần một câu lệnh `AUTH LOGIN` mới.  Thông tin xác thực từ biến môi trường hoặc tệp khóa không bị thu hồi: với một tài khoản dịch vụ, câu lệnh thất bại với `service account credentials cannot be revoked through AUTH REVOKE`.

Cả hai câu lệnh đều chạy trong shell tương tác và trong lệnh `stackql exec`.  Lần đăng nhập thuộc về phiên: một lần đăng nhập OAuth kéo dài cho đến khi tiến trình kết thúc, còn một lần đăng nhập AWS IAM Identity Center cũng được lưu dưới thư mục gốc ứng dụng cho các tiến trình sau.  Khi bật [quản lý truy cập](/command-line-usage/access-management), `AUTH LOGIN` và `AUTH REVOKE` bị từ chối; thay vào đó, hãy cấp phát thông tin xác thực provider thông qua cấu hình host.

* * *

## Ví dụ {#examples}

### Đăng nhập vào AWS IAM Identity Center {#sign-in-to-aws-iam-identity-center}

Shell được khởi động với một mục `aws_identity_center` nêu tên một hồ sơ AWS dùng `sso_session`.  `AUTH LOGIN` in ra một địa chỉ xác minh và một mã; sau khi phê duyệt trong trình duyệt, các truy vấn trong cùng shell được ký bằng thông tin xác thực tạm thời của vai trò:

```bash
env -u AWS_ACCESS_KEY_ID -u AWS_SECRET_ACCESS_KEY -u AWS_SESSION_TOKEN \
  stackql shell --auth='{"aws":{"type":"aws_identity_center","aws_profile":"engineering"}}'
```

```sql
AUTH LOGIN aws INTERACTIVE;

SELECT vpc_id, cidr_block
FROM aws.ec2.vpcs
WHERE region = 'ap-southeast-2';
```

Một truy vấn chạy trước khi đăng nhập sẽ thất bại với `AWS IAM Identity Center sign-in required; run AUTH LOGIN aws INTERACTIVE with the selected SSO profile`.

### Kết thúc một lần đăng nhập {#end-a-sign-in}

Sau `AUTH REVOKE`, thông tin đăng nhập AWS đã lưu không còn nữa, nên một truy vấn sau đó sẽ thất bại với lỗi yêu cầu đăng nhập cho đến khi `AUTH LOGIN` được chạy lại:

```sql
AUTH REVOKE aws;
```
