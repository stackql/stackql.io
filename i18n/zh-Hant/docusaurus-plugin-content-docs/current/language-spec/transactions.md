---
title: 交易
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - 交易
  - begin
  - commit
  - rollback
  - 補償
description: "StackQL 中的 BEGIN、COMMIT 與 ROLLBACK：將 Provider INSERT 陳述式分組，回復時捨棄或刪除其將建立的資源，並提供持久日誌、復原與工作階段設定。"
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

將 Provider 陳述式分組，使其一起提交，或藉由刪除其所建立的資源加以回復。適用於 `v1.1.959` 及更新的 StackQL 發行版本。

另請參閱：  
[[` INSERT `]](/language-spec/insert) [[` SET `]](/language-spec/set) [[ 原生 IaC（預覽版） ]](/getting-started/native-iac) [[ 全域旗標 ]](/command-line-usage/global-flags)

* * *

## 語法 {#syntax}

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

雲端 API 本身沒有交易，因此 StackQL 以補償的方式實作交易：交易中的每個 Provider 變更都會記錄在持久日誌中，而 `ROLLBACK` 會呼叫 Provider 所宣告的反向作業（對建立作業而言即為刪除作業），撤銷已執行的變更。這不是資料庫隔離：Provider 一套用變更，其他用戶端就會看到，SQL 後端也不會模擬任何隔離。

從 `v1.1.959` 起，每筆交易都由引擎的 `omnisdk` 交易支援執行，不需要任何設定。先前的交易協調器與 `--acid` 旗標已在該發行版本中移除。

## 行為 {#behaviour}

在預設的延遲模式（`lazy`）中，交易內的變更會排入佇列而不傳送，`ROLLBACK` 會捨棄該佇列，因此下列陳述式不會傳送任何內容給 Provider：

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

