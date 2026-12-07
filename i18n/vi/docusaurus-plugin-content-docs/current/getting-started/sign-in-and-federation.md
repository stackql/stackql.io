---
title: Đăng nhập và liên kết danh tính
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - xác thực
  - oauth
  - aws iam identity center
  - sso
  - liên kết danh tính khối lượng công việc
  - github actions oidc
description: "Đăng nhập tương tác vào provider bằng AUTH LOGIN (mã ủy quyền OAuth, AWS IAM Identity Center), hoặc đổi token danh tính khối lượng công việc trong CI và Kubernetes lấy thông tin xác thực đám mây."
image: "/img/stackql-featured-image.png"
---

Xem thêm:  
[[` AUTH `]](/language-spec/auth) [[ Sử dụng provider ]](/getting-started/using-a-provider) [[ Phiên provider ]](/getting-started/provider-sessions)

Hầu hết provider xác thực bằng biến môi trường hoặc tệp khóa, như được mô tả trong [Sử dụng provider](/getting-started/using-a-provider).  Từ `v1.2.1028`, StackQL còn hỗ trợ hai cách xác thực không cần bí mật dài hạn nào trên máy chạy StackQL:

- **Đăng nhập tương tác**, dành cho người dùng tại terminal: [`AUTH LOGIN`](/language-spec/auth) chạy luồng mã ủy quyền OAuth 2.0 cho các API cho phép người dùng đã đăng nhập truy cập, hoặc đăng nhập bằng mã thiết bị của AWS IAM Identity Center (SSO) mà không cần AWS CLI.
- **Liên kết danh tính khối lượng công việc**, dành cho job CI và pod Kubernetes: token danh tính mà nền tảng cấp cho khối lượng công việc được trao đổi lấy thông tin xác thực đám mây ngắn hạn khi một yêu cầu cần đến.

Cả hai đều được cấu hình trong mục của provider trong đối tượng JSON [`--auth`](/command-line-usage/global-flags).

## Đăng nhập OAuth {#oauth-sign-in}

Dùng luồng này khi một API cho phép người dùng đã đăng nhập truy cập.  Đăng ký một ứng dụng khách OAuth công khai với máy chủ ủy quyền của API, bật kiểu trao quyền mã ủy quyền với PKCE S256, và đăng ký chính xác địa chỉ callback `http://127.0.0.1:8765/callback`.  Yêu cầu các phạm vi mà API cần, bao gồm mọi phạm vi mà máy chủ ủy quyền yêu cầu trước khi cấp token làm mới.

1. Đặt các điểm cuối và ID ứng dụng khách vào môi trường:

   ```bash
   export STACKQL_OAUTH_AUTHORIZE_URL='https://issuer.example/authorize'
   export STACKQL_OAUTH_TOKEN_URL='https://issuer.example/token'
   export STACKQL_OAUTH_CLIENT_ID='your-client-id'
   ```

2. Khởi động StackQL trong terminal mà bạn sẽ đăng nhập, thay `myprovider` bằng provider đã cài đặt và `read` bằng các phạm vi mà API cần:

   ```bash
   stackql shell --auth='{
     "myprovider": {
       "type": "interactive",
       "authorization_url_env_var": "STACKQL_OAUTH_AUTHORIZE_URL",
       "token_url_env_var": "STACKQL_OAUTH_TOKEN_URL",
       "client_id_env_var": "STACKQL_OAUTH_CLIENT_ID",
       "redirect_uri": "http://127.0.0.1:8765/callback",
       "scopes": ["read"]
     }
   }'
   ```

