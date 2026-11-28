---
title: attach_policy_document
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - mcp
  - attach_policy_document
  - 檔案上傳
  - model context protocol
description: 接受一份內嵌的政策或合規性文件並將其公開為唯讀 MCP 資源的 MCP 工具，於啟用檔案擴充功能時發佈
image: "/img/stackql-featured-image.png"
---

以文字形式接受一份政策或合規性文件，例如 OPA/Rego 政策、合規性控制項集合或其他 GRC 文件，並將其以唯讀方式公開為 MCP 資源 `stackql://policies/<id>`，讓代理程式在依據該文件檢查即時基礎架構時能夠讀回它。文件只保存在伺服器記憶體中。適用於 `v1.1.975` 及更新的 StackQL 發行版本。

只有在伺服器啟用[檔案擴充功能](/command-line-usage/mcp#file-uploads)（`server.extensions.files.enabled: true`）的情況下執行時，才會發佈此工具。

另請參閱：
[[ MCP 概觀 ]](/command-line-usage/mcp) [[ MCP 擴充功能 ]](/command-line-usage/mcp#mcp-extensions) [[ `run_select_query` ]](/mcp/run_select_query)

* * *

## 輸入 {#inputs}

| 引數 | 必要 | 描述 |
|--|--|--|
|`document`|是|以 MCP `FileInput` 表示且位元組內嵌於其中的檔案：`id`、`mimeType` 和 `size` 為必要，`data` 攜帶以 base64 編碼的內容（RFC 4648、標準字母表、含填補），`name` 和 `digest`（`{"algorithm": "sha-256", "value": "<base64url, unpadded>"}`）為選用。|
|`label`|否|文件的名稱。|

<br/>

接受的檔案為 `.rego`、`.yaml`、`.yml`、`.json`、`.md`、`.txt` 和 `.csv`，且須為文字媒體類型（`text/*`、`application/json`、`application/yaml`，或依內容判斷的 `application/octet-stream`）。文件必須是非空白的 UTF-8 文字，且不得大於 `server.extensions.files.max_inline_bytes`（預設 1 MiB，最多 2 MiB）。缺少 `data`、base64 無效、`size` 與解碼後的位元組不符、檔案超過限制、摘要錯誤、二進位內容或空白檔案，都會傳回工具錯誤，且不會儲存任何內容。

* * *

## 輸出 {#output}

| 轉譯器 | 結構 |
|--|--|
| 文字 + 資源連結 | 一行摘要，以及指向 `stackql://policies/<id>` 的 `resource_link`，其中 `<id>` 由伺服器產生 |

<br/>

對傳回的 URI 執行 `resources/read` 即可讀回文件。儲存的文件在重新啟動後不會保留，且超過 100 份文件時，最舊的文件會被捨棄。

* * *

## 管控 {#gating}

在所有伺服器模式中皆允許。此工具不會接觸任何雲端資源，只會寫入伺服器記憶體，因此其分類與讀取相同。稽核記錄會保留文件的名稱、媒體類型、大小和摘要，絕不保留其內容。
