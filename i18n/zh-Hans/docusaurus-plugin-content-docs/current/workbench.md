---
title: StackQL Workbench
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - stackql workbench
  - 桌面应用
  - 查询编辑器
  - SQL IDE
  - 聊天
  - AI 智能体
  - mcp
  - github copilot
description: StackQL Workbench 是适用于 Windows 和 macOS 的桌面应用，提供聊天界面、Provider 资源管理器、查询编辑器、Query Library 和活动日志。
image: "/img/workbench/workbench-chat-chart.png"
slug: /workbench
---

StackQL Workbench 是一款适用于 Windows 和 macOS 的桌面应用，基于同一台计算机上安装的 `stackql` 引擎运行。它提供两种使用 Provider 的方式：一种是聊天界面，由模型在引擎的安全控制下编写并运行 StackQL 语句；另一种是带有 Provider 资源管理器的查询编辑器，用于你自己编写的语句。两者都以 SQL 形式显示每一条语句，并将其记录在活动日志中。

Workbench 由 StackQL 的 Windows MSI 和 macOS PKG 安装程序安装，与 `stackql` 二进制文件位于同一位置。源代码位于 GitHub 上的 [stackql/stackql-workbench](https://github.com/stackql/stackql-workbench)（MIT 许可证）。

## 安装 {#installing}

Workbench 没有单独的安装程序。使用[安装页面](/installing-stackql)中的 MSI 或 PKG 安装 StackQL，Workbench 会随之一起安装。

| 平台 | 安装程序 | Workbench 的要求 |
|---|---|---|
| Windows x64 和 arm64 | `stackql_windows_amd64.msi` 或 `stackql_windows_arm64.msi`，它们将 `stackql-workbench.exe` 安装在 `stackql.exe` 旁边，并在开始菜单和桌面上创建 **StackQL Workbench** 快捷方式。Chocolatey 包安装的是同一个 MSI。 | Microsoft Edge WebView2 运行时，它是 Windows 11 的一部分，大多数 Windows 10 计算机上也已安装。如果缺少该运行时，Workbench 会在启动时给出提示，并提供指向 Microsoft 安装说明的链接。 |
| macOS，Apple 芯片和 Intel | `stackql_darwin_multiarch.pkg`，它将 `StackQL Workbench.app` 安装到 `/Applications`，将 `stackql` 安装到 `/usr/local/bin` | macOS 13 或更高版本。在较旧的 macOS 上，PKG 只安装 `stackql`。 |

ZIP 压缩包、Homebrew、PowerShell 安装脚本和 Linux 软件包只安装 `stackql`。安装程序自 StackQL [v1.1.959](https://github.com/stackql/stackql/releases/tag/v1.1.959) 起包含 Workbench。[v1.2.1028](https://github.com/stackql/stackql/releases/tag/v1.2.1028) 随附 Workbench 0.2.0。

Workbench 使用与其一同安装的引擎：在 Windows 上是同一文件夹中的 `stackql.exe`，在 macOS 上是 `/usr/local/bin/stackql`。在 **Settings** 中设置的路径会取代它。已安装的应用不使用 `STACKQL_BIN` 环境变量；设置了该变量时，状态栏会给出提示。

## 窗口 {#the-window}

Workbench 启动时显示聊天视图。侧边菜单在 **Chat**、**Explorer**、**Library** 和 **Activity** 之间切换，并可打开 **Settings**。菜单栏（**File**、**Edit**、**View**、**Query**、**Providers**、**Help**）提供相同的操作，其中 **View** 用于设置主题：浅色、深色或跟随系统设置。

状态栏显示引擎的状态、版本，以及其在 `127.0.0.1` 上的 Postgres 线协议监听器的地址。点击该地址会复制一个连接字符串 `postgres://stackql@127.0.0.1:<port>/stackql?sslmode=disable`，在 Workbench 运行期间，同一台计算机上的任何 Postgres 客户端都可以使用它。点击状态会显示引擎二进制文件、其数据文件夹和一个 **Restart** 按钮。

Workbench 通过两个独立的通道访问引擎。资源管理器和查询编辑器通过 `127.0.0.1` 上的 Postgres 线协议将语句发送到 [`stackql srv`](/command-line-usage/srv)。聊天则经由引擎的 [MCP 服务器](/command-line-usage/mcp)（`stackql mcp`）通过 stdio 进行。Workbench 自行启动和停止这两个进程；应用退出后，两者都不会继续运行。

## 聊天 {#chat}

用自然语言提出关于你的 Provider 的问题。助手会发现 Provider 公开的内容，编写 StackQL 语句并通过引擎的 [MCP 工具](/mcp)运行它们，然后给出回答。

![StackQL Workbench 中以条形图作答的一轮聊天](/img/workbench/workbench-chat-chart.png)

除了回答之外，一轮对话还可以显示：

- **步骤**：助手在得出回答的过程中所做的操作，包括每次工具调用及其 SQL 或参数、行数和耗时。该列表在这一轮运行期间展开，结束时折叠。列表的标题行显示模型服务商报告的这一轮 token 用量：输入 token、其中有多少是从提示词缓存中读取的，以及输出 token。
- **结果集**：回答所依据的行，以表格形式显示。点击某一列可按该列排序。卡片上的控件可以显示语句、将这些行下载为 CSV，或在资源管理器的结果网格中打开它们。
- **图表**：请求图表、绘图或趋势时，助手会根据结果绘制一个：条形图、折线图、面积图、饼图或散点图。**Chart** 和 **Table** 在同一组行的两种视图之间切换。

![展开的一轮聊天步骤，显示助手运行的 SQL 和结果表格](/img/workbench/workbench-chat-steps.png)

一轮对话上方的标签显示它使用的后端和模型、安全模式，对于委派的智能体，还会显示分配给它的工具。在得出回答的过程中失败的语句不会列在对话中：助手会修正它并继续，失败信息则写入应用日志（**Help -> Show Log File**）。[活动](#activity)视图列出助手运行过的每一条语句，无论是否失败。在空对话下方，Workbench 会根据你已安装的 Provider，从 [Query Library](#query-library) 条目中选取问题作为建议。

### 模型后端 {#model-backends}

聊天需要模型后端。资源管理器、查询编辑器、Query Library 和活动日志无需模型后端即可使用。首次在未设置后端的情况下发送消息时，会打开模型后端设置（**File -> Model Backend...**）。

| 后端 | 登录方式 | 说明 |
|---|---|---|
| GitHub Copilot | 本机上 GitHub Copilot CLI 已有的登录。安装该 CLI 并运行一次 `copilot login`。Workbench 绝不会看到该登录信息。 | 请求会计入你的 Copilot 计划用量。**List models** 会显示每个模型及其单次请求的消耗。CLI 获得的只有引擎的工具：没有 shell，也没有文件访问权限。 |
| Gemini | API 密钥 | **List models** 读取该密钥可用的模型。 |
| Anthropic | API 密钥 | 同上。 |
| OpenAI-compatible | API 密钥，本地服务器则无需密钥 | 涵盖 OpenAI 以及实现了 Chat Completions API 的本地推理服务器。需设置服务器的基础 URL。 |

API 密钥存储在操作系统的凭据存储（Windows 凭据管理器、macOS 钥匙串）中，每个后端一个，绝不会写入设置文件，也不会在应用中显示。使用 API 密钥后端时，模型在同一步中请求的相互独立的查询会同时运行。

GitHub Copilot 后端有一项实验性设置（默认关闭），允许智能体将跨越多个 Provider、服务或资源的请求中的各个部分交给子智能体处理。子智能体获得相同的引擎工具和安全模式，别无其他。

![StackQL Workbench 设置中的模型后端部分](/img/workbench/workbench-settings-model-backend.png)

### 安全模式与审批 {#safety-modes-and-approvals}

安全模式在消息框旁边选择，并作为[服务器模式](/command-line-usage/mcp#server-modes)传递给引擎的 MCP 服务器。引擎对每条语句进行分类并强制执行该模式；Workbench 本身不运行分类器。

| 模式 | `SELECT` 和元数据 | `INSERT`、`UPDATE`、`REPLACE` | `DELETE` | `EXEC` |
|---|---|---|---|---|
| Read only | 运行 | 拒绝 | 拒绝 | 拒绝 |
| Safe（默认） | 运行 | 需要审批 | 需要审批 | 需要审批 |
| Delete safe | 运行 | 运行 | 需要审批 | 需要审批 |
| Full access | 运行 | 运行 | 运行 | 运行 |

使用 API 密钥后端时，需要审批的语句会以审批卡片的形式显示在提出它的步骤上，并附带确切的 SQL，只有在你批准后才会运行。GitHub Copilot CLI 不会转发引擎的审批请求，因此使用该后端时，需要审批的语句会被引擎拒绝，而不是询问你。无需审批的语句仍会运行。

## 资源管理器和查询编辑器 {#explorer-and-query-editor}

**Explorer** 视图包含 Provider 树、查询编辑器和结果网格。

![StackQL Workbench 资源管理器，其中展开了 github Provider，编辑器中有一个查询及其结果](/img/workbench/workbench-explorer.png)

树中列出已安装的 Provider，以及每个 Provider 下的服务、资源、字段和方法。方法会显示其 SQL 动词（`SELECT`、`INSERT`、`UPDATE`、`DELETE`、`EXEC`），以及其 **Inputs**（标出了必需的输入）和 **Outputs**。树的内容在你展开时通过 `SHOW` 和 `DESCRIBE` 语句从引擎读取。如果注册表中有某个 Provider 的更新版本，该 Provider 会带有 **UPDATE** 标记。在资源管理器中还可以：

- 从注册表添加 Provider（**Providers -> Add from Registry...**），或通过其上下文菜单更新 Provider
- 使用 **Go to Resource**（Ctrl+P）按名称跳转到某个资源，或过滤树
- 从资源的上下文菜单（**Generate SELECT**）或方法的上下文菜单（**Generate SELECT statement**、**Generate INSERT statement** 等）生成语句。语句作为模板在新的编辑器标签页中打开，需要填值的位置为 `<name>`，并且不会运行
- 对资源运行 `DESCRIBE EXTENDED`，将字段名插入编辑器，或复制限定名称

编辑器支持标签页、SQL 语法高亮，以及根据资源管理器已加载的内容补全 Provider、服务、资源和字段名称。**Run**（Ctrl+Enter）逐条运行编辑器中的语句；Ctrl+Shift+Enter 运行所选内容或光标所在的语句。语句历史记录按从新到旧的顺序列出你运行过的语句，并可在新标签页中打开某条语句。**Copy as CLI** 会复制该语句对应的 `stackql exec` 命令，在 Windows 上适用于 PowerShell，在 macOS 上适用于 POSIX shell。

在结果网格中，点击某一列可按该列排序。嵌套的 JSON 值会在单元格查看器中打开，支持格式化显示和复制。结果可以导出为 CSV 或 JSON，也可以复制为 Markdown 表格。**Messages** 显示引擎针对该语句的通知，Provider 返回空结果的原因就显示在这里。引擎无法取消正在运行的语句，因此长时间运行的查询会提供 **Stop waiting**，而该语句仍可能在引擎中完成。

## Query Library {#query-library}

**Library** 视图列出 [StackQL Query Library](pathname:///docs/query-library/) 中的条目，按使用场景分组，支持搜索，并可选择只显示其 Provider 已安装的条目。每个条目显示其说明、所涉及的 Provider、需要填写的值，以及其查询和变体。**Open in editor** 会在新的编辑器标签页中打开该语句，需要填值的位置为 `{{name}}`。不会填入任何值，也不会运行。

![StackQL Workbench 的 Query Library，其中打开了一个条目](/img/workbench/workbench-library.png)

Query Library 从其仓库获取并缓存；无法访问仓库时，会显示缓存的副本并加以标注。

## 活动 {#activity}

**Activity** 视图按从新到旧的顺序列出从编辑器运行的每一条语句以及助手进行的每一次工具调用，并显示时间、运行者（**You** 或 **Agent**）、安全模式、语句、耗时、行数和结果（已运行、失败、被拒绝、已批准、已驳回或已停止等待）。可以按运行者和结果过滤，当前显示的列表可以保存为 JSONL。

![StackQL Workbench 的活动日志](/img/workbench/workbench-activity.png)

助手的条目来自引擎的 MCP [审计日志](/command-line-usage/mcp#audit-log)，因此结果是引擎自身的决定。审计日志不包含行数，因此智能体的行不显示行数。

## 凭据 {#credentials}

Provider 凭据是引擎读取的环境变量，与 `stackql` 命令相同。各 Provider 需要哪些变量，请参阅其文档。Workbench 会显示哪些变量已设置，但绝不显示它们的值。

- **Windows**：引擎获取你的用户账号和计算机的变量。在 Workbench 打开期间通过 `setx` 或系统设置设置的变量，会在执行 **Providers -> Reload Credentials** 后生效，该操作会重启引擎。无需关闭 Workbench。
- **macOS**：从访达或程序坞启动的应用看不到在 shell 配置文件中导出的变量，因此请使用凭据文件。

凭据文件在 **Settings -> Credentials file** 中设置，并通过 [`--env.file`](/command-line-usage/global-flags) 传递给引擎。dotenv 文件每行一个 `KEY=VALUE`，因此跨越多行的值（例如 Google 服务账号密钥）会使引擎在启动时停止，并报告 `expected KEY=VALUE on line N`。应将此类值放在一行中，或使用包含名称到值的扁平映射的 `.json`、`.yaml` 或 `.toml` 文件。保存该设置会重启引擎。

## 设置 {#settings}

**Settings**（Ctrl+,）包含两个部分。每个路径都可以手动输入，或通过 **Browse** 选择。

- **Engine**：`stackql` 的位置、引擎数据文件夹和凭据文件。数据文件夹是引擎存放已拉取 Provider 的位置。默认是你主目录中的 `.stackql`，`stackql` 命令也使用该文件夹，因此在其中一方拉取的 Provider 在另一方中也可用。保存引擎设置会重启引擎。
- **Model backend**：请参阅[模型后端](#model-backends)。

Workbench 不会向其安装文件夹写入任何内容。它按用户保存状态：

| 内容 | Windows | macOS |
|---|---|---|
| 设置、语句历史记录、智能体审计日志和应用日志 | `%APPDATA%\io.stackql.workbench` | `~/Library/Application Support/io.stackql.workbench` |
| 缓存的 Provider 图标和 Query Library | `%LOCALAPPDATA%\io.stackql.workbench` | `~/Library/Caches/io.stackql.workbench` |
| 引擎拉取的 Provider | `%USERPROFILE%\.stackql` | `~/.stackql` |

## 键盘快捷键 {#keyboard-shortcuts}

在 macOS 上，用 Cmd 代替 Ctrl。

| 快捷键 | 操作 |
|---|---|
| Ctrl+N | 新建聊天 |
| Ctrl+1, Ctrl+2, Ctrl+3, Ctrl+4 | Chat, Explorer, Activity, Library |
| Ctrl+P | 转到资源 |
| Ctrl+B | 显示或隐藏侧边菜单 |
| Ctrl+T | 新建编辑器标签页 |
| Ctrl+Enter | 运行 |
| Ctrl+Shift+Enter | 运行所选内容或当前语句 |
| Ctrl+, | Settings |

Issue 和功能请求请提交到 [stackql/stackql-workbench](https://github.com/stackql/stackql-workbench/issues)，也可以通过 **Help -> Report an Issue** 访问。
