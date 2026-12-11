---
title: StackQL Workbench
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - stackql workbench
  - 桌面應用程式
  - 查詢編輯器
  - sql ide
  - 聊天
  - AI 代理程式
  - mcp
  - github copilot
description: StackQL Workbench 是適用於 Windows 和 macOS 的桌面應用程式，提供聊天介面、Provider 總管、查詢編輯器、Query Library 與活動記錄。
image: "/img/workbench/workbench-chat-chart.png"
slug: /workbench
---

StackQL Workbench 是適用於 Windows 和 macOS 的桌面應用程式，以同一部電腦上安裝的 `stackql` 引擎執行。它提供兩種使用 Provider 的方式：聊天介面，由模型在引擎的安全控制機制下撰寫並執行 StackQL 陳述式；以及搭配 Provider 總管的查詢編輯器，用於您自己撰寫的陳述式。兩者都會以 SQL 顯示每個陳述式，並記錄在活動記錄中。

Workbench 由 StackQL 的 Windows MSI 和 macOS PKG 安裝程式安裝在 `stackql` 二進位檔旁邊。原始碼位於 GitHub 上的 [stackql/stackql-workbench](https://github.com/stackql/stackql-workbench)（MIT 授權）。

## 安裝 {#installing}

Workbench 沒有自己的安裝程式。使用[安裝頁面](/installing-stackql)上的 MSI 或 PKG 安裝 StackQL，Workbench 就會一併安裝。

| 平台 | 安裝程式 | Workbench 的需求 |
|---|---|---|
| Windows x64 和 arm64 | `stackql_windows_amd64.msi` 或 `stackql_windows_arm64.msi`，會將 `stackql-workbench.exe` 安裝在 `stackql.exe` 旁邊，並在「開始」功能表和桌面上建立 **StackQL Workbench** 捷徑。Chocolatey 套件安裝的是同一個 MSI。 | Microsoft Edge WebView2 執行階段，它是 Windows 11 的一部分，大多數 Windows 10 電腦上也已安裝。缺少此執行階段時，Workbench 會在啟動時提示，並提供 Microsoft 安裝說明的連結。 |
| macOS，Apple Silicon 和 Intel | `stackql_darwin_multiarch.pkg`，會將 `StackQL Workbench.app` 安裝到 `/Applications`，並將 `stackql` 安裝到 `/usr/local/bin` | macOS 13 或更新版本。在較舊的 macOS 上，PKG 只會安裝 `stackql`。 |

ZIP 封存檔、Homebrew、PowerShell 安裝指令碼和 Linux 套件只會安裝 `stackql`。安裝程式從 StackQL [v1.1.959](https://github.com/stackql/stackql/releases/tag/v1.1.959) 起包含 Workbench。[v1.2.1028](https://github.com/stackql/stackql/releases/tag/v1.2.1028) 隨附 Workbench 0.2.0。

Workbench 使用與其一同安裝的引擎：Windows 上為同一資料夾中的 `stackql.exe`，macOS 上為 `/usr/local/bin/stackql`。在 **Settings** 中設定的路徑會取代它。已安裝的應用程式不會使用 `STACKQL_BIN` 環境變數，設定此變數時，狀態列會加以說明。

## 視窗 {#the-window}

Workbench 啟動時會顯示聊天。側邊選單可在 **Chat**、**Explorer**、**Library** 和 **Activity** 之間切換，並可開啟 **Settings**。功能表列（**File**、**Edit**、**View**、**Query**、**Providers**、**Help**）也提供這些項目，**View** 則可設定佈景主題：淺色、深色或系統設定。

狀態列會顯示引擎的狀態、版本，以及其在 `127.0.0.1` 上的 Postgres 線路協定接聽程式位址。按一下位址會複製連線字串 `postgres://stackql@127.0.0.1:<port>/stackql?sslmode=disable`，Workbench 執行期間，同一部電腦上的任何 Postgres 用戶端都可以使用它。按一下狀態會顯示引擎二進位檔、其資料資料夾，以及 **Restart** 按鈕。

Workbench 透過兩個獨立的通道連線到引擎。總管和查詢編輯器透過 `127.0.0.1` 上的 Postgres 線路協定，將陳述式傳送到 [`stackql srv`](/command-line-usage/srv)。聊天則透過 stdio，經由引擎的 [MCP 伺服器](/command-line-usage/mcp) `stackql mcp` 進行。Workbench 會自行啟動和停止這兩個處理程序；兩者都不會在應用程式結束後繼續執行。

## 聊天 {#chat}

以自然語言提出與您的 Provider 有關的問題。助理會探索 Provider 公開的內容、撰寫 StackQL 陳述式，並透過引擎的 [MCP 工具](/mcp)執行它們，然後回答。

![StackQL Workbench 中以長條圖回答的聊天回合](/img/workbench/workbench-chat-chart.png)

除了回答之外，回合還可以顯示：

- **步驟**：助理在過程中所做的事，包括每個工具呼叫及其 SQL 或引數、資料列數與持續時間。回合執行期間清單會展開，回合結束時則會收合。清單的標題列會顯示模型供應商所回報的該回合 token 用量：輸入 token、其中從提示詞快取讀取的數量，以及輸出 token。
- **結果集**：回答所依據的資料列，以表格呈現。按一下資料行即可依該資料行排序。卡片上的控制項可顯示陳述式、將資料列下載為 CSV，或在總管的結果方格中開啟這些資料列。
- **圖表**：要求圖表、繪圖或趨勢，助理就會根據結果繪製：長條圖、折線圖、區域圖、圓形圖或散佈圖。**Chart** 和 **Table** 可在同一組資料列的兩種檢視之間切換。

![展開的聊天回合步驟，包含助理執行的 SQL 與結果表格](/img/workbench/workbench-chat-steps.png)

回合上方的標籤會顯示該回合使用的後端與模型、安全模式，若為委派的代理程式，還會顯示其獲得的工具。在得出回答的過程中失敗的陳述式不會列在對話中：助理會修正它並繼續，失敗則會寫入應用程式記錄（**Help -> Show Log File**）。[活動](#activity)檢視會列出助理執行的每個陳述式，無論是否失敗。對話為空白時，Workbench 會根據您已安裝之 Provider 的 [Query Library](#query-library) 項目建議問題。

### 模型後端 {#model-backends}

聊天需要模型後端。總管、查詢編輯器、Query Library 和活動記錄不需要模型後端即可運作。第一次在未設定後端的情況下傳送訊息時，會開啟模型後端設定（**File -> Model Backend...**）。

| 後端 | 登入 | 備註 |
|---|---|---|
| GitHub Copilot | 使用此電腦上 GitHub Copilot CLI 已有的登入。請安裝 CLI 並執行一次 `copilot login`。Workbench 永遠看不到該登入資訊。 | 要求會計入您的 Copilot 方案。**List models** 會列出每個模型及其單次要求的成本。CLI 只會獲得引擎的工具，沒有其他任何東西：沒有 shell，也沒有檔案存取權。 |
| Gemini | API 金鑰 | **List models** 會讀取該金鑰可使用的模型。 |
| Anthropic | API 金鑰 | 同上。 |
| OpenAI-compatible | API 金鑰；本機伺服器可不使用 | 涵蓋 OpenAI，以及實作 Chat Completions API 的本機推論伺服器。請設定伺服器的基底 URL。 |

API 金鑰儲存在作業系統的金鑰鏈中（Windows 認證管理員、macOS 鑰匙圈），每個後端一個，絕不會寫入設定檔，也不會在應用程式中顯示。使用 API 金鑰後端時，模型在單一步驟中要求的多個獨立查詢會同時執行。

GitHub Copilot 後端有一項實驗性設定（預設為關閉），可讓代理程式將跨多個 Provider、服務或資源之要求的各個部分交給子代理程式處理。子代理程式會獲得相同的引擎工具與安全模式，沒有其他。

![StackQL Workbench 設定中的模型後端區段](/img/workbench/workbench-settings-model-backend.png)

### 安全模式與核准 {#safety-modes-and-approvals}

安全模式在訊息方塊旁選擇，並會作為[伺服器模式](/command-line-usage/mcp#server-modes)傳給引擎的 MCP 伺服器。引擎會分類每個陳述式並強制執行該模式；Workbench 不會執行自己的分類器。

| 模式 | `SELECT` 和中繼資料 | `INSERT`、`UPDATE`、`REPLACE` | `DELETE` | `EXEC` |
|---|---|---|---|---|
| Read only | 執行 | 拒絕 | 拒絕 | 拒絕 |
| Safe（預設） | 執行 | 需要核准 | 需要核准 | 需要核准 |
| Delete safe | 執行 | 執行 | 需要核准 | 需要核准 |
| Full access | 執行 | 執行 | 執行 | 執行 |

使用 API 金鑰後端時，需要核准的陳述式會以核准卡片的形式顯示在提出它的步驟上，並附上確切的 SQL，只有在您核准後才會執行。GitHub Copilot CLI 不會轉送引擎的核准要求，因此使用該後端時，需要核准的陳述式會直接被引擎拒絕，而不會詢問您。不需要核准的陳述式仍會執行。

## 總管與查詢編輯器 {#explorer-and-query-editor}

**Explorer** 檢視包含 Provider 樹狀結構、查詢編輯器和結果方格。

![StackQL Workbench 總管，已展開 github Provider，編輯器中有一個查詢及其結果](/img/workbench/workbench-explorer.png)

樹狀結構會列出已安裝的 Provider，並在每個 Provider 下列出其服務、資源、欄位和方法。方法會顯示其 SQL 動詞（`SELECT`、`INSERT`、`UPDATE`、`DELETE`、`EXEC`），以及其 **Inputs**（必要的輸入會加上標記）和 **Outputs**。展開樹狀結構時，會使用 `SHOW` 和 `DESCRIBE` 陳述式從引擎讀取內容。登錄庫中有較新版本的 Provider 會帶有 **UPDATE** 標記。您也可以在總管中：

- 從登錄庫新增 Provider（**Providers -> Add from Registry...**），或從 Provider 的操作功能表更新它
- 使用 **Go to Resource**（Ctrl+P）依名稱跳至資源，或篩選樹狀結構
- 從資源的操作功能表（**Generate SELECT**）或方法的操作功能表（**Generate SELECT statement**、**Generate INSERT statement** 等）產生陳述式。陳述式會以範本形式在新的編輯器索引標籤中開啟，需要填入值的位置為 `<name>`，且不會執行
- 對資源執行 `DESCRIBE EXTENDED`、將欄位名稱插入編輯器，或複製限定名稱

編輯器支援索引標籤、SQL 語法醒目提示，以及根據總管已載入的內容自動完成 Provider、服務、資源和欄位名稱。**Run**（Ctrl+Enter）會逐一執行編輯器中的陳述式；Ctrl+Shift+Enter 則執行選取範圍或游標所在的陳述式。陳述式歷程記錄會列出您執行過的內容（最新的在前），並可在新的索引標籤中開啟陳述式。**Copy as CLI** 會複製該陳述式的 `stackql exec` 命令，在 Windows 上適用於 PowerShell，在 macOS 上適用於 POSIX shell。

在結果方格中，按一下資料行即可依該資料行排序。巢狀 JSON 值會在儲存格檢視器中開啟，支援格式化顯示與複製。結果可匯出為 CSV 或 JSON，或複製為 Markdown 表格。**Messages** 會顯示引擎針對該陳述式的通知，Provider 說明結果為空的原因也會顯示在這裡。引擎無法取消執行中的陳述式，因此長時間執行的查詢會提供 **Stop waiting**，而該陳述式仍可能在引擎中執行完成。

## Query Library {#query-library}

**Library** 檢視會依使用案例分組列出 [StackQL Query Library](pathname:///docs/query-library/) 的項目，並提供搜尋，以及只顯示其 Provider 已安裝之項目的選項。項目會顯示其描述、Provider、要填入的值，以及其查詢與變化形式。**Open in editor** 會在新的編輯器索引標籤中開啟陳述式，需要填入值的位置為 `{{name}}`。不會填入任何值，也不會執行。

![StackQL Workbench 的 Query Library，已開啟一個項目](/img/workbench/workbench-library.png)

Query Library 會從其存放庫擷取並快取；無法連線時，會顯示快取的複本並加以標示。

## 活動 {#activity}

**Activity** 檢視會列出從編輯器執行的每個陳述式，以及助理進行的每次工具呼叫（最新的在前），並顯示時間、執行者（**You** 或 **Agent**）、安全模式、陳述式、持續時間、資料列數和結果（已執行、失敗、遭拒絕、已核准、未核准或已停止等待）。清單可依執行者和結果篩選，目前顯示的清單可儲存為 JSONL。

![StackQL Workbench 活動記錄](/img/workbench/workbench-activity.png)

助理的項目來自引擎的 MCP [稽核記錄](/command-line-usage/mcp#audit-log)，因此結果是引擎本身的決策。稽核記錄沒有資料列數，因此代理程式的項目不會顯示資料列數。

## 憑證 {#credentials}

Provider 憑證就是引擎讀取的環境變數，與 `stackql` 命令相同。請參閱各 Provider 的文件，了解其所需的變數。Workbench 會顯示哪些變數已設定，但絕不會顯示其值。

- **Windows**：引擎會取得您使用者帳戶和電腦的變數。在 Workbench 開啟期間以 `setx` 或在系統設定中設定的變數，會在執行 **Providers -> Reload Credentials** 後使用，此動作會重新啟動引擎。不需要關閉 Workbench。
- **macOS**：從 Finder 或 Dock 啟動的應用程式看不到在 shell 設定檔中匯出的變數，因此請使用憑證檔案。

憑證檔案在 **Settings -> Credentials file** 中設定，並透過 [`--env.file`](/command-line-usage/global-flags) 傳給引擎。dotenv 檔案每行一個 `KEY=VALUE`，因此跨多行的值（例如 Google 服務帳戶金鑰）會使引擎在啟動時以 `expected KEY=VALUE on line N` 停止。請將這類值放在一行中，或使用內含名稱對應值之單層對應的 `.json`、`.yaml` 或 `.toml` 檔案。儲存此設定會重新啟動引擎。

## 設定 {#settings}

**Settings**（Ctrl+,）有兩個區段。每個路徑都可以直接輸入，或使用 **Browse** 選擇。

- **Engine**：`stackql` 的位置、引擎資料資料夾和憑證檔案。資料資料夾是引擎存放其已提取之 Provider 的位置。預設為您主資料夾中的 `.stackql`，`stackql` 命令也使用此資料夾，因此在其中一方提取的 Provider，在另一方也可以使用。儲存引擎設定會重新啟動引擎。
- **Model backend**：請參閱[模型後端](#model-backends)。

Workbench 不會在其安裝資料夾中寫入任何內容。它會依使用者分別存放其狀態：

| 內容 | Windows | macOS |
|---|---|---|
| 設定、陳述式歷程記錄、代理程式稽核記錄和應用程式記錄 | `%APPDATA%\io.stackql.workbench` | `~/Library/Application Support/io.stackql.workbench` |
| 快取的 Provider 圖示與 Query Library | `%LOCALAPPDATA%\io.stackql.workbench` | `~/Library/Caches/io.stackql.workbench` |
| 引擎提取的 Provider | `%USERPROFILE%\.stackql` | `~/.stackql` |

## 鍵盤快速鍵 {#keyboard-shortcuts}

在 macOS 上，請以 Cmd 取代 Ctrl。

| 快速鍵 | 動作 |
|---|---|
| Ctrl+N | 新增聊天 |
| Ctrl+1, Ctrl+2, Ctrl+3, Ctrl+4 | Chat、Explorer、Activity、Library |
| Ctrl+P | 前往資源 |
| Ctrl+B | 顯示或隱藏側邊選單 |
| Ctrl+T | 新增編輯器索引標籤 |
| Ctrl+Enter | 執行 |
| Ctrl+Shift+Enter | 執行選取範圍或目前的陳述式 |
| Ctrl+, | Settings |

Issue 與功能要求請提交至 [stackql/stackql-workbench](https://github.com/stackql/stackql-workbench/issues)，也可以從 **Help -> Report an Issue** 前往。