3. Chạy `AUTH LOGIN`.  StackQL in ra địa chỉ cần mở và chờ callback tối đa ba phút:

   ```sql
   AUTH LOGIN myprovider INTERACTIVE;
   ```

   ```
   Open this URL to sign in: https://issuer.example/authorize?client_id=your-client-id&code_challenge=...&code_challenge_method=S256&redirect_uri=http%3A%2F%2F127.0.0.1%3A8765%2Fcallback&response_type=code&scope=read&state=...
   ```

   Mở địa chỉ đó trong một trình duyệt trên cùng máy và đăng nhập.  Trình duyệt hiển thị `Callback received. Return to StackQL for the sign-in result.` khi StackQL đã nhận được mã ủy quyền.

4. Chạy truy vấn trên provider trong cùng phiên.  StackQL làm mới token truy cập trước một truy vấn khi cần.

Một truy vấn dùng một token truy cập từ đầu đến cuối.  Nếu token hết hạn trong khi truy vấn đang chạy và không thể được làm mới, hãy đăng nhập lại và chạy lại truy vấn.  Không có lệnh nào để buộc làm mới khi token vẫn còn hiệu lực; để đăng nhập lại, hãy chạy `AUTH REVOKE myprovider;` rồi `AUTH LOGIN myprovider INTERACTIVE;` (máy chủ ủy quyền có thể dùng lại phiên của trình duyệt).

| Trường | Mô tả |
|--|--|
| `type` | `interactive`. |
| `authorization_url`, `authorization_url_env_var` | Điểm cuối ủy quyền, hoặc tên của một biến môi trường chứa điểm cuối đó.  Luồng này cần một trong hai trường. |
| `token_url`, `token_url_env_var` | Điểm cuối token, hoặc tên của một biến môi trường chứa điểm cuối đó. |
| `client_id`, `client_id_env_var` | ID ứng dụng khách, hoặc tên của một biến môi trường chứa ID đó. |
| `client_secret_env_var` | Với một ứng dụng khách bảo mật, tên của một biến môi trường chứa bí mật của ứng dụng khách đó. |
| `redirect_uri`, `redirect_uri_env_var` | Địa chỉ callback, mặc định `http://127.0.0.1:8765/callback`.  Địa chỉ này phải dùng `http`, một địa chỉ IP loopback (`127.0.0.1` hoặc `::1`, không phải tên `localhost`), một cổng tường minh và một đường dẫn, và phải khớp với địa chỉ đã đăng ký với máy chủ ủy quyền.  Mọi trường hợp khác đều thất bại với `OAuth redirect URI must be an HTTP loopback address with an explicit port and callback path`. |
| `scopes`, `scopes_env_var` | Các phạm vi cần yêu cầu, hoặc tên của một biến môi trường chứa các phạm vi đó. |

<br/>

Lần đăng nhập được phiên giữ trong bộ nhớ và kết thúc cùng với tiến trình.

## AWS IAM Identity Center {#aws-iam-identity-center}

StackQL tự chạy quá trình đăng nhập bằng mã thiết bị của IAM Identity Center và ký các yêu cầu AWS bằng thông tin xác thực tạm thời của vai trò của bộ quyền được gán cho người dùng đã đăng nhập.  Không cần AWS CLI.  Bạn cần một bộ quyền cho phép các truy vấn bạn muốn chạy trong tài khoản đích, ví dụ `ec2:DescribeVpcs` cho truy vấn bên dưới.

1. Cấu hình một hồ sơ được đặt tên trong `~/.aws/config`, hoặc trong tệp do `AWS_CONFIG_FILE` chỉ định, với tài khoản, vai trò của bộ quyền, URL cổng truy cập và khu vực Identity Center do quản trị viên AWS của bạn cung cấp:

   ```ini
   [profile engineering]
   sso_session = company
   sso_account_id = 123456789012
   sso_role_name = ReadOnlyAccess
   [sso-session company]
   sso_start_url = https://example.awsapps.com/start
   sso_region = us-east-1
   sso_registration_scopes = sso:account:access
   ```

   Hồ sơ phải tham chiếu đến một phần `[sso-session ...]`.  Một hồ sơ có `sso_start_url` ngay trong chính hồ sơ (dạng cũ) sẽ thất bại với `auth: AWS profile "engineering" uses legacy inline SSO; configure sso_session and a matching [sso-session ...] section`.

