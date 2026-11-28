---
title: 事务
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - 事务
  - begin
  - commit
  - rollback
  - 补偿
description: "StackQL 中的 BEGIN、COMMIT 和 ROLLBACK：将 Provider INSERT 语句分组，使回滚可以丢弃或删除它们将创建的资源，并提供持久日志、恢复和按会话配置。"
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

将 Provider 语句分组，使其一起提交，或通过删除其创建的资源进行回滚。自 StackQL 发布版本 `v1.1.959` 起可用。

另请参阅：  
[[` INSERT `]](/language-spec/insert) [[` SET `]](/language-spec/set) [[ 原生 IaC（预览版） ]](/getting-started/native-iac) [[ 全局标志 ]](/command-line-usage/global-flags)

* * *

## 语法 {#syntax}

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

云 API 本身没有事务，因此 StackQL 以补偿的方式实现事务：事务中的每个 Provider 变更都会记录在持久日志中，`ROLLBACK` 通过调用 Provider 声明的逆操作（对于创建而言，即删除）来撤销已执行的变更。这不是数据库隔离：Provider 一应用某项更改，其他客户端即可看到该更改，SQL 后端也不会模拟任何隔离。

自 `v1.1.959` 起，每个事务都由引擎的 `omnisdk` 事务支持运行，无需任何配置。早期的事务协调器和 `--acid` 标志已在该发布版本中移除。

## 行为 {#behaviour}

在默认的 `lazy` 模式（延迟模式）下，事务内的变更会被排队而不是发送，`ROLLBACK` 会丢弃该队列，因此以下语句不会向 Provider 发送任何内容：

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

