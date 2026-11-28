---
title: attach_policy_document
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - mcp
  - attach_policy_document
  - 文件上传
  - model context protocol
description: 接受一份内联策略或合规文档并将其公开为只读 MCP 资源的 MCP 工具，在启用文件扩展时发布
image: "/img/stackql-featured-image.png"
---

以文本形式接受一份策略或合规文档（例如 OPA/Rego 策略、合规控制集或其他 GRC 文档），并将其以只读方式公开为 MCP 资源 `stackql://policies/<id>`，以便智能体在对照该文档检查实时基础设施时可以将其读回。文档仅保存在服务器内存中。自 StackQL 发布版本 `v1.1.975` 起可用。

只有当服务器在启用了[文件扩展](/command-line-usage/mcp#file-uploads)的情况下运行（`server.extensions.files.enabled: true`）时，才会发布该工具。

另请参阅：
[[ MCP 概述 ]](/command-line-usage/mcp) [[ MCP 扩展 ]](/command-line-usage/mcp#mcp-extensions) [[ `run_select_query` ]](/mcp/run_select_query)

* * *

## 输入 {#inputs}

| 参数 | 必填 | 说明 |
|--|--|--|
|`document`|是|以 MCP `FileInput` 形式提供的文件，其字节内联：`id`、`mimeType` 和 `size` 为必需，`data` 携带 base64 编码的内容（RFC 4648，标准字母表，带填充），`name` 和 `digest`（`{"algorithm": "sha-256", "value": "<base64url, unpadded>"}`）为可选。|
|`label`|否|文档的名称。|

<br/>

接受的文件为 `.rego`、`.yaml`、`.yml`、`.json`、`.md`、`.txt` 和 `.csv`，媒体类型须为文本类型（`text/*`、`application/json`、`application/yaml`，或根据内容判断的 `application/octet-stream`）。文档必须是非空的 UTF-8 文本，大小不超过 `server.extensions.files.max_inline_bytes`（默认 1 MiB，最大 2 MiB）。缺少 `data`、base64 无效、`size` 与解码后的字节数不符、文件超过限制、摘要错误、二进制内容或空文件，都会返回工具错误，且不存储任何内容。

* * *

## 输出 {#output}

| 渲染器 | 结构 |
|--|--|
| 文本 + 资源链接 | 一行摘要，以及指向 `stackql://policies/<id>` 的 `resource_link`，其中 `<id>` 由服务器生成 |

<br/>

对返回的 URI 使用 `resources/read` 即可读回该文档。存储的文档在重启后不会保留，超过 100 份文档时会丢弃最早的一份。

* * *

## 门控 {#gating}

在所有服务器模式下均允许。该工具不涉及任何云资源，只写入服务器内存，因此按读取操作分类。审计记录保留文档的名称、媒体类型、大小和摘要，绝不保留其内容。
