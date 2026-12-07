---
title: describe_method
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - mcp
  - describe_method
  - model context protocol
description: 傳回單一 StackQL 存取方法具型別 I/O 契約的 MCP 工具，巢狀 schema 可依深度或路徑展開
image: "/img/stackql-featured-image.png"
---

傳回單一存取方法的具型別 I/O 契約：其輸入（包括要求本文欄位），以及每個資料列的回應欄位。代理程式從這裡取得資料行名稱：每一資料列都帶有 `param_type`，其值為 `input_required`（必要的完全比對 `WHERE` 述詞）、`input_optional` 或 `output`（`SELECT` 或 `RETURNING` 可以參照的欄位）。資源沒有單一的欄位清單，因為每個方法都傳回各自的結構，所以在第一次對某個方法執行查詢之前，請先對從 [`list_methods`](/mcp/list_methods) 選出的該方法呼叫此工具。

從 `v1.1.959` 起，結果預設為淺層：巢狀物件與陣列只展開一層，schema 還有後續內容之處會附上子項目計數與截斷標記，且不包含描述。請使用 `depth` 和 `path` 深入巢狀欄位，並使用 `descriptions` 納入欄位描述。探索作業會讀取經過驗證的 Provider 文件，不會呼叫任何 Provider API。在較早的發行版本中，此工具一律傳回完整的延伸契約。

另請參閱：
[[ MCP 概觀 ]](/command-line-usage/mcp) [[ `list_methods` ]](/mcp/list_methods) [[ `run_select_query` ]](/mcp/run_select_query)

* * *

## 輸入 {#inputs}

| 引數 | 必要 | 描述 |
|--|--|--|
|`provider`|是|Provider 名稱。|
|`service`|是|該 Provider 下的服務。|
|`resource`|是|`provider.service` 下的資源。|
|`method`|是|[`list_methods`](/mcp/list_methods) 所傳回的方法名稱。|
|`depth`|否|要展開的巢狀 schema 層數。預設為 `1`，最大值為 `32`。|
|`path`|否|要展開的巢狀欄位的點分隔路徑，用來取代整份契約，例如 `data__networkInterfaces.accessConfigs`。陣列項目會以隱含方式周遊。|
|`descriptions`|否|`true` 會納入欄位描述。預設為 `false`。|
|`param_type`|否|只傳回 `input`、`output`、`input_required` 或 `input_optional` 欄位。|
|`include_global`|否|`true` 會納入 Provider 文件以全域方式（而非依方法）宣告的選用查詢控制項。預設為 `false`。|
|`format`|否|文字轉譯格式：`markdown` 或 `json`。省略時，使用伺服器的轉譯設定。|

<br/>

一個檢視最多包含 4096 個 schema 節點；更大的檢視會失敗，並以錯誤要求提供範圍更窄的 `path` 或 `depth`。相同的檢視也可以在 SQL 中透過 [`DESCRIBE METHOD`](/language-spec/describe) 和 `stackql_preview.metadata.method_fields` 關聯取得。

<br/>

:::info

識別碼不得包含空白字元、分號或反斜線；此類輸入會在建立任何陳述式之前遭到拒絕。從 `v1.2.1025` 起，Provider 名稱也不得包含引號、反引號、斜線或 `..`，否則會以 `forbidden characters in provider` 遭到拒絕。

:::

* * *

## 輸出 {#output}

| 轉譯器 | 結構 |
|--|--|
| KV | 每個輸入與輸出欄位各一資料列：名稱、型別、`param_type`（`input_required`、`input_optional` 或 `output`）、`shape`（JSON Schema 的子集，包含屬性或項目、列舉、格式、線路名稱、子項目計數與截斷標記），以及使用 `descriptions` 時的描述 |

* * *

## 管控 {#gating}

在所有伺服器模式下皆允許。唯讀。

* * *

## 範例 {#example}

請在任何已註冊 StackQL MCP 伺服器的 MCP 用戶端中試用以下提示詞：

```
Show me everything I need to know to call the insert method  
on Google Compute networks -- required parameters,  
optional parameters, and the request body shape.
```

以下是在 Claude Desktop 中的範例：

<video autoPlay loop muted playsInline style={{maxWidth: '600px', width: '100%', display: 'block', margin: '0 auto', border: 'none', outline: 'none'}}>
  <source src="/img/videos/claude_desktop_mcp_describe_method_web.webm" type="video/webm" />
  <source src="/img/videos/claude_desktop_mcp_describe_method_web.mp4" type="video/mp4" />
</video>
