---
title: 原生 IaC（预览版）
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - 基础设施即代码
  - iac
  - 期望状态
  - 收敛
  - 预览
description: "StackQL 的一项预览功能：对 stackql_preview.iac 关系执行 SQL 语句，根据期望状态资源规范收敛、预览、应用、销毁和恢复云部署。"
image: "/img/stackql-featured-image.png"
---

另请参阅：  
[[ 事务 ]](/language-spec/transactions) [[ Provider 会话与机密 ]](/getting-started/provider-sessions) [[` mcp `]](/command-line-usage/mcp) [[ 全局标志 ]](/command-line-usage/global-flags)

StackQL 将一个期望状态引擎以 SQL 关系的形式公开在 `stackql_preview.iac` 下。一个命名的资源集合（在 JSON 资源规范中声明，或由内置蓝图渲染生成）通过 `INSERT` 收敛，通过 `SELECT` 预览，通过 `DELETE` 销毁，通过 `UPDATE` 恢复。StackQL 在本地账本中记录它所管理的资源及其标识和依赖关系，之后针对同一集合的运行会使用该账本更新或删除相同的资源。账本保存的是所有权和进度，而不是资源属性的副本：每次运行时都会将期望状态与 Provider 的实时状态进行比较。

:::caution[预览功能]

原生 IaC 是一项预览功能：行为、语法和输出可能在不同发布版本之间发生变化，且不另行通知，因此不要在生产环境中依赖它。此处描述的 SQL 动词自 StackQL 发布版本 `v1.1.975` 起可用。`v1.0` 至 `v1.1.959` 的发布版本改用对 `stackql_preview.iac.run` 和 `stackql_preview.iac.destroy` 的 `SELECT`；这两种形式现在都不再被接受。

:::