2. Khởi động StackQL với hồ sơ được nêu tên trong `aws_profile` (nếu không có trường này, `AWS_PROFILE` chọn hồ sơ).  Hủy thiết lập các biến khóa AWS cho lệnh này để hồ sơ cung cấp thông tin xác thực; hãy dùng một hồ sơ không có khóa tĩnh trong tệp thông tin xác thực dùng chung và không có `credential_process`:

   ```bash
   env -u AWS_ACCESS_KEY_ID -u AWS_SECRET_ACCESS_KEY -u AWS_SESSION_TOKEN \
     stackql shell --auth='{"aws":{"type":"aws_identity_center","aws_profile":"engineering"}}'
   ```

3. Đăng nhập từ cùng shell đó:

   ```sql
   AUTH LOGIN aws INTERACTIVE;
   ```

   ```
   Open this URL to sign in: https://device.sso.us-east-1.amazonaws.com/
   Enter code: ABCD-EFGH
   ```

   Mở địa chỉ, nhập mã và phê duyệt yêu cầu.  Thêm `"open_browser": true` vào mục `aws` để StackQL cũng mở trình duyệt mặc định; StackQL vẫn in ra địa chỉ và mã, và nếu không thể khởi động trình duyệt, StackQL sẽ thông báo điều đó và để bạn tự mở địa chỉ.

4. Truy vấn bằng thông tin xác thực của vai trò.  Khu vực của truy vấn không phụ thuộc vào `sso_region`:

   ```sql
   SELECT vpc_id, cidr_block
   FROM aws.ec2.vpcs
   WHERE region = 'ap-southeast-2';
   ```

Một truy vấn chạy trước khi đăng nhập sẽ thất bại với `AWS IAM Identity Center sign-in required; run AUTH LOGIN aws INTERACTIVE with the selected SSO profile`, mà không bắt đầu đăng nhập.

StackQL lưu thông tin đăng nhập trong thư mục `aws-sso` dưới thư mục gốc ứng dụng ([`--approot`](/command-line-usage/global-flags), mặc định là `.stackql` trong thư mục làm việc).  Một tiến trình StackQL sau đó với cùng thư mục gốc ứng dụng và cấu hình AWS sẽ dùng lại thông tin đăng nhập này, gia hạn thông tin xác thực của vai trò và làm mới token Identity Center khi cần, cho đến khi token không thể làm mới được nữa.  Hãy giữ thư mục gốc ứng dụng trên một hệ thống tệp cục bộ, riêng tư.

Có thể chọn một hồ sơ khác tham chiếu đến cùng `sso_session` trong cùng phiên mà không cần đăng nhập lại:

```sql
SET "$.auth.aws.aws_profile" = 'another-profile';
```

Một hồ sơ tham chiếu đến một `sso_session` khác cần câu lệnh `AUTH LOGIN` riêng.  `AUTH REVOKE aws;` xóa thông tin đăng nhập đã lưu; khi đó truy vấn tiếp theo trả về lỗi yêu cầu đăng nhập, và lần đăng nhập tiếp theo có thể dùng lại phiên AWS của trình duyệt.

## Liên kết danh tính khối lượng công việc {#workload-federation}

Một hệ thống CI hoặc cụm Kubernetes cấp cho khối lượng công việc một token danh tính OpenID Connect.  Khi có đối tượng `federation` trong mục `--auth` của provider, StackQL lấy token đó và trao đổi nó lấy thông tin xác thực ngắn hạn của đám mây đích: một vai trò AWS được đảm nhận, một token truy cập Google Cloud hoặc một token truy cập Microsoft Entra.  Mục này không cần `type`.  Cấu hình đám mây để tin cậy bên phát hành token, giới hạn ở chủ thể và đối tượng nhận của khối lượng công việc.