- `BEGIN` 會輸出 `transaction begun: <id>`，排入佇列的變更會輸出 `mutating statement queued`，`COMMIT` 會輸出 `transaction committed`，`ROLLBACK` 則輸出 `Rollback OK`。
- 只有建立作業可以提交：也就是透過 Provider 方法執行的 `INSERT`，且該方法的 `inverse` 宣告指定了刪除方法，以及識別所建立資源的回應欄位。`UPDATE`、`DELETE`、`REPLACE` 及其他變更，以及透過未宣告反向作業之方法執行的 `INSERT`，都會在傳送任何內容給 Provider 之前失敗：在延遲模式（`lazy`）中於 `COMMIT` 時失敗，在即時模式（`eager`）中則於執行時失敗。反向作業宣告是新功能，大多數已發佈的 Provider 方法尚未具備，因此在依賴某個 Provider 的交易之前，請先確認該 Provider。Provider 作者可依照[開發 StackQL Provider](/developers/developing-stackql-providers#transaction-inverses) 中的說明宣告反向作業。
- 在延遲模式（`lazy`）中，排入佇列的變更會在 `COMMIT` 時傳送。讀取或帶有 `RETURNING` 的陳述式會先傳送排入佇列的變更，以便看到其效果。在即時模式（`eager`）中，每個變更在執行時就會傳送，而 `ROLLBACK` 會刪除已建立的資源。模式由 [`$.transaction`](#transaction-configuration) 設定，或由 [`--session`](/command-line-usage/global-flags) 旗標中的 `rollback_type` 設定（預設值 `nop` 會選擇 `lazy`；`eager` 會選擇 `eager`）。
- 在交易內，第一個失敗的陳述式會結束該批次。語法錯誤或本機 DDL 陳述式（`CREATE TABLE`、`CREATE VIEW`、`CREATE MATERIALIZED VIEW`）會遭到拒絕並中止交易；之後在執行 `ROLLBACK` 之前，`COMMIT` 都會遭到拒絕。在交易外，本機 DDL 的行為與以往相同。
- `SET`、`UNSET` 及其他不屬於 Provider 讀取或建立作業的陳述式，在交易內會以 `statement cannot execute inside a provider transaction` 遭到拒絕。請在 `BEGIN` 之前設定工作階段。
- 巢狀交易會遭到拒絕；沒有開啟中的交易時執行 `COMMIT` 或 `ROLLBACK`，會以 `no active provider transaction` 失敗。
- 交易中的陳述式失敗時，`stackql exec` 會以狀態 `1` 結束。
- 讀取資料指標必須在 `COMMIT` 或 `ROLLBACK` 之前取用完畢。會隱含開啟交易的 PostgreSQL 用戶端（SQLAlchemy、psycopg）需要使用 `AUTOCOMMIT` 連線才能執行本機 DDL。

日誌與交易記錄會和[原生 IaC](/getting-started/native-iac#ledger-and-state-location) 狀態一起保存在 `<approot>/iac` 下：交易記錄位於 `ledger/<collection>/.transactions/`，日誌位於 `journal/txn-<id>.jsonl`。

## 交易狀態 {#transaction-status}

`stackql_preview.txn.status` 會傳回開啟中交易的 `id`、`status`、`version` 和 `pending` 變更（JSON 陣列），且不接受任何述詞：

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

## 交易設定 {#transaction-configuration}

根據預設，交易會使用 IaC 狀態根目錄中的集合 `sql`。`SET "$.transaction"` 會取代工作階段下一筆交易的設定；其值必須是完整的 JSON 物件、需要 `collection`，且在交易開啟期間無法變更：

```sql
SET "$.transaction" = '{"collection": "demo", "mode": "lazy"}';
BEGIN;
SELECT * FROM stackql_preview.txn.status;
COMMIT;
```

| 鍵 | 描述 |
|--|--|
| `collection` | 必要。交易用來記錄其資源的帳本集合。 |
| `state` | 選用。IaC 狀態根目錄下的目錄，與原生 IaC 相同。 |
| `mode` | `lazy` 或 `eager`，會覆寫 `rollback_type`。 |
| `keys`, `targets` | 明確的資源定址。`targets` 會將關聯對應到其資源鍵、識別值欄位和定址參數，例如 `{"aws.ec2.vpcs": {"key": "vpc", "identity": "VpcId", "addressed_by": "VpcId"}}`。只有在無法從 Provider 宣告的反向作業推導出建立作業的識別值時才需要。 |
| `lease_seconds` | 在集合上持有的租用。預設為 `300`。 |
| `timeout_seconds` | 執行的最長存留時間。預設為 `900`。 |
| `resume_id` | 要繼續執行的先前交易 ID；請參閱[復原](#recovery)。 |

<br/>

`UNSET "$.transaction"` 會還原預設值。Provider 別名（`$.providers`）無法在交易內使用。

## 復原 {#recovery}

在交易開啟期間結束的處理程序會將交易留在日誌中，其租用會在 `lease_seconds` 之後到期。若要完成該交易，請重新連線，以 `resume_id` 設定相同的集合和狀態，然後執行 `BEGIN`；先讀取狀態，再執行 `COMMIT` 或 `ROLLBACK`：

```sql
SET "$.transaction" = '{"collection": "demo", "resume_id": "SHFQN2KCDNFPWNN6XXWPC22KX4"}';
BEGIN;
SELECT * FROM stackql_preview.txn.status;
ROLLBACK;
```

請先停止或隔離先前的處理程序：租用無法阻擋已在進行中的 Provider 要求。已關閉的交易 ID 無法繼續執行。

當變更的結果不確定時，請先確認 Provider 的狀態，再以 `stackql_preview.txn.recover` 記錄結果，並傳入：狀態中的交易 `version`；`resources` JSON 陣列，其中每個項目包含 `key`、`outcome`（`applied` 或 `absent`）、觀察到的資源 `version`，若為已套用的建立作業，還要包含經過驗證的 `identity`；以及 `continue`，其中 `'true'` 證明陳述式已完成，`'false'` 則中止該陳述式以便後續回復。復原不會傳送任何 Provider 要求：

```sql
SELECT * FROM stackql_preview.txn.recover
WHERE version = '7'
  AND resources = '[{"key": "item", "outcome": "applied", "version": "2", "identity": "id-0123"}]'
  AND continue = 'false';
ROLLBACK;
```

## 權限 {#permissions}

啟用[存取管理](/command-line-usage/access-management)時，`BEGIN`、`COMMIT` 和 `ROLLBACK` 需要 `host/sql/begin`、`host/sql/commit` 和 `host/sql/rollback` 的 `execute` 權限，而且交易中的每個作業都會套用擁有權與權限檢查。未啟用時，開啟中的交易會繫結到其工作階段，但持久的交易 ID 並不能確立使用者的擁有權。
