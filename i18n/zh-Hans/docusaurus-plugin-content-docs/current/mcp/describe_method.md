---
title: describe_method
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - mcp
  - describe_method
  - model context protocol
description: 返回单个 StackQL 访问方法的带类型 I/O 契约的 MCP 工具，嵌套 schema 按深度或路径展开
image: "/img/stackql-featured-image.png"
---

返回单个访问方法的带类型 I/O 契约：其输入（包括请求体字段）以及每一行的响应字段。智能体从这里获取列名：每一行都带有一个 `param_type`，其值为 `input_required`（必需的精确匹配 `WHERE` 谓词）、`input_optional` 或 `output`（`SELECT` 或 `RETURNING` 可以引用的字段）。资源没有单一的字段列表，因为每个方法返回各自的结构，因此在首次查询某个方法之前，应先对从 [`list_methods`](/mcp/list_methods) 中选定的该方法调用此工具。

自 `v1.1.959` 起，结果默认是浅层的：嵌套的对象和数组展开一层，在 schema 继续延伸之处给出子项数量和截断标记，并且不包含说明。使用 `depth` 和 `path` 可深入到嵌套字段，使用 `descriptions` 可包含字段说明。发现过程读取经过验证的 Provider 文档，不会调用 Provider API。在更早的发布版本中，该工具始终返回完整的扩展契约。

另请参阅：
[[ MCP 概述 ]](/command-line-usage/mcp) [[ `list_methods` ]](/mcp/list_methods) [[ `run_select_query` ]](/mcp/run_select_query)

* * *

## 输入 {#inputs}

| 参数 | 必填 | 说明 |
|--|--|--|
|`provider`|是|Provider 名称。|
|`service`|是|该 Provider 下的服务。|
|`resource`|是|`provider.service` 下的资源。|
|`method`|是|[`list_methods`](/mcp/list_methods) 返回的方法名称。|
|`depth`|否|要展开的嵌套 schema 层数。默认为 `1`，最大为 `32`。|
|`path`|否|指向要展开的嵌套字段的点分路径，用于代替展开整个契约，例如 `data__networkInterfaces.accessConfigs`。数组项会被隐式遍历。|
|`descriptions`|否|`true` 时包含字段说明。默认为 `false`。|
|`param_type`|否|仅返回 `input`、`output`、`input_required` 或 `input_optional` 字段。|
|`include_global`|否|`true` 时包含 Provider 文档全局声明（而非按方法声明）的可选查询控制项。默认为 `false`。|
|`format`|否|文本渲染方式：`markdown` 或 `json`。省略时，使用服务器的渲染设置。|

<br/>

单次展开的结果最多包含 4096 个 schema 节点；更大的结果会失败，并返回一条要求使用更窄的 `path` 或 `depth` 的错误。同样的结果也可以在 SQL 中通过 [`DESCRIBE METHOD`](/language-spec/describe) 和 `stackql_preview.metadata.method_fields` 关系获得。

<br/>

:::info

标识符不能包含空白字符、分号或反斜杠；此类输入会在构建任何语句之前被拒绝。从 `v1.2.1025` 起，Provider 名称还不能包含引号、反引号、斜杠或 `..`，否则会被拒绝并报错 `forbidden characters in provider`。

:::

* * *

## 输出 {#output}

| 渲染器 | 结构 |
|--|--|
| KV | 每个输入和输出字段一行：名称、类型、`param_type`（`input_required`、`input_optional` 或 `output`）、`shape`（JSON Schema 的一个子集，包含属性或数组项、枚举、格式、线路级名称、子项数量和截断标记），以及在使用 `descriptions` 时的说明 |

* * *

## 门控 {#gating}

在所有服务器模式下均允许。只读。

* * *

## 示例 {#example}

在任何已注册 StackQL MCP 服务器的 MCP 客户端中试用以下提示词：

```
Show me everything I need to know to call the insert method  
on Google Compute networks -- required parameters,  
optional parameters, and the request body shape.
```

以下是 Claude Desktop 中的示例：

<video autoPlay loop muted playsInline style={{maxWidth: '600px', width: '100%', display: 'block', margin: '0 auto', border: 'none', outline: 'none'}}>
  <source src="/img/videos/claude_desktop_mcp_describe_method_web.webm" type="video/webm" />
  <source src="/img/videos/claude_desktop_mcp_describe_method_web.mp4" type="video/mp4" />
</video>