| Trường | Dùng với | Mô tả |
|--|--|--|
| `source` | mọi mục | Nguồn của token danh tính: `github`, `gitlab`, `bitbucket`, `kubernetes` hoặc `keycloak`. |
| `target` | mọi mục | `aws`, `gcp` hoặc `entra`.  `aws` chỉ hoạt động với các provider ký yêu cầu bằng AWS SigV4, và các provider đó chỉ chấp nhận `aws`. |
| `audience` | `github` | Bắt buộc.  Đối tượng nhận cần yêu cầu từ GitHub, ví dụ `sts.amazonaws.com`. |
| `token_env_var` | `gitlab`, `bitbucket` | Biến môi trường chứa token.  Bắt buộc với `gitlab`; với `bitbucket`, giá trị mặc định là `BITBUCKET_STEP_OIDC_TOKEN`. |
| `token_file`, `token_file_env_var` | `kubernetes` | Tệp token projected, hoặc tên của một biến môi trường chứa đường dẫn của tệp đó.  Tệp được đọc mỗi khi cần một lần trao đổi mới. |
| `issuer_token_url`, `issuer_client_id_env_var`, `issuer_client_secret_env_var`, `issuer_scope` | `keycloak` | Điểm cuối token và thông tin xác thực ứng dụng khách (theo tên biến môi trường) cho kiểu trao quyền thông tin xác thực ứng dụng khách tại bên phát hành. |
| `role_arn`, `role_arn_env_var`, `region`, `session_name` | `target` `aws` | Vai trò cần đảm nhận (hoặc biến chứa ARN của vai trò), khu vực AWS STS và tên phiên vai trò (mặc định `omnisdk`). |
| `google_audience`, `google_service_account` | `target` `gcp` | Tên tài nguyên đầy đủ của workload identity pool provider (bắt buộc), và, không bắt buộc, một tài khoản dịch vụ để mạo danh. |
| `exchange_url` | bất kỳ `target` nào | Thay thế điểm cuối trao đổi token mặc định. |

<br/>

Với `target` `entra`, mục của provider còn cần `client_id` hoặc `client_id_env_var` của đăng ký ứng dụng, và `tenant` hoặc `tenant_env_var` trừ khi đã đặt `exchange_url`.  Phạm vi được yêu cầu mặc định là `https://www.googleapis.com/auth/cloud-platform` với `gcp` và `https://management.azure.com/.default` với `entra`; `scopes` trong mục của provider thay thế giá trị này.

### GitHub Actions {#github-actions}

Trao cho job quyền `id-token: write`, và cấu hình đám mây để tin cậy `https://token.actions.githubusercontent.com` với chủ thể giới hạn ở kho lưu trữ và nhánh hoặc môi trường triển khai của bạn.  StackQL yêu cầu token từ runner.  Job này liệt kê các bucket S3 bằng một vai trò AWS được đảm nhận:

```yaml
jobs:
  inventory:
    runs-on: ubuntu-latest
    permissions:
      id-token: write
      contents: read
    env:
      STACKQL_AWS_ROLE_ARN: arn:aws:iam::123456789012:role/stackql-read-only
    steps:
      - uses: stackql/setup-stackql@v2
      - run: |
          stackql exec --output csv --auth='{"aws":{"federation":{
            "source": "github",
            "audience": "sts.amazonaws.com",
            "target": "aws",
            "role_arn_env_var": "STACKQL_AWS_ROLE_ARN",
            "region": "us-east-1"
          }}}' "SELECT name FROM aws.s3.buckets WHERE region = 'us-east-1'"
```

Bên ngoài runner, hoặc khi không có `id-token: write`, truy vấn thất bại trước khi bất kỳ yêu cầu nào được gửi đến đám mây.

### GitLab CI {#gitlab-ci}

