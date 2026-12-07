---
title: 原生 IaC（預覽版）
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - 基礎架構即程式碼
  - iac
  - 期望狀態
  - 收斂
  - 預覽版
description: "StackQL 的預覽功能：以 stackql_preview.iac 關聯上的 SQL 陳述式，依期望狀態資源規格收斂、預覽、套用、銷毀及復原雲端部署。"
image: "/img/stackql-featured-image.png"
---

另請參閱：  
[[ 交易 ]](/language-spec/transactions) [[ Provider 工作階段與祕密 ]](/getting-started/provider-sessions) [[` mcp `]](/command-line-usage/mcp) [[ 全域旗標 ]](/command-line-usage/global-flags)

StackQL 以 `stackql_preview.iac` 下的 SQL 關聯公開期望狀態引擎。具名的資源集合可在 JSON 資源規格中宣告，或從內建藍圖轉譯產生，並以 `INSERT` 收斂、以 `SELECT` 預覽、以 `DELETE` 銷毀、以 `UPDATE` 復原。StackQL 會在本機帳本中記錄它所管理的資源及其識別值與相依性，之後針對同一集合的執行會使用該帳本來更新或移除相同的資源。帳本保存的是擁有權與進度，而不是資源屬性的副本：每次執行都會將期望狀態與 Provider 的即時狀態進行比較。

:::caution[預覽版]

原生 IaC 是預覽功能：行為、語法和輸出可能在發行版本之間變更，且不另行通知，因此請勿在生產環境中依賴此功能。此處說明的 SQL 動詞適用於 `v1.1.975` 及更新的 StackQL 發行版本。從 `v1.0` 到 `v1.1.959` 的發行版本改為對 `stackql_preview.iac.run` 和 `stackql_preview.iac.destroy` 使用 `SELECT`；這兩種形式都已不再接受。

:::