原生 IaC 独立于 StackQL 部署框架 [stackql-deploy](https://stackql-deploy.io/)，后者根据清单运行普通的 StackQL 查询，自身不保存任何状态。

## 启用原生 IaC {#enabling-native-iac}

只有在启动 StackQL 时选择启用预览功能，这些关系才会存在。否则，语句会以 `could not locate table` 报错失败：

```bash
stackql shell --preview '{"unstable":true}'
```

同一标志也适用于 `exec`、`srv` 和 `mcp`。`--preview` 的 `iacStateRoot` 键会将账本从其在应用程序根路径下的默认位置移走（参阅[账本与状态位置](#ledger-and-state-location)）：

```bash
stackql shell --preview '{"unstable":true,"iacStateRoot":"/srv/stackql/iac"}'
```

收敛、预览和销毁还需要规范中各 Provider 的凭据，其解析方式与任何其他查询相同。

## 关系与动词 {#relations-and-verbs}

<div className="table-stack-mobile">

| 语句 | 效果 |
|--|--|
| `INSERT INTO stackql_preview.iac.run` | 将集合收敛到期望状态：对每个资源执行创建、更新或保持不变。 |
| `DELETE FROM stackql_preview.iac.run` | 使用账本中的标识和依赖关系销毁该集合的资源。依赖方先被删除。 |
| `SELECT ... FROM stackql_preview.iac.plan` | 预览一次收敛：每个资源一行，包含其计划操作和变更集。读取账本和 Provider 状态；不发送任何变更，也不写入任何内容。 |
| `INSERT INTO stackql_preview.iac.plan` | 应用预览返回的变更集。 |
| `UPDATE stackql_preview.iac.recover` | 为待定的账本条目记录经运维人员核实的结果。仅涉及本地账本；不调用 Provider。 |
| `SELECT ... FROM stackql_preview.iac.ledger` | 读取资源标识和阶段。不涉及锁、日志或 Provider 调用。 |
| `INSERT INTO stackql_preview.iac.run (blueprint, ...)` | 收敛一个内置蓝图，例如 `aws_vpc_subnet`。 |

</div>

<br/>

任何其他动词都会被拒绝，并返回一条指明应使用哪条语句的消息，例如对 `run` 执行 `SELECT`：

```sql
/*
SELECT * FROM stackql_preview.iac.run WHERE collection = 'demo';
-- FAILS with use INSERT INTO stackql_preview.iac.run to converge or DELETE FROM stackql_preview.iac.run to destroy
*/
```

### 发现 {#discovery}

`SHOW` 和 `DESCRIBE` 列出这些关系及其接受的内容，不需要集合，也不调用 Provider：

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

`SHOW METHODS` 给出关系的动词和必需输入：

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

`SHOW METHODS IN stackql_preview.iac.plan` 列出 `preview`（`SELECT`，需要 `collection` 和 `resources`）和 `apply`（`INSERT`，需要 `collection` 和 `change_set`）。`DESCRIBE stackql_preview.iac.plan` 列出 5 个预览列，`DESCRIBE EXTENDED stackql_preview.iac.aws_vpc_subnet` 列出蓝图的输入。对 `run`、`ledger` 或 `recover` 执行 `DESCRIBE` 时，返回的回答是该关系接受规范而不是列。

## 语句规则 {#statement-rules}

- 始终使用完全限定名称 `stackql_preview.iac.<relation>`。
- `INSERT` 需要列列表和恰好一行 `VALUES`。
- 每个值都是字符串或数值字面量；`concat(...)` 等表达式会被拒绝。JSON 放在 SQL 字符串字面量中。[会话变量](/getting-started/session-variables)（`$name`）会先被解析为字面量，因此可以接受。
- `WHERE` 只接受以 `AND` 连接的 `column = literal` 谓词；`LIKE`、`>`、`OR` 和 `ORDER BY` 会被拒绝。
- 使用 `RETURNING *` 时，语句返回其结果行。不使用时，收敛或销毁仍会运行至完成，不返回任何行，并且只要有任何资源失败或未完成，语句就会失败。
- 失败、出错或未完成的资源会使语句失败，`stackql exec` 以状态 `1` 退出；使用 `RETURNING *` 时仍会返回诊断行。

## 参数 {#parameters}

| 参数 | 使用者 | 规则 |
|--|--|--|
| `collection` | 每条语句 | 必需。账本键前缀、租约范围，也是之后的运行定位同一批资源的方式。 |
| `resources` | `run` `INSERT`、`plan` `SELECT` | 内联的 JSON [资源规范](#resource-specification)。这是预览唯一接受的来源。 |
| `resources_file` | `run` `INSERT` | JSON 规范文件的路径，由 StackQL 进程读取。 |
| `blueprint` | `run` `INSERT` | [蓝图](#blueprints)句柄，例如 `aws_vpc_subnet`；其输入以额外的列提供。 |
| `inputs` | `run` `INSERT`、`plan` | 一个包含绑定输入的 JSON 对象。JSON 数字保留其精度；字符串是字面值，而不是 SQL 或模板。 |
| `inputs_file` | `run` `INSERT`、`plan` | 保存同一对象的文件的路径。提供 `inputs` 或 `inputs_file` 之一，不能同时提供。 |
| `state` | 每条语句 | 可选的目录名，相对于 IaC 状态根目录且位于其中。默认：根目录本身。 |
| `region` 和任何其他列 | `run`、`plan` | StackQL 不使用这些列：它们作为运行的执行范围（Provider 参数）透传。`ledger` 和 `recover` 会拒绝这些列。 |
| `run_id` | `run` | 可选。省略时，StackQL 为每次执行标记一个唯一的 `<UTC timestamp>-<random>` ID；显式指定的 ID 在状态目录内必须唯一。 |
| `prune` | `run` `INSERT`、`plan` `SELECT` | 可选，`0`（默认）或 `1`。为 `1` 时，会删除记录在集合账本中但规范中缺失的资源。参阅[修剪已省略的资源](#pruning-omitted-resources)。自 `v1.2.1028` 起。 |
| `change_set` | `plan` `INSERT` | 必需。预览行中的 `change_set` 字符串。 |
| `keys` | `run` `DELETE` | 可选。用于部分销毁的非空资源键 JSON 数组，例如 `'["aws/ec2/subnet"]'`。 |
| `resource_key` | `ledger`、`recover` | 在 `ledger` 上为可选的过滤条件；在 `recover` 上为必需。 |
| `version`、`outcome`、`identity` | `recover` | 参阅[恢复](#recovery)。 |

<br/>

`INSERT INTO stackql_preview.iac.run` 需要 `blueprint`、`resources` 或 `resources_file` 中的恰好一个。`SELECT FROM stackql_preview.iac.plan` 需要 `collection` 和 `resources`。`ledger` 只接受 `collection`、`state` 和 `resource_key`。`recover` 在 `WHERE` 中接受 `collection`、`state`、`resource_key` 和 `version`，在 `SET` 中只接受 `outcome` 和 `identity`。

## 资源规范 {#resource-specification}

规范是一个由资源组成的 JSON 列表，或者是一个其 `resources` 成员为该列表的对象。资源键必须唯一。每个资源都指明其 Provider、创建它所通过的 `service.resource` 地址、保存其标识的响应字段，以及按该标识定位它的请求参数，同时给出其期望属性及其对其他资源的依赖关系。以下规范来自 [omnisdk 示例](https://github.com/stackql-labs/omnisdk/tree/main/cicd/examples/aws-vpc-subnet)，声明了一个 AWS VPC 和一个依赖于它的子网：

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

| 字段 | 含义 |
|--|--|
| `key` | 集合内唯一的资源键。 |
| `provider`、`address` | Provider，以及创建该资源所通过的 `service.resource`。 |
| `identity` | 保存资源 ID 的响应字段。 |
| `addressed_by` | 在读取、更新和删除时接收该 ID 的请求参数。 |
| `write_once` | 仅在创建资源时发送的请求输入。 |
| `desired` | 每次收敛时都会维护的属性。值可以是带类型的绑定（例如 `{"from": "self", "attribute": "key"}`）、输入、环境值或其他资源的属性。 |
| `inbound` | 依赖关系：`[{"from": "<key>", "as": "<parameter>"}]` 将资源 `<key>` 的标识作为 `<parameter>` 传递，并为创建和销毁确定资源的顺序。 |

<br/>

已停用的 `params` 和 `correlationParam` 字段会被拒绝。完整格式由 [omnisdk](https://github.com/stackql-labs/omnisdk) 定义。

## 收敛 {#converge}

向 `stackql_preview.iac.run` 执行 `INSERT`，并提供规范文件、集合名称和执行范围，即可收敛该集合：

```sql
INSERT INTO stackql_preview.iac.run (resources_file, collection, state, region)
VALUES ('/path/to/resources.json', 'my-collection', 'demo', 'ap-southeast-2')
RETURNING *;
```

结果行包含 `key`（`<collection>/<resource_key>`）、`status` 和 `identity`。再次运行同一语句可检查幂等性：标识不得改变，也不会重复创建任何内容。对于无需更改的资源，同样报告 `status = 'applied'`。应始终使用最新的期望状态文档进行收敛：重新应用较旧的文档本身就是一次更改，并且可能请求删除较旧文档未声明的字段。

### 蓝图 {#blueprints}

蓝图根据少量输入渲染出规范。`aws_vpc_subnet` 是一个 VPC 及其中的一个子网；`region`、`vpc_cidr` 和 `subnet_cidr` 为必需，`vpc_tags` 和 `subnet_tags` 是 JSON 对象。其 CIDR 块不可变，因此对它们的更改会被拒绝，而不是替换资源；标签在创建时应用，不参与收敛：

```sql
INSERT INTO stackql_preview.iac.run (blueprint, collection, region, vpc_cidr, subnet_cidr)
VALUES ('aws_vpc_subnet', 'my-vpc', 'ap-southeast-2', '10.42.0.0/16', '10.42.1.0/24')
RETURNING *;
```

缺少输入时，会在发送任何内容之前失败，例如 `omnisdk: vpc_cidr is required`。

## 预览与应用 {#preview-and-apply}

对 `stackql_preview.iac.plan` 执行带内联规范的 `SELECT`，即可在不更改任何内容的情况下预览收敛：

```sql
SELECT resource_key, action, reason, depends_on, change_set
FROM stackql_preview.iac.plan
WHERE collection = 'my-collection' AND resources = '<inline JSON specification>';
```

`action` 为 `create`、`update`、`replace`、`no-op` 或 `unknown`（例如，依赖于尚未创建的资源的资源会报告此值）。`depends_on` 是一个 JSON 数组。每一行都带有相同的 `change_set`，向同一关系执行 `INSERT` 即可应用它：

```sql
INSERT INTO stackql_preview.iac.plan (collection, change_set)
VALUES ('my-collection', '<change_set>')
RETURNING status;
```

- 使用与预览相同的 `collection`、`state`、范围列和输入。
- 应用时会在集合的租约下重新检查计划；如果状态自预览以来已发生变化，应用会因过时而被拒绝，此时需重新预览。
- 变更集是 SQL 字符串字面量中的 JSON，因此其中的每个 `'` 和每个 `\` 都必须双写。

## 销毁 {#destroy}

对 `stackql_preview.iac.run` 执行 `DELETE`，并使用与收敛相同的集合、状态和范围，即可销毁该集合，依赖方优先：

```sql
DELETE FROM stackql_preview.iac.run
WHERE collection = 'my-collection' AND state = 'demo' AND region = 'ap-southeast-2'
RETURNING *;
```

结果行包含 `key`、`status`，以及资源未被销毁时的 `reason`。`status = 'outstanding'` 的行表示该资源仍然存在，语句会以 `IaC operation did not complete successfully for key <key> (status outstanding); inspect the journal` 报错失败。

添加 `keys` 时只销毁指定的资源。选择为空是错误，被保留的资源所依赖的资源不会被删除：

```sql
DELETE FROM stackql_preview.iac.run
WHERE collection = 'my-collection' AND state = 'demo' AND region = 'ap-southeast-2'
  AND keys = '["aws/ec2/subnet"]'
RETURNING *;
```

部分销毁之后、再次收敛之前，应从规范中删除已删除资源的声明：如果不进行[修剪](#pruning-omitted-resources)，省略某个资源并不会删除它，而重新应用其声明会重新创建它。

## 修剪已省略的资源 {#pruning-omitted-resources}

自 `v1.2.1028` 起，收敛还可以删除规范中不再声明的资源。使用 `prune = 1` 传入完整的期望状态。账本提供每个已省略资源的标识；StackQL 先收敛保留的资源，然后删除已省略的资源，依赖方优先：

```sql
INSERT INTO stackql_preview.iac.run (resources_file, collection, state, region, prune)
VALUES ('/path/to/smaller-collection.json', 'my-collection', 'demo', 'ap-southeast-2', 1)
RETURNING *;
```

如需先审查这些删除，可在预览中添加 `prune = 1`。每个已省略的资源都会以 `action = 'delete'` 和 `reason = 'Omitted from desired state'` 返回，返回的变更集包含该修剪，因此使用 `INSERT INTO stackql_preview.iac.plan` 应用它时，删除的正是预览中的资源：

```sql
SELECT resource_key, action, reason, change_set
FROM stackql_preview.iac.plan
WHERE collection = 'my-collection' AND resources = '<inline JSON specification>' AND prune = 1;
```

在以下情况下，修剪会在任何更改发生之前被拒绝：

- 规范为空：`omnisdk: pruning requires a nonempty desired state; use Destroy to remove the whole collection`。使用 [`DELETE FROM stackql_preview.iac.run`](#destroy) 删除整个集合。
- 某个已省略的资源在账本中没有已确认的标识，例如在运行中断之后：`omnisdk: cannot prune <key> without a confirmed identity`。应先通过[恢复](#recovery)解决它。
- 某个保留的资源依赖于已省略的资源：`omnisdk: cannot prune <key>: retained resource <key> depends on it`。

`prune` 只接受 `0` 或 `1`；其他任何值都会失败并报错 `IaC prune must be 0 or 1`。省略 `prune` 即可保留规范中缺失的资源。

## 账本与状态位置 {#ledger-and-state-location}

状态根目录为 `<approot>/iac`，其中应用程序根路径默认为 StackQL 进程工作目录下的 `.stackql`（或 [`--approot`](/command-line-usage/global-flags) 的值）；`--preview` 中的 `iacStateRoot` 会覆盖它。账本保存在 `<root>/ledger/<collection>/` 中，运行日志保存在 `<root>/journal/` 中；使用 `state = 'demo'` 时，它们会移至 `<root>/demo/ledger/<collection>/` 和 `<root>/demo/journal/`。`state` 值必须是根目录内的相对名称。启用[访问管理](/command-line-usage/access-management)时，根目录还会按调用方的 `tenant` 属性或主体 ID 进一步分区。文件路径（`resources_file`、`inputs_file`、`@file` 覆盖层）指向 StackQL 进程的文件系统，对于 MCP 服务器或 PostgreSQL 线协议服务器而言，即服务器主机的文件系统。

以下查询读取集合中每个资源的标识和阶段：

```sql
SELECT resource_key, identity, phase, version
FROM stackql_preview.iac.ledger
WHERE collection = 'my-collection' AND state = 'demo';
```

账本列为 `address`、`addressed_by`、`collection`、`depends_on`、`identity`、`key`、`phase`（`live` 或 `pending`）、`provider`、`resource_key` 和 `version`。`pending` 行的 `identity` 是先前已提交的标识，并不能证明待定操作已经发生。

对一个部署的每次运行，都应保持 `collection`、`state`、范围列、状态根目录以及任何[文档覆盖层](#provider-overlays)不变：不同的账本位置可能会创建重复的资源。切勿为了绕过错误而删除、移动或编辑账本或日志，也切勿改用新的集合名称来绕过错误；应先检查返回的行和日志。

## 恢复 {#recovery}

中断或失败的操作可能会使账本条目处于 `pending` 状态，例如结果未知的创建，或 Provider 未完成的删除。条目处于待定状态时，销毁会以 `<key> has unresolved intent; recover its outcome before destroying this collection` 报错失败，包含该键的预览会以 `<key> has unresolved intent; recover it before planning` 报错失败。不会自动重放任何操作。

1. 读取该条目并记下其 `version`：

   ```sql
   SELECT resource_key, identity, phase, version
   FROM stackql_preview.iac.ledger
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet';
   ```

2. 在 Provider 处确定真实结果，并确认该操作已不再进行中。应核实操作已完成且资源已就绪，而不仅仅是资源存在；标签不能作为证据。

3. 使用第 1 步中的版本（如果部署使用了状态目录，还需提供 `state`）记录结果。`absent` 用于清除未解决的首次创建：

   ```sql
   UPDATE stackql_preview.iac.recover SET outcome = 'absent'
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet' AND version = '1'
   RETURNING *;
   ```

   `applied` 记录一个已完成的操作及其经核实的标识：

   ```sql
   UPDATE stackql_preview.iac.recover SET outcome = 'applied', identity = 'subnet-0123456789abcdef0'
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet' AND version = '3'
   RETURNING *;
   ```

4. 使用相同的集合、状态、输入和规范再次运行原来的收敛。

除非条目是没有先前标识且没有依赖方的首次创建，否则 `absent` 会被拒绝。`applied` 需要 `identity`，并且不能替换先前的标识。结果行包含 `key`、`identity` 和 `status`（`recovered_absent` 或 `recovered_applied`）。过时的版本会被拒绝（`ledger: version conflict: recovery observed 2, current 1`），非待定状态的条目同样会被拒绝（`<collection>/<key> is not pending`）。每次恢复都会向日志写入一条持久断言。

## Provider 覆盖层 {#provider-overlays}

需要更改 Provider 文档的部署（例如需要已发布 Provider 所缺少的更新路由）可以在收敛之前，使用 [`SET "$.document_merge"`](/getting-started/provider-sessions#document-merge) 对会话所见的 Provider 文档应用覆盖层：

```sql
SET "$.document_merge" = '@/absolute/path/merge.json';

INSERT INTO stackql_preview.iac.run (collection, region, resources_file, inputs_file)
VALUES ('my-collection', 'ap-southeast-2', '/path/to/resources.json', '/path/to/inputs.json')
RETURNING *;

UNSET "$.document_merge";
```

覆盖层的作用范围为会话，因此重新打开的 shell 在继续部署之前需要再次执行 `SET`。

## 通过 MCP 服务器 {#through-the-mcp-server}

以选择启用预览功能的方式启动 [MCP 服务器](/command-line-usage/mcp)，例如 `stackql mcp --mcp.server.type=stdio --preview '{"unstable":true}'`。[`run_select_query`](/mcp/run_select_query) 运行对 `plan` 和 `ledger` 的 `SELECT` 以及 `SHOW` 和 `DESCRIBE`；[`run_mutation_query`](/mcp/run_mutation_query) 运行 `INSERT`、`DELETE` 和 `UPDATE` 语句。每次工具调用都是一个新的会话，因此应将 `SET "$.document_merge" = ...;` 与需要它的语句放在同一个 `sql` 批次中。服务器模式决定每次调用的处理方式：

| 语句 | 类别 | `read_only` | `safe`（默认） | `delete_safe` | `full_access` |
|--|--|--|--|--|--|
| 对 `plan` 或 `ledger` 的 `SELECT`、`SHOW`、`DESCRIBE` | `select` | 允许 | 允许 | 允许 | 允许 |
| `INSERT INTO` `run` 或 `plan`、`UPDATE` `recover` | `mutation_create` | 拒绝 | 需要审批 | 允许 | 允许 |
| `DELETE FROM` `run`；带 `prune` 列的 `INSERT INTO` `run`（自 `v1.2.1028` 起） | `mutation_delete` | 拒绝 | 需要审批 | 需要审批 | 允许 |
| 包含 `SET` 或 `UNSET` 的批次 | `unknown` | 拒绝 | 需要审批 | 需要审批 | 允许 |

<br/>

收敛和销毁所需的时间可能超过服务器的 `request_timeout`。当服务器启用了[任务扩展](/command-line-usage/mcp#tasks)且客户端声明了该扩展时，对 `stackql_preview.iac.run` 的单条 `INSERT` 或 `DELETE`，或对 `stackql_preview.iac.plan` 的单条 `INSERT`，会作为一个任务运行，并有自己的超时时间（默认 30 分钟）；同时带有 `SET` 的批次则同步运行。超时的收敛或销毁可能已经更改了资源，因此重试之前应先读取账本。启用[技能扩展](/command-line-usage/mcp#skills)时，服务器还会提供一个 `stackql-iac` 技能，向智能体描述这些语句。

## 权限 {#permissions}

启用[访问管理](/command-line-usage/access-management)时，收敛需要对 `host/sql/insert` 和 `host/iac/run` 拥有 `execute` 权限，销毁需要对 `host/sql/delete` 和 `host/iac/destroy` 拥有该权限，恢复需要对 `host/sql/update` 和 `host/iac/recover` 拥有该权限，此外还需要资源所需的 Provider 操作和凭据授权。带 `prune = 1` 的收敛，以及为应用包含修剪的变更集而向 `plan` 执行的 `INSERT`，还需要对 `host/iac/destroy` 拥有 `execute` 权限。

## 故障排查 {#troubleshooting}

- `'state' must name a directory inside the iac state root`：使用不含 `..` 的相对名称。
- `ledger accepts collection, state and optional resource_key predicates`：从账本读取中删除 `region` 和其他范围列。
- 销毁时出现凭据错误：`--auth` 配置只会传递给收敛或预览中第一个资源的 Provider。销毁操作以及第一个之后的 Provider，会根据 Provider 文档自身的设置和环境变量解析凭据。
- 失败的运行如果报告其资源已补偿且没有未完成的资源，会在账本中为这些键留下墓碑记录。再次收敛之前，应在 Provider 处核实旧资源已不存在。