GitLab ghi token vào biến được nêu tên dưới `id_tokens`, với đối tượng nhận mà đám mây mong đợi.  Với Microsoft Entra, đó là `api://AzureADTokenExchange`, và đăng ký ứng dụng cần một thông tin xác thực liên kết cho dự án:

```yaml
inventory:
  id_tokens:
    AZURE_FEDERATION_TOKEN:
      aud: api://AzureADTokenExchange
  script:
    - >
      stackql exec --output csv --auth='{"azure":{
        "client_id_env_var": "AZURE_CLIENT_ID",
        "tenant_env_var": "AZURE_TENANT_ID",
        "federation": {"source": "gitlab", "target": "entra", "token_env_var": "AZURE_FEDERATION_TOKEN"}
      }}' "SELECT name, location FROM azure.resource.resource_groups WHERE subscription_id = '00000000-0000-0000-0000-000000000000'"
```

### Bitbucket Pipelines {#bitbucket-pipelines}

Đặt `oidc: true` cho bước, đăng ký bên phát hành và đối tượng nhận của không gian làm việc trong AWS IAM, và cho phép chủ thể của bước đảm nhận vai trò.  Bitbucket đặt token vào `BITBUCKET_STEP_OIDC_TOKEN`, đây là giá trị mặc định cho nguồn này:

```json
{"aws": {"federation": {"source": "bitbucket", "target": "aws", "role_arn_env_var": "STACKQL_AWS_ROLE_ARN", "region": "us-east-1"}}}
```

### Kubernetes {#kubernetes}

Chạy StackQL trong một pod với tài khoản dịch vụ riêng, và gắn một token tài khoản dịch vụ projected.  Chính sách tin cậy của vai trò AWS phải chấp nhận bên phát hành của cụm, đối tượng nhận `sts.amazonaws.com` và chủ thể `system:serviceaccount:<namespace>:<service-account>`.  Token projected mang đối tượng nhận đó:

```yaml
volumes:
  - name: federation
    projected:
      sources:
        - serviceAccountToken:
            audience: sts.amazonaws.com
            expirationSeconds: 3600
            path: token
```

Gắn volume tại `/var/run/federation` trong container StackQL và trỏ nguồn đến tệp đó:

```json
{"aws": {"federation": {"source": "kubernetes", "token_file": "/var/run/federation/token", "target": "aws", "role_arn_env_var": "STACKQL_AWS_ROLE_ARN", "region": "us-east-1"}}}
```

### Keycloak {#keycloak}

Một bên phát hành như Keycloak có thể cung cấp token thông qua kiểu trao quyền thông tin xác thực ứng dụng khách.  Trong realm, tạo một ứng dụng khách OpenID Connect có bật xác thực ứng dụng khách và vai trò tài khoản dịch vụ, rồi thêm một audience mapper để token truy cập của ứng dụng khách đó mang đối tượng nhận mà đám mây tin cậy.  Với Google Cloud, tạo một workload identity pool provider OIDC cho realm và cho phép principal được ánh xạ truy cập các tài nguyên mà principal đó đọc.  Với ID và bí mật của ứng dụng khách trong `KEYCLOAK_CLIENT_ID` và `KEYCLOAK_CLIENT_SECRET`:

```json
{
  "google": {
    "federation": {
      "source": "keycloak",
      "target": "gcp",
      "issuer_token_url": "https://keycloak.example/realms/demo/protocol/openid-connect/token",
      "issuer_client_id_env_var": "KEYCLOAK_CLIENT_ID",
      "issuer_client_secret_env_var": "KEYCLOAK_CLIENT_SECRET",
      "google_audience": "//iam.googleapis.com/projects/123456789/locations/global/workloadIdentityPools/demo/providers/keycloak"
    }
  }
}
```

Khi đó, một truy vấn như `SELECT name FROM google.storage.buckets WHERE project = 'my-project';` sẽ chạy với token đã trao đổi.  Thêm `google_service_account` để mạo danh một tài khoản dịch vụ thay vì dùng trực tiếp principal liên kết.