- `BEGIN` 输出 `transaction begun: <id>`，排队的变更输出 `mutating statement queued`，`COMMIT` 输出 `transaction committed`，`ROLLBACK` 输出 `Rollback OK`。
- 只有创建操作可以提交：即通过某个 Provider 方法执行的 `INSERT`，该方法的 `inverse` 声明指明了删除方法以及标识所创建资源的响应字段。`UPDATE`、`DELETE`、`REPLACE` 和其他变更，以及通过未声明逆操作的方法执行的 `INSERT`，都会在向 Provider 发送任何内容之前失败：在 `lazy` 模式下于 `COMMIT` 时失败，在 `eager` 模式下于执行时失败。逆操作声明是新增的，大多数已发布的 Provider 方法尚未提供，因此在依赖某个 Provider 的事务之前，应先检查该 Provider。Provider 作者按照[开发 StackQL Provider](/developers/developing-stackql-providers#transaction-inverses) 中的说明声明逆操作。
- 在 `lazy` 模式下，排队的变更在 `COMMIT` 时发送。读取操作或带有 `RETURNING` 的语句会先发送排队的变更，以便能看到它们的效果。在 `eager` 模式（即时模式）下，每个变更在执行时即被发送，`ROLLBACK` 会删除已创建的资源。模式由 [`$.transaction`](#transaction-configuration) 设置，或由 [`--session`](/command-line-usage/global-flags) 标志中的 `rollback_type` 设置（`nop` 为默认值，选择 `lazy`；`eager` 选择 `eager`）。
- 在事务内，第一条失败的语句会终止该批次。语法错误或本地 DDL 语句（`CREATE TABLE`、`CREATE VIEW`、`CREATE MATERIALIZED VIEW`）会被拒绝并中止事务；此后在执行 `ROLLBACK` 之前，`COMMIT` 都会被拒绝。在事务之外，本地 DDL 的行为与以前相同。
- `SET`、`UNSET` 以及其他既不是 Provider 读取也不是创建的语句，在事务内会以 `statement cannot execute inside a provider transaction` 被拒绝。应在 `BEGIN` 之前配置会话。
- 嵌套事务会被拒绝，在没有打开的事务时执行 `COMMIT` 或 `ROLLBACK` 会以 `no active provider transaction` 报错失败。
- 当事务中的语句失败时，`stackql exec` 以状态 `1` 退出。
- 读取游标必须在 `COMMIT` 或 `ROLLBACK` 之前消费完毕。隐式打开事务的 PostgreSQL 客户端（SQLAlchemy、psycopg）需要使用 `AUTOCOMMIT` 连接来运行本地 DDL。

日志和事务记录与[原生 IaC](/getting-started/native-iac#ledger-and-state-location) 状态一起保存在 `<approot>/iac` 下：事务记录位于 `ledger/<collection>/.transactions/`，日志位于 `journal/txn-<id>.jsonl`。

## 事务状态 {#transaction-status}

`stackql_preview.txn.status` 返回当前打开事务的 `id`、`status`、`version` 和 `pending` 变更（一个 JSON 数组），不接受任何谓词：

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

## 事务配置 {#transaction-configuration}

默认情况下，事务使用 IaC 状态根目录中的集合 `sql`。`SET "$.transaction"` 会替换会话下一个事务的配置；它必须是一个完整的 JSON 对象，需要包含 `collection`，并且在事务打开期间不能更改：

```sql
SET "$.transaction" = '{"collection": "demo", "mode": "lazy"}';
BEGIN;
SELECT * FROM stackql_preview.txn.status;
COMMIT;
```

| 键 | 说明 |
|--|--|
| `collection` | 必需。事务用于记录其资源的账本集合。 |
| `state` | IaC 状态根目录下的可选目录，与原生 IaC 相同。 |
| `mode` | `lazy` 或 `eager`，覆盖 `rollback_type`。 |
| `keys`、`targets` | 显式资源寻址。`targets` 将关系映射到其资源键、标识字段和寻址参数，例如 `{"aws.ec2.vpcs": {"key": "vpc", "identity": "VpcId", "addressed_by": "VpcId"}}`。仅当无法根据 Provider 声明的逆操作推导出创建操作的标识时才需要。 |
| `lease_seconds` | 在集合上持有的租约。默认为 `300`。 |
| `timeout_seconds` | 最长执行生命周期。默认为 `900`。 |
| `resume_id` | 要继续执行的早期事务的 ID；参阅[恢复](#recovery)。 |

<br/>

`UNSET "$.transaction"` 会还原默认值。Provider 别名（`$.providers`）不能在事务内使用。

## 恢复 {#recovery}

如果进程在事务打开时退出，该事务会保留在日志中，其租约在 `lease_seconds` 后过期。要完成该事务，应重新连接，使用 `resume_id` 设置相同的集合和状态，然后执行 `BEGIN`；在执行其他任何操作之前先读取状态，然后执行 `COMMIT` 或 `ROLLBACK`：

```sql
SET "$.transaction" = '{"collection": "demo", "resume_id": "SHFQN2KCDNFPWNN6XXWPC22KX4"}';
BEGIN;
SELECT * FROM stackql_preview.txn.status;
ROLLBACK;
```

应先停止或隔离之前的进程：租约无法阻断已在进行中的 Provider 请求。已关闭的事务 ID 无法继续执行。

当某个变更的结果不确定时，应核实 Provider 的状态，然后使用 `stackql_preview.txn.recover` 记录该状态，传入状态中的事务 `version`、一个由 `key`、`outcome`（`applied` 或 `absent`）、观测到的资源 `version` 以及（对于已应用的创建）经核实的 `identity` 组成的 `resources` JSON 数组，以及 `continue`：`'true'` 证明该语句已完成，`'false'` 则中止该语句，以便随后回滚。恢复不发送任何 Provider 请求：

```sql
SELECT * FROM stackql_preview.txn.recover
WHERE version = '7'
  AND resources = '[{"key": "item", "outcome": "applied", "version": "2", "identity": "id-0123"}]'
  AND continue = 'false';
ROLLBACK;
```

## 权限 {#permissions}

启用[访问管理](/command-line-usage/access-management)时，`BEGIN`、`COMMIT` 和 `ROLLBACK` 分别需要对 `host/sql/begin`、`host/sql/commit` 和 `host/sql/rollback` 拥有 `execute` 权限，并且事务中的每个操作都会进行所有权和权限检查。未启用时，打开的事务绑定到其会话，但持久的事务 ID 并不能确立某个用户的所有权。