原生 IaC 與 StackQL 部署架構 [stackql-deploy](https://stackql-deploy.io/) 是分開的；後者會從資訊清單執行一般的 StackQL 查詢，本身不保存任何狀態。

## 啟用原生 IaC {#enabling-native-iac}

只有以預覽選擇加入設定啟動 StackQL 時，這些關聯才會存在。若未設定，陳述式會以 `could not locate table` 失敗：

```bash
stackql shell --preview '{"unstable":true}'
```

相同的旗標也適用於 `exec`、`srv` 和 `mcp`。`--preview` 的 `iacStateRoot` 鍵會將帳本從應用程式根目錄下的預設位置移到別處（請參閱[帳本與狀態位置](#ledger-and-state-location)）：

```bash
stackql shell --preview '{"unstable":true,"iacStateRoot":"/srv/stackql/iac"}'
```

收斂、預覽和銷毀也需要規格中各 Provider 的憑證，其解析方式與任何其他查詢相同。

## 關聯與動詞 {#relations-and-verbs}

<div className="table-stack-mobile">

| 陳述式 | 效果 |
|--|--|
| `INSERT INTO stackql_preview.iac.run` | 將集合收斂到期望狀態：建立、更新每個資源，或使其維持不變。 |
| `DELETE FROM stackql_preview.iac.run` | 使用帳本中的識別值與相依性銷毀集合的資源。相依資源會先刪除。 |
| `SELECT ... FROM stackql_preview.iac.plan` | 預覽收斂：每個資源一個資料列，包含其計畫動作與變更集。會讀取帳本與 Provider 狀態；不傳送任何變更，也不寫入任何內容。 |
| `INSERT INTO stackql_preview.iac.plan` | 套用預覽所傳回的變更集。 |
| `UPDATE stackql_preview.iac.recover` | 為擱置中的帳本項目記錄經維運人員驗證的結果。僅限本機帳本；不呼叫 Provider。 |
| `SELECT ... FROM stackql_preview.iac.ledger` | 讀取資源識別值與階段。不使用鎖定、日誌，也不呼叫 Provider。 |
| `INSERT INTO stackql_preview.iac.run (blueprint, ...)` | 收斂內建藍圖，例如 `aws_vpc_subnet`。 |

</div>

<br/>

其他任何動詞都會遭到拒絕，並以訊息指出應使用的陳述式，例如對 `run` 使用 `SELECT`：

```sql
/*
SELECT * FROM stackql_preview.iac.run WHERE collection = 'demo';
-- FAILS with use INSERT INTO stackql_preview.iac.run to converge or DELETE FROM stackql_preview.iac.run to destroy
*/
```

### 探索 {#discovery}

`SHOW` 和 `DESCRIBE` 會列出這些關聯及其接受的內容，不需要集合，也不會呼叫 Provider：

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

`SHOW METHODS` 會列出關聯的動詞與必要輸入：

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

`SHOW METHODS IN stackql_preview.iac.plan` 會列出 `preview`（`SELECT`，需要 `collection` 和 `resources`）與 `apply`（`INSERT`，需要 `collection` 和 `change_set`）。`DESCRIBE stackql_preview.iac.plan` 會列出五個預覽資料行，`DESCRIBE EXTENDED stackql_preview.iac.aws_vpc_subnet` 則會列出藍圖的輸入。對 `run`、`ledger` 或 `recover` 執行 `DESCRIBE` 時，回應會指出該關聯接受的是規格而不是資料行。

## 陳述式規則 {#statement-rules}

- 一律使用完整限定名稱 `stackql_preview.iac.<relation>`。
- `INSERT` 需要資料行清單，且只能有一個 `VALUES` 資料列。
- 每個值都必須是字串或數值常值；`concat(...)` 之類的運算式會遭到拒絕。JSON 要放在 SQL 字串常值中。[工作階段變數](/getting-started/session-variables)（`$name`）會先解析為常值，因此可以接受。
- `WHERE` 只接受以 `AND` 連接的 `column = literal` 述詞；`LIKE`、`>`、`OR` 和 `ORDER BY` 會遭到拒絕。
- 使用 `RETURNING *` 時，陳述式會傳回其結果資料列。未使用時，收斂或銷毀仍會執行到完成，但不傳回任何資料列，而且只要有任何資源失敗或未完成，陳述式就會失敗。
- 失敗、發生錯誤或未完成的資源會使陳述式失敗，且 `stackql exec` 會以狀態 `1` 結束；使用 `RETURNING *` 時仍會傳回診斷資料列。

## 參數 {#parameters}

| 參數 | 適用於 | 規則 |
|--|--|--|
| `collection` | 所有陳述式 | 必要。帳本鍵的前置詞、租用的範圍，也是之後的執行定址相同資源的依據。 |
| `resources` | `run` `INSERT`, `plan` `SELECT` | 內嵌 JSON [資源規格](#resource-specification)。這是預覽唯一接受的來源。 |
| `resources_file` | `run` `INSERT` | JSON 規格檔案的路徑，由 StackQL 處理程序讀取。 |
| `blueprint` | `run` `INSERT` | [藍圖](#blueprints)控制代碼，例如 `aws_vpc_subnet`；其輸入為額外的資料行。 |
| `inputs` | `run` `INSERT`, `plan` | 一個包含繫結輸入的 JSON 物件。JSON 數字會保留其精確度；字串是常值，而不是 SQL 或範本。 |
| `inputs_file` | `run` `INSERT`, `plan` | 保存相同物件的檔案路徑。請提供 `inputs` 或 `inputs_file`，不可兩者都提供。 |
| `state` | 所有陳述式 | 選用的目錄名稱，相對於 IaC 狀態根目錄且位於其內。預設：根目錄本身。 |
| `region` 及任何其他資料行 | `run`, `plan` | StackQL 不會使用：會作為執行的執行範圍（Provider 參數）傳遞。`ledger` 和 `recover` 會拒絕這類資料行。 |
| `run_id` | `run` | 選用。省略時，StackQL 會為每次執行標記唯一的 `<UTC timestamp>-<random>` ID；明確指定的 ID 在狀態目錄內必須是唯一的。 |
| `prune` | `run` `INSERT`, `plan` `SELECT` | 選用，`0`（預設）或 `1`。設為 `1` 時，會刪除記錄在集合帳本中、但規格中沒有的資源。請參閱[修剪省略的資源](#pruning-omitted-resources)。從 `v1.2.1028` 起提供。 |
| `change_set` | `plan` `INSERT` | 必要。預覽資料列中的 `change_set` 字串。 |
| `keys` | `run` `DELETE` | 選用。用於部分銷毀的非空白 JSON 資源鍵陣列，例如 `'["aws/ec2/subnet"]'`。 |
| `resource_key` | `ledger`, `recover` | 在 `ledger` 上為選用的篩選條件；在 `recover` 上為必要。 |
| `version`, `outcome`, `identity` | `recover` | 請參閱[復原](#recovery)。 |

<br/>

`INSERT INTO stackql_preview.iac.run` 需要 `blueprint`、`resources` 或 `resources_file` 其中之一，且只能提供一個。`SELECT FROM stackql_preview.iac.plan` 需要 `collection` 和 `resources`。`ledger` 只接受 `collection`、`state` 和 `resource_key`。`recover` 在 `WHERE` 中接受 `collection`、`state`、`resource_key` 和 `version`，在 `SET` 中只接受 `outcome` 和 `identity`。

## 資源規格 {#resource-specification}

規格是資源的 JSON 清單，或是 `resources` 成員為該清單的物件。資源鍵必須是唯一的。每個資源都會指定其 Provider、建立它所透過的 `service.resource` 位址、保存其識別值的回應欄位，以及依該識別值定址它的要求參數，同時列出其期望屬性與對其他資源的相依性。下列規格取自 [omnisdk 範例](https://github.com/stackql-labs/omnisdk/tree/main/cicd/examples/aws-vpc-subnet)，宣告一個 AWS VPC 及一個相依於它的子網路：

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

| 欄位 | 意義 |
|--|--|
| `key` | 集合內唯一的資源鍵。 |
| `provider`, `address` | Provider，以及建立資源所透過的 `service.resource`。 |
| `identity` | 保存資源 ID 的回應欄位。 |
| `addressed_by` | 在讀取、更新和刪除時接受該 ID 的要求參數。 |
| `write_once` | 只在建立資源時傳送的要求輸入。 |
| `desired` | 每次收斂都會維護的屬性。值可以是具型別的繫結（例如 `{"from": "self", "attribute": "key"}`）、輸入、環境值或其他資源的屬性。 |
| `inbound` | 相依性：`[{"from": "<key>", "as": "<parameter>"}]` 會將資源 `<key>` 的識別值作為 `<parameter>` 傳遞，並決定建立和銷毀資源的順序。 |

<br/>

已淘汰的 `params` 和 `correlationParam` 欄位會遭到拒絕。完整格式由 [omnisdk](https://github.com/stackql-labs/omnisdk) 定義。

## 收斂 {#converge}

對 `stackql_preview.iac.run` 執行 `INSERT`，並提供規格檔案、集合名稱和執行範圍，即可收斂該集合：

```sql
INSERT INTO stackql_preview.iac.run (resources_file, collection, state, region)
VALUES ('/path/to/resources.json', 'my-collection', 'demo', 'ap-southeast-2')
RETURNING *;
```

結果資料列包含 `key`（`<collection>/<resource_key>`）、`status` 和 `identity`。再次執行相同的陳述式可檢查等冪性：識別值不得變更，也不會產生任何重複。不需要變更的資源也會回報 `status = 'applied'`。請持續以最新的期望狀態文件進行收斂：重新套用較舊的文件也算是變更，而且可能要求移除較舊文件未宣告的欄位。

### 藍圖 {#blueprints}

藍圖會從少數幾個輸入轉譯出規格。`aws_vpc_subnet` 是一個 VPC 及其中的一個子網路；`region`、`vpc_cidr` 和 `subnet_cidr` 為必要，`vpc_tags` 和 `subnet_tags` 是 JSON 物件。其 CIDR 區塊不可變更，因此對它們的變更會遭到拒絕，而不會取代資源；標籤在建立時套用，不會收斂：

```sql
INSERT INTO stackql_preview.iac.run (blueprint, collection, region, vpc_cidr, subnet_cidr)
VALUES ('aws_vpc_subnet', 'my-vpc', 'ap-southeast-2', '10.42.0.0/16', '10.42.1.0/24')
RETURNING *;
```

缺少輸入時，會在傳送任何內容之前就失敗，例如 `omnisdk: vpc_cidr is required`。

## 預覽與套用 {#preview-and-apply}

對 `stackql_preview.iac.plan` 執行 `SELECT` 並提供內嵌規格，即可預覽收斂而不變更任何內容：

```sql
SELECT resource_key, action, reason, depends_on, change_set
FROM stackql_preview.iac.plan
WHERE collection = 'my-collection' AND resources = '<inline JSON specification>';
```

`action` 為 `create`、`update`、`replace`、`no-op` 或 `unknown`（例如，相依於尚未建立之資源的資源會回報此值）。`depends_on` 是 JSON 陣列。每個資料列都帶有相同的 `change_set`，對同一關聯執行 `INSERT` 即可套用：

```sql
INSERT INTO stackql_preview.iac.plan (collection, change_set)
VALUES ('my-collection', '<change_set>')
RETURNING status;
```

- 使用與預覽相同的 `collection`、`state`、範圍資料行和輸入。
- 套用時會在集合的租用下重新檢查計畫；若狀態在預覽之後有所變更，套用會以過時為由遭到拒絕，請重新預覽。
- 變更集是位於 SQL 字串常值內的 JSON，因此其中的每個 `'` 和每個 `\` 都必須重複一次。

## 銷毀 {#destroy}

以與收斂相同的集合、狀態和範圍對 `stackql_preview.iac.run` 執行 `DELETE`，即可銷毀該集合，相依資源會先銷毀：

```sql
DELETE FROM stackql_preview.iac.run
WHERE collection = 'my-collection' AND state = 'demo' AND region = 'ap-southeast-2'
RETURNING *;
```

結果資料列包含 `key`、`status`，以及資源未銷毀時的 `reason`。`status = 'outstanding'` 的資料列表示該資源仍然存在，陳述式會以 `IaC operation did not complete successfully for key <key> (status outstanding); inspect the journal` 失敗。

加上 `keys` 只會銷毀指定的資源。空的選取範圍會產生錯誤，而保留下來的資源所相依的資源不會被刪除：

```sql
DELETE FROM stackql_preview.iac.run
WHERE collection = 'my-collection' AND state = 'demo' AND region = 'ap-southeast-2'
  AND keys = '["aws/ec2/subnet"]'
RETURNING *;
```

部分銷毀之後，請先從規格中移除已刪除資源的宣告，再重新收斂：若未[修剪](#pruning-omitted-resources)，省略資源並不會刪除它，而重新套用其宣告則會重新建立它。

## 修剪省略的資源 {#pruning-omitted-resources}

自 `v1.2.1028` 起，收斂也可以刪除規格不再宣告的資源。請以 `prune = 1` 傳入完整的期望狀態。帳本會提供每個省略資源的識別值；StackQL 會先收斂保留的資源，再刪除省略的資源，相依資源會先刪除：

```sql
INSERT INTO stackql_preview.iac.run (resources_file, collection, state, region, prune)
VALUES ('/path/to/smaller-collection.json', 'my-collection', 'demo', 'ap-southeast-2', 1)
RETURNING *;
```

若要先檢閱刪除項目，請在預覽中加入 `prune = 1`。每個省略的資源都會以 `action = 'delete'` 和 `reason = 'Omitted from desired state'` 傳回，且傳回的變更集包含修剪，因此以 `INSERT INTO stackql_preview.iac.plan` 套用它時，刪除的內容與預覽完全相同：

```sql
SELECT resource_key, action, reason, change_set
FROM stackql_preview.iac.plan
WHERE collection = 'my-collection' AND resources = '<inline JSON specification>' AND prune = 1;
```

在下列情況下，修剪會在變更任何內容之前遭到拒絕：

- 規格為空：`omnisdk: pruning requires a nonempty desired state; use Destroy to remove the whole collection`。若要移除整個集合，請使用 [`DELETE FROM stackql_preview.iac.run`](#destroy)。
- 省略的資源在帳本中沒有已確認的識別值，例如在執行中斷之後：`omnisdk: cannot prune <key> without a confirmed identity`。請先以[復原](#recovery)解決。
- 保留的資源相依於省略的資源：`omnisdk: cannot prune <key>: retained resource <key> depends on it`。

`prune` 只接受 `0` 或 `1`；其他任何值都會以 `IaC prune must be 0 or 1` 失敗。省略 `prune` 即可保留規格中沒有的資源。

## 帳本與狀態位置 {#ledger-and-state-location}

狀態根目錄為 `<approot>/iac`，其中應用程式根目錄預設為 StackQL 處理程序工作目錄下的 `.stackql`（或 [`--approot`](/command-line-usage/global-flags) 的值）；`--preview` 中的 `iacStateRoot` 會覆寫此位置。帳本保存在 `<root>/ledger/<collection>/`，執行日誌保存在 `<root>/journal/`；使用 `state = 'demo'` 時，它們會移到 `<root>/demo/ledger/<collection>/` 和 `<root>/demo/journal/`。`state` 值必須是根目錄內的相對名稱。啟用[存取管理](/command-line-usage/access-management)時，根目錄會再依呼叫端的 `tenant` 屬性或主體 ID 劃分。檔案路徑（`resources_file`、`inputs_file`、`@file` 覆疊）指的是 StackQL 處理程序的檔案系統；對 MCP 或 PostgreSQL 線路協定伺服器而言，就是伺服器主機的檔案系統。

下列查詢會讀取集合中每個資源的識別值與階段：

```sql
SELECT resource_key, identity, phase, version
FROM stackql_preview.iac.ledger
WHERE collection = 'my-collection' AND state = 'demo';
```

帳本資料行為 `address`、`addressed_by`、`collection`、`depends_on`、`identity`、`key`、`phase`（`live` 或 `pending`）、`provider`、`resource_key` 和 `version`。`pending` 資料列的 `identity` 是先前已提交的識別值，並不能證明擱置中的作業已經發生。

部署的每次執行都要保持相同的 `collection`、`state`、範圍資料行、狀態根目錄以及任何[文件覆疊](#provider-overlays)：帳本位置不同，可能會建立重複的資源。切勿為了略過錯誤而刪除、移動或編輯帳本或日誌，也切勿為了規避錯誤而改用新的集合名稱；請先檢查傳回的資料列和日誌。

## 復原 {#recovery}

中斷或失敗的作業可能使帳本項目處於 `pending`，例如結果不明的建立作業，或 Provider 未完成的刪除作業。項目擱置期間，銷毀會以 `<key> has unresolved intent; recover its outcome before destroying this collection` 失敗，包含該鍵的預覽則會以 `<key> has unresolved intent; recover it before planning` 失敗。系統不會自動重新執行任何作業。

1. 讀取項目並記下其 `version`：

   ```sql
   SELECT resource_key, identity, phase, version
   FROM stackql_preview.iac.ledger
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet';
   ```

2. 在 Provider 端確認實際結果，並確認作業已不再進行中。請驗證是否已完成且就緒，而不只是是否存在；標籤不能作為證據。

3. 使用步驟 1 的版本記錄結果（若部署使用 `state`，也一併提供）。`absent` 會清除未解決的首次建立：

   ```sql
   UPDATE stackql_preview.iac.recover SET outcome = 'absent'
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet' AND version = '1'
   RETURNING *;
   ```

   `applied` 會記錄已完成的作業及其經過驗證的識別值：

   ```sql
   UPDATE stackql_preview.iac.recover SET outcome = 'applied', identity = 'subnet-0123456789abcdef0'
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet' AND version = '3'
   RETURNING *;
   ```

4. 以相同的集合、狀態、輸入和規格再次執行原本的收斂。

除非項目是沒有先前識別值、也沒有相依資源的首次建立，否則 `absent` 會遭到拒絕。`applied` 需要 `identity`，且無法取代先前的識別值。結果資料列包含 `key`、`identity` 和 `status`（`recovered_absent` 或 `recovered_applied`）。過時的版本會遭到拒絕（`ledger: version conflict: recovery observed 2, current 1`），非擱置中的項目也一樣（`<collection>/<key> is not pending`）。每次復原都會在日誌中寫入一筆持久保存的判定記錄。

## Provider 覆疊 {#provider-overlays}

需要變更 Provider 文件的部署（例如已發佈的 Provider 缺少某個更新路由），可以在收斂之前使用 [`SET "$.document_merge"`](/getting-started/provider-sessions#document-merge)，將覆疊套用到工作階段所看到的 Provider 文件：

```sql
SET "$.document_merge" = '@/absolute/path/merge.json';

INSERT INTO stackql_preview.iac.run (collection, region, resources_file, inputs_file)
VALUES ('my-collection', 'ap-southeast-2', '/path/to/resources.json', '/path/to/inputs.json')
RETURNING *;

UNSET "$.document_merge";
```

覆疊的範圍限於工作階段，因此重新開啟的 shell 需要再次執行 `SET`，才能繼續部署。

## 透過 MCP 伺服器 {#through-the-mcp-server}

以預覽選擇加入設定啟動 [MCP 伺服器](/command-line-usage/mcp)，例如 `stackql mcp --mcp.server.type=stdio --preview '{"unstable":true}'`。[`run_select_query`](/mcp/run_select_query) 會對 `plan` 和 `ledger` 執行 `SELECT`，並執行 `SHOW` 和 `DESCRIBE`；[`run_mutation_query`](/mcp/run_mutation_query) 會執行 `INSERT`、`DELETE` 和 `UPDATE` 陳述式。每次工具呼叫都是全新的工作階段，因此請將 `SET "$.document_merge" = ...;` 與需要它的陳述式放在同一個 `sql` 批次中。伺服器模式決定每次呼叫的處理方式：

| 陳述式 | 類別 | `read_only` | `safe`（預設） | `delete_safe` | `full_access` |
|--|--|--|--|--|--|
| 對 `plan` 或 `ledger` 的 `SELECT`、`SHOW`、`DESCRIBE` | `select` | 允許 | 允許 | 允許 | 允許 |
| 對 `run` 或 `plan` 的 `INSERT INTO`、對 `recover` 的 `UPDATE` | `mutation_create` | 拒絕 | 需要核准 | 允許 | 允許 |
| 對 `run` 的 `DELETE FROM`；帶有 `prune` 資料行、對 `run` 的 `INSERT INTO`（從 `v1.2.1028` 起） | `mutation_delete` | 拒絕 | 需要核准 | 需要核准 | 允許 |
| 包含 `SET` 或 `UNSET` 的批次 | `unknown` | 拒絕 | 需要核准 | 需要核准 | 允許 |

<br/>

收斂和銷毀所需的時間可能超過伺服器的 `request_timeout`。當伺服器啟用[工作擴充功能](/command-line-usage/mcp#tasks)且用戶端也宣告支援時，對 `stackql_preview.iac.run` 的單一 `INSERT` 或 `DELETE`，或對 `stackql_preview.iac.plan` 的 `INSERT`，會以具有獨立逾時（預設 30 分鐘）的工作執行；同時帶有 `SET` 的批次則會同步執行。逾時的收斂或銷毀可能已經變更了資源，因此重試之前請先讀取帳本。啟用[技能擴充功能](/command-line-usage/mcp#skills)時，伺服器也會提供 `stackql-iac` 技能，向代理程式說明這些陳述式。

## 權限 {#permissions}

啟用[存取管理](/command-line-usage/access-management)時，收斂需要 `host/sql/insert` 和 `host/iac/run` 的 `execute` 權限，銷毀需要 `host/sql/delete` 和 `host/iac/destroy`，復原需要 `host/sql/update` 和 `host/iac/recover`，此外還需要資源所需的 Provider 作業與憑證授與。使用 `prune = 1` 的收斂，以及套用修剪變更集、對 `plan` 的 `INSERT`，也需要 `host/iac/destroy` 的 `execute` 權限。

## 疑難排解 {#troubleshooting}

- `'state' must name a directory inside the iac state root`：請使用不含 `..` 的相對名稱。
- `ledger accepts collection, state and optional resource_key predicates`：從帳本讀取中移除 `region` 和其他範圍資料行。
- 銷毀時發生憑證錯誤：`--auth` 設定只會傳遞給收斂或預覽中第一個資源的 Provider。銷毀以及第一個之後的 Provider，會從 Provider 文件本身的設定和環境變數解析憑證。
- 失敗的執行若回報其資源已補償且沒有未完成的資源，會在帳本中為這些鍵留下刪除標記（tombstone）。再次收斂之前，請先在 Provider 端確認舊資源已經不存在。
