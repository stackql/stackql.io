---
title: WITH (CTE)
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - kiểm kê đám mây
description: "WITH trong StackQL: định nghĩa biểu thức bảng chung (CTE), tức các tập kết quả tạm thời có tên, có phạm vi trong câu lệnh SELECT theo sau chúng."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

Định nghĩa một biểu thức bảng chung (CTE) để dùng trong câu lệnh `SELECT` theo sau nó. CTE hoạt động như các tập kết quả tạm thời có tên, chỉ tồn tại trong suốt thời gian thực hiện truy vấn.

Xem thêm:
[[` SELECT `]](/language-spec/select)

* * *

## Cú pháp {#syntax}

*withClause::=*

<RailroadDiagram
type="withClause"
/>

*cteDefinition::=*

<RailroadDiagram
type="cteDefinition"
/>

&nbsp;
&nbsp;

```sql
WITH [RECURSIVE] cte_name [(column_name, ...)] AS (
    select_statement
)
[, cte_name [(column_name, ...)] AS (
    select_statement
)]
SELECT ... FROM cte_name ...;
```

## Đối số {#arguments}

__*RECURSIVE*__  
Từ khóa không bắt buộc cho phép một CTE tham chiếu đến chính nó, dùng cho các truy vấn duyệt dữ liệu phân cấp như cây thư mục hoặc đơn vị tổ chức.  Có từ StackQL `v1.2.1025` trở đi; xem [CTE đệ quy](#recursive-ctes).

__*cte_name*__  
Tên được gán cho CTE. Có thể tham chiếu tên này trong truy vấn chính như thể đó là một bảng.

__*column_name*__  
Không bắt buộc. Tên cột cho tập kết quả của CTE. Nếu không được chỉ định, tên cột được lấy từ câu lệnh SELECT.

__*select_statement*__  
Truy vấn định nghĩa tập kết quả của CTE.

## Giá trị trả về {#return-values}

CTE không trả về giá trị trực tiếp. Chúng định nghĩa các tập kết quả tạm thời có thể được tham chiếu trong truy vấn chính.

* * *

## Ví dụ {#examples}

### CTE cơ bản để tổ chức truy vấn phức tạp {#basic-cte-for-organizing-complex-queries}

CTE có thể đơn giản hóa truy vấn phức tạp bằng cách chia chúng thành các thành phần logic có tên.

```sql
-- Calculate moving average of commit activity
WITH weekly_totals AS (
    SELECT
        week,
        SUM(json_each.value) as commits_this_week
    FROM github.repos.stats_commit_activity, JSON_EACH(days)
    WHERE owner = 'stackql'
      AND repo = 'stackql'
    GROUP BY week
)
SELECT
    week,
    commits_this_week,
    ROUND(AVG(commits_this_week) OVER (ORDER BY week ROWS BETWEEN 3 PRECEDING AND CURRENT ROW), 1) as four_week_moving_avg,
    SUM(commits_this_week) OVER (ORDER BY week) as cumulative_commits
FROM weekly_totals
ORDER BY week;
```

### Kết hợp dữ liệu từ nhiều nguồn với `UNION ALL` {#combining-data-from-multiple-sources-with-union-all}

CTE hữu ích để kết hợp dữ liệu từ nhiều nguồn trước khi thực hiện phân tích.

```sql
-- Rank total contributions across multiple repos
WITH all_contributors AS (
    SELECT login, contributions, html_url
    FROM github.repos.contributors
    WHERE owner = 'stackql' AND repo = 'stackql'
    UNION ALL
    SELECT login, contributions, html_url
    FROM github.repos.contributors
    WHERE owner = 'stackql' AND repo = 'stackql-deploy'
    UNION ALL
    SELECT login, contributions, html_url
    FROM github.repos.contributors
    WHERE owner = 'stackql' AND repo = 'stackql-provider-registry'
)
SELECT
    DENSE_RANK() OVER (ORDER BY SUM(contributions) DESC) as rank,
    login,
    SUM(contributions) as total_contributions,
    MAX(html_url) as html_url
FROM all_contributors
GROUP BY login
ORDER BY total_contributions DESC;
```

### Sử dụng CTE với hàm cửa sổ để xếp hạng {#using-ctes-with-window-functions-for-ranking}

```sql
-- Rank contributors within each repo using CTE and window functions
WITH repo_contributors AS (
    SELECT
        repo,
        login,
        contributions,
        RANK() OVER (PARTITION BY repo ORDER BY contributions DESC) as rank_in_repo,
        SUM(contributions) OVER (PARTITION BY repo) as repo_total_contributions
    FROM (
        SELECT 'stackql' as repo, login, contributions
        FROM github.repos.contributors
        WHERE owner = 'stackql' AND repo = 'stackql'
        UNION ALL
        SELECT 'stackql-provider-registry' as repo, login, contributions
        FROM github.repos.contributors
        WHERE owner = 'stackql' AND repo = 'stackql-provider-registry'
    ) t
)
SELECT
    repo,
    login,
    contributions,
    rank_in_repo
FROM repo_contributors
ORDER BY repo, rank_in_repo;
```

### Nhiều CTE trong một truy vấn {#multiple-ctes-in-a-single-query}

Bạn có thể định nghĩa nhiều CTE, phân cách bằng dấu phẩy.

```sql
-- Analyze issues and releases together
WITH open_issues AS (
    SELECT number, title, created_at
    FROM github.issues.issues
    WHERE owner = 'stackql'
      AND repo = 'stackql'
      AND state = 'open'
),
recent_releases AS (
    SELECT tag_name, published_at
    FROM github.repos.releases
    WHERE owner = 'stackql'
      AND repo = 'stackql'
    ORDER BY published_at DESC
    LIMIT 5
)
SELECT
    'Open Issues' as category,
    COUNT(*) as count
FROM open_issues
UNION ALL
SELECT
    'Recent Releases' as category,
    COUNT(*) as count
FROM recent_releases;
```

## CTE đệ quy {#recursive-ctes}

CTE đệ quy tham chiếu đến chính nó, nhờ đó một câu lệnh có thể duyệt một phân cấp mà độ sâu không biết trước.  Phần đệ quy có thể nối một tài nguyên provider theo một cột của các hàng đã tìm thấy: mỗi lần lặp gửi yêu cầu cho các hàng mà lần lặp trước tạo ra, cho đến khi một lần lặp không tạo ra hàng mới nào.  CTE đệ quy có từ StackQL `v1.2.1025` trở đi; các bản phát hành trước đó từ chối `WITH RECURSIVE`.

```sql
WITH RECURSIVE cte_name (columns) AS (
    -- anchor: the starting rows, must not reference cte_name
    SELECT ...
    UNION [ALL]
    -- recursive term: references cte_name exactly once
    SELECT ... FROM cte_name JOIN ... WHERE ...
)
SELECT ... FROM cte_name;
```

### Quy tắc {#recursive-cte-rules}

- Một CTE đệ quy gồm một câu lệnh `SELECT` neo, tiếp theo là `UNION` hoặc `UNION ALL`, rồi một câu lệnh `SELECT` đệ quy.  `ORDER BY` và `LIMIT` thuộc về truy vấn chính, không thuộc về định nghĩa CTE.
- Phần neo không thể tham chiếu đến CTE, còn phần đệ quy phải tham chiếu đến CTE đúng một lần.
- `UNION` loại bỏ các hàng trùng lặp giữa các lần lặp, vì vậy việc duyệt dữ liệu có chứa chu trình sẽ dừng khi không còn hàng mới nào xuất hiện.  `UNION ALL` giữ lại mọi hàng, kể cả các hàng trùng lặp.
- Danh sách cột sau tên CTE là không bắt buộc.  Khi có, danh sách này phải có số cột bằng số cột của phần neo.
- `RECURSIVE` áp dụng cho toàn bộ danh sách `WITH`.  Có thể định nghĩa nhiều CTE đệ quy và CTE thông thường cùng nhau, và một định nghĩa có thể đọc các CTE được định nghĩa trước nó.  Hai CTE tham chiếu lẫn nhau (đệ quy tương hỗ) không được hỗ trợ, và một phần đệ quy không thể có mệnh đề `WITH` riêng.

### Tạo một dãy số {#generating-a-series}

Phần neo tạo ra `1` và phần đệ quy cộng thêm một vào hàng trước đó cho đến khi điều kiện `WHERE` dừng nó lại.  Truy vấn này không cần provider nào và là một cách nhanh để kiểm tra cú pháp:

```sql
WITH RECURSIVE nums(n) AS (
  SELECT 1 AS n
  UNION ALL
  SELECT n + 1 AS n FROM nums WHERE n < 4
)
SELECT n FROM nums;
```

Kết quả là bốn hàng `1`, `2`, `3` và `4`.

### Duyệt phân cấp tài nguyên Google Cloud {#walking-a-google-cloud-resource-hierarchy}

Các thư mục Google Cloud có thể lồng nhau tối đa mười cấp bên dưới một tổ chức.  Phần neo khởi đầu quá trình duyệt bằng tổ chức, và phần đệ quy liệt kê các thư mục có `parent` là một container được tìm thấy trong lần lặp trước.  `depth` đếm số cấp:

```sql
SET org_id = '123456789012';

WITH RECURSIVE containers(parent_name, depth) AS (
  SELECT 'organizations/' || $org_id AS parent_name, 0 AS depth
  UNION ALL
  SELECT f.name, c.depth + 1
  FROM containers AS c
  JOIN google.cloudresourcemanager.folders AS f ON f.parent = c.parent_name
)
SELECT parent_name, depth FROM containers;
```

Mỗi hàng là một container có thể chứa dự án:

```
|----------------------------|-------|
|        parent_name         | depth |
|----------------------------|-------|
| organizations/123456789012 |     0 |
|----------------------------|-------|
| folders/111111111111       |     1 |
|----------------------------|-------|
| folders/222222222222       |     1 |
|----------------------------|-------|
| folders/333333333333       |     2 |
|----------------------------|-------|
```

Một CTE phía sau và truy vấn chính có thể nối thêm các tài nguyên khác vào các container.  Truy vấn này liệt kê mọi bucket Cloud Storage trong mọi dự án thuộc tổ chức, ở bất kỳ độ sâu thư mục nào.  Các yêu cầu bucket cho một dự án bắt đầu ngay khi dự án đó được tìm thấy, trong khi quá trình duyệt thư mục vẫn tiếp tục (xem [Truyền theo luồng và vật chất hóa](#streaming-and-materialization)):

```sql
SET org_id = '123456789012';

WITH RECURSIVE containers(parent_name) AS (
  SELECT 'organizations/' || $org_id AS parent_name
  UNION
  SELECT f.name
  FROM containers AS c
  JOIN google.cloudresourcemanager.folders AS f ON f.parent = c.parent_name
), project_inventory AS (
  SELECT c.parent_name, p.projectId
  FROM containers AS c
  JOIN google.cloudresourcemanager.projects AS p ON p.parent = c.parent_name
)
SELECT p.parent_name, p.projectId, b.name AS bucket_name, b.location AS bucket_location
FROM project_inventory AS p
JOIN google.storage.buckets AS b ON b.project = p.projectId;
```

Thay ID tổ chức bằng ID của bạn, hoặc khởi đầu phần neo bằng `'folders/<folder id>'` để kiểm kê một cây con thư mục.  Thông tin xác thực cần có quyền liệt kê thư mục, dự án và bucket trong phạm vi đó.

Với một container không có thư mục con, hoặc một dự án không có bucket, API trả về phản hồi không có danh sách mong đợi, và StackQL ghi một thông báo như `error processing response: unknown key folders` vào luồng chẩn đoán.  Các hàng vẫn đầy đủ và trạng thái thoát là `0`.  Để các thông báo này không lọt vào pipeline, hãy gửi thông tin chẩn đoán đi nơi khác bằng [`--errfile`](/command-line-usage/global-flags), ví dụ:

```bash
stackql exec --output jsonl --errfile=/dev/null -i bucket-inventory.iql | jq .
```

### Duyệt AWS Organizations {#walking-aws-organizations}

API AWS Organizations mỗi lần chỉ liệt kê các đơn vị tổ chức (OU) và tài khoản nằm trực tiếp dưới một đối tượng cha.  Ở đây phần neo đọc gốc của tổ chức, nên không có ID nào được viết cứng, và phần đệ quy liệt kê các OU dưới mỗi OU đã tìm thấy.  Sau đó truy vấn chính liệt kê các tài khoản trong gốc và trong mọi OU:

```sql
WITH RECURSIVE org_units(ou_id, ou_name, depth) AS (
  SELECT id AS ou_id, name AS ou_name, 0 AS depth
  FROM aws.organizations.roots
  WHERE region = 'us-east-1'
  UNION ALL
  SELECT u.id, u.name, o.depth + 1
  FROM org_units AS o
  JOIN aws.organizations.organizational_units_for_parents AS u
    ON u.parent_id = o.ou_id
  WHERE u.region = 'us-east-1'
)
SELECT o.depth, o.ou_name, a.id AS account_id, a.name AS account_name, a.state
FROM org_units AS o
JOIN aws.organizations.accounts_for_parents AS a ON a.parent_id = o.ou_id
WHERE a.region = 'us-east-1'
ORDER BY o.depth, o.ou_name, a.name;
```

Chạy truy vấn với thông tin xác thực của tài khoản quản lý của tổ chức hoặc của một quản trị viên được ủy quyền.  Thông tin xác thực được chọn theo tên provider của quan hệ, không theo các hàng: một ID tài khoản tìm thấy trong quá trình duyệt không làm thay đổi thông tin xác thực.  Để duyệt hai tổ chức trong một câu lệnh, hãy liên kết mỗi tổ chức với một [bí danh provider](/getting-started/provider-sessions#provider-aliases) có thông tin xác thực riêng và cho mỗi bí danh một CTE đệ quy riêng trong cùng danh sách `WITH`.

### Giới hạn {#recursive-cte-limits}

Một CTE đệ quy có thể chạy phần đệ quy của nó tối đa 1.024 lần và có thể tạo ra tối đa 100.000 hàng, tính cả các hàng trùng lặp mà `UNION` loại bỏ sau đó.  Một truy vấn cần nhiều hơn sẽ thất bại với `omnisdk: recursive iteration limit 1024 exceeded` hoặc `omnisdk: recursive row limit 100000 exceeded`.

`LIMIT` trong truy vấn chính không dừng quá trình đệ quy.  Nếu không có điều kiện kết thúc phần đệ quy, truy vấn nằm trong khối chú thích bên dưới trả về năm hàng của nó rồi thất bại khi quá trình đệ quy chạm đến giới hạn số lần lặp:

```sql
/*
WITH RECURSIVE nums(n) AS (
  SELECT 1 AS n
  UNION ALL
  SELECT n + 1 AS n FROM nums
)
SELECT n FROM nums LIMIT 5;
-- FAILS with omnisdk: recursive iteration limit 1024 exceeded
*/
```

Hãy cho mọi phần đệ quy một điều kiện kết thúc: một mệnh đề `WHERE` trên một biến đếm, hoặc một phép nối không còn tìm thấy phần tử con nào, như trong các ví dụ duyệt phân cấp ở trên.

### Truyền theo luồng và vật chất hóa {#streaming-and-materialization}

Theo mặc định, truy vấn chính đọc các hàng của CTE đệ quy trong khi quá trình đệ quy vẫn đang chạy, với một hàng đọc trước ở mỗi giai đoạn.  Các yêu cầu phụ thuộc vào những hàng đó, chẳng hạn việc liệt kê bucket ở trên, bắt đầu trước khi quá trình duyệt hoàn tất, và `--output jsonl` ghi sớm các hàng kết quả đầu tiên.  Khóa `recursiveRowsAhead` của [`--preview`](/command-line-usage/global-flags) thay đổi số hàng đọc trước, ví dụ `--preview '{"recursiveRowsAhead": 4}'`.

Một CTE đệ quy được đọc nhiều hơn một lần, ví dụ được nối với chính nó trong truy vấn chính hoặc được hai CTE phía sau đọc, sẽ được vật chất hóa tự động: quá trình đệ quy hoàn tất trước khi các lần đọc đó bắt đầu.

[Biến phiên](/getting-started/session-variables) `recursive_materialize` khiến mọi truy vấn đệ quy chờ quá trình đệ quy của nó hoàn tất thành công rồi truy vấn chính mới bắt đầu.  Khi truyền theo luồng, một quá trình đệ quy thất bại giữa chừng đã chuyển một số hàng ra đầu ra; khi đặt `recursive_materialize`, một quá trình đệ quy thất bại không trả về hàng nào, chỉ trả về lỗi:

```sql
SET recursive_materialize = true;

WITH RECURSIVE nums(n) AS (
  SELECT 1 AS n
  UNION ALL
  SELECT n + 1 AS n FROM nums WHERE n < 4
)
SELECT n FROM nums;

SELECT $recursive_materialize AS enabled;
UNSET recursive_materialize;
```

Biến này chỉ nhận `true` hoặc `false`, có giá trị `false` khi chưa được đặt, và trở về `false` khi dùng `UNSET`.

### Thông qua máy chủ MCP {#recursive-ctes-through-the-mcp-server}

[Máy chủ MCP](/command-line-usage/mcp) phân loại một câu lệnh `WITH RECURSIVE` là `unknown`, vì không thể xác định tác động của mọi lần lặp trước khi lần lặp đó chạy.  `read_only` từ chối câu lệnh này, `safe` và `delete_safe` yêu cầu phê duyệt, còn `full_access` chạy nó.

## Phương pháp hay nhất {#best-practices}

1. **Dùng CTE để dễ đọc hơn**: Chia truy vấn phức tạp thành các thành phần logic có tên.
2. **Kết hợp với hàm cửa sổ**: CTE hoạt động tốt với hàm cửa sổ cho các phân tích nâng cao.
3. **Dùng nhiều CTE nối tiếp nhau**: Tham chiếu các CTE trước trong các CTE sau để từng bước tạo nên logic phức tạp.
4. **Cân nhắc hiệu năng**: Mặc dù CTE giúp truy vấn dễ đọc hơn, các CTE rất lớn có thể ảnh hưởng đến hiệu năng. Hãy kiểm thử với khối lượng dữ liệu thực tế của bạn.
5. **Kết thúc mọi quá trình đệ quy**: Cho mỗi phần đệ quy một điều kiện hoặc phép nối mà cuối cùng không trả về hàng nào, và ưu tiên dùng `UNION` khi dữ liệu có thể chứa chu trình.

Để biết thêm thông tin về CTE không đệ quy, hãy xem [https://sqlite.org/lang_with.html](https://sqlite.org/lang_with.html).
