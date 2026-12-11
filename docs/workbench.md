---
title: StackQL Workbench
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - stackql workbench
  - desktop app
  - query editor
  - sql ide
  - chat
  - ai agents
  - mcp
  - github copilot
description: StackQL Workbench is a desktop app for Windows and macOS with a chat interface, a provider explorer, a query editor, the query library and an activity log.
image: "/img/workbench/workbench-chat-chart.png"
slug: /workbench
---

StackQL Workbench is a desktop app for Windows and macOS that runs against the `stackql` engine installed on the same machine. It has two ways of working with providers: a chat interface, in which a model writes and runs StackQL statements under the engine's safety controls, and a query editor with a provider explorer for statements you write yourself. Both show every statement as SQL and record it in an activity log.

Workbench is installed by the StackQL Windows MSI and macOS PKG installers, beside the `stackql` binary. The source is in [stackql/stackql-workbench](https://github.com/stackql/stackql-workbench) on GitHub (MIT license).

## Installing {#installing}

Workbench has no installer of its own. Install StackQL with the MSI or the PKG from the [installation page](/installing-stackql) and Workbench is installed with it.

| Platform | Installer | What Workbench needs |
|---|---|---|
| Windows x64 and arm64 | `stackql_windows_amd64.msi` or `stackql_windows_arm64.msi`, which install `stackql-workbench.exe` beside `stackql.exe`, with **StackQL Workbench** shortcuts in the Start Menu and on the desktop. The Chocolatey package installs the same MSI. | The Microsoft Edge WebView2 runtime, which is part of Windows 11 and is on most Windows 10 machines. Where it is missing, Workbench says so when it starts, with a link to Microsoft's installation instructions. |
| macOS, Apple Silicon and Intel | `stackql_darwin_multiarch.pkg`, which installs `StackQL Workbench.app` to `/Applications` and `stackql` to `/usr/local/bin` | macOS 13 or later. On an older macOS the PKG installs `stackql` only. |

The ZIP archives, Homebrew, the PowerShell install script and the Linux packages install `stackql` only. The installers include Workbench from StackQL [v1.1.959](https://github.com/stackql/stackql/releases/tag/v1.1.959). [v1.2.1028](https://github.com/stackql/stackql/releases/tag/v1.2.1028) ships Workbench 0.2.0.

Workbench uses the engine it was installed with: `stackql.exe` in the same folder on Windows, `/usr/local/bin/stackql` on macOS. A path set under **Settings** replaces it. The `STACKQL_BIN` environment variable is not used by an installed app, and the status bar says so when it is set.

## The window {#the-window}

Workbench opens in chat. The side menu switches between **Chat**, **Explorer**, **Library** and **Activity**, and opens **Settings**. The menu bar (**File**, **Edit**, **View**, **Query**, **Providers**, **Help**) repeats those, and **View** sets the theme: light, dark or the system setting.

The status bar shows the engine's state, its version and the address of its Postgres wire listener on `127.0.0.1`. Clicking the address copies a connection string, `postgres://stackql@127.0.0.1:<port>/stackql?sslmode=disable`, which any Postgres client on the same machine can use while Workbench is running. Clicking the state shows the engine binary, its data folder and a **Restart** button.

Workbench reaches the engine over two separate channels. The explorer and the query editor send statements to [`stackql srv`](/command-line-usage/srv) over the Postgres wire protocol on `127.0.0.1`. Chat goes through the engine's [MCP server](/command-line-usage/mcp), `stackql mcp`, over stdio. Workbench starts and stops both processes itself; neither outlives the app.

## Chat {#chat}

Ask a question about your providers in plain language. The assistant discovers what the providers expose, writes StackQL statements and runs them through the engine's [MCP tools](/mcp), then answers.

![A chat turn in StackQL Workbench answered with a bar chart](/img/workbench/workbench-chat-chart.png)

Along with its answer, a turn can show:

- **Steps**: what the assistant did on the way, each tool call with its SQL or arguments, its row count and duration. The list is open while the turn runs and folds away when it ends. The line that heads it shows the turn's token use as the model provider reported it: tokens in, how many of those were read from the prompt cache, and tokens out.
- **Result set**: the rows the answer rests on, as a table. Click a column to sort by it. The controls on the card show the statement, download the rows as CSV, or open them in the results grid of the explorer.
- **Charts**: ask for a chart, a plot or a trend and the assistant draws one from the result: bars, a line, an area, a pie or a scatter chart. **Chart** and **Table** switch between the two views of the same rows.

![The steps of a chat turn opened, with the SQL the assistant ran and the result table](/img/workbench/workbench-chat-steps.png)

The chips above a turn show the backend and the model it used, the safety mode, and, for a delegated agent, the tools it was given. A statement that fails on the way to an answer is not listed in the conversation: the assistant corrects it and carries on, and the failure is written to the app's log (**Help -> Show Log File**). The [Activity](#activity) view lists every statement the assistant ran, failed or not. Under an empty conversation, Workbench suggests questions taken from [query library](#query-library) entries for the providers you have installed.

### Model backends {#model-backends}

Chat needs a model backend. The explorer, the query editor, the library and the activity log work without one. The first time you send a message with no backend set, the model backend settings open (**File -> Model Backend...**).

| Backend | Sign-in | Notes |
|---|---|---|
| GitHub Copilot | The sign-in the GitHub Copilot CLI already has on this machine. Install the CLI and run `copilot login` once. Workbench never sees the sign-in. | Requests count against your Copilot plan. **List models** shows each model with what one request costs. The CLI is given the engine's tools and nothing else: no shell and no file access. |
| Gemini | API key | **List models** reads the models the key can use. |
| Anthropic | API key | As above. |
| OpenAI-compatible | API key, or none for a local server | Covers OpenAI and local inference servers that implement the Chat Completions API. Set the server's base URL. |

API keys are stored in the operating system's keychain (Windows Credential Manager, the macOS Keychain), one per backend, and are never written to the settings file or shown in the app. With an API key backend, independent queries that the model asks for in one step run at the same time.

The GitHub Copilot backend has an experimental setting, off by default, that lets the agent hand the parts of a request that spans several providers, services or resources to subagents. A subagent gets the same engine tools and safety mode and nothing else.

![The model backend section of the StackQL Workbench settings](/img/workbench/workbench-settings-model-backend.png)

### Safety modes and approvals {#safety-modes-and-approvals}

The safety mode is chosen next to the message box and is passed to the engine's MCP server as its [server mode](/command-line-usage/mcp#server-modes). The engine classifies each statement and enforces the mode; Workbench does not run a classifier of its own.

| Mode | `SELECT` and metadata | `INSERT`, `UPDATE`, `REPLACE` | `DELETE` | `EXEC` |
|---|---|---|---|---|
| Read only | run | refused | refused | refused |
| Safe (default) | run | needs approval | needs approval | needs approval |
| Delete safe | run | run | needs approval | needs approval |
| Full access | run | run | run | run |

With an API key backend, a statement that needs approval appears as an approval card on the step that proposed it, with the exact SQL, and runs only if you approve it. The GitHub Copilot CLI does not pass the engine's approval request on, so with that backend a statement that needs approval is refused by the engine instead of asked about. Statements that need no approval still run.

## Explorer and query editor {#explorer-and-query-editor}

The **Explorer** view holds the provider tree, the query editor and the results grid.

![The StackQL Workbench explorer with the github provider expanded, a query in the editor and its results](/img/workbench/workbench-explorer.png)

The tree lists the installed providers and, under each, its services, resources, fields and methods. A method shows its SQL verb (`SELECT`, `INSERT`, `UPDATE`, `DELETE`, `EXEC`) and its **Inputs**, with the required ones marked, and **Outputs**. The tree is read from the engine with `SHOW` and `DESCRIBE` statements as you open it. A provider with a newer version in the registry carries an **UPDATE** marker. From the explorer you can also:

- add a provider from the registry (**Providers -> Add from Registry...**), or update one from its context menu
- jump to a resource by name with **Go to Resource** (Ctrl+P), or filter the tree
- generate a statement from the context menu of a resource (**Generate SELECT**) or a method (**Generate SELECT statement**, **Generate INSERT statement** and so on). It opens in a new editor tab as a template, with `<name>` where a value is needed, and does not run
- run `DESCRIBE EXTENDED` on a resource, insert a field name into the editor, or copy a qualified name

The editor has tabs, SQL syntax highlighting and completion of provider, service, resource and field names from what the explorer has loaded. **Run** (Ctrl+Enter) runs the editor's statements one at a time; Ctrl+Shift+Enter runs the selection or the statement under the cursor. The statement history lists what you have run, most recent first, and opens a statement in a new tab. **Copy as CLI** copies a `stackql exec` command for the statement, for PowerShell on Windows and a POSIX shell on macOS.

In the results grid, click a column to sort by it. Nested JSON values open in a cell viewer with pretty printing and copy. A result can be exported as CSV or JSON, or copied as a Markdown table. **Messages** shows the engine's notices for the statement, which is where a provider's reason for an empty result appears. The engine cannot cancel a running statement, so a long query offers **Stop waiting**, and the statement may still complete in the engine.

## Query library {#query-library}

The **Library** view lists the entries of the [StackQL query library](pathname:///docs/query-library/), grouped by use case, with search and an option to show only entries whose providers are installed. An entry shows its description, its providers, the values to fill in and its query and variations. **Open in editor** opens the statement in a new editor tab, with `{{name}}` where a value goes. Nothing is filled in or run.

![The StackQL Workbench query library with an entry open](/img/workbench/workbench-library.png)

The library is fetched from the query library's repository and cached; when it cannot be reached, the cached copy is shown and marked as such.

## Activity {#activity}

The **Activity** view lists every statement run from the editor and every tool call the assistant made, newest first, with the time, who ran it (**You** or **Agent**), the safety mode, the statement, the duration, the row count and the outcome (ran, failed, refused, approved, declined or stopped waiting). It can be filtered by who ran a statement and by outcome, and the list shown can be saved as JSONL.

![The StackQL Workbench activity log](/img/workbench/workbench-activity.png)

The assistant's entries come from the engine's MCP [audit log](/command-line-usage/mcp#audit-log), so the outcome is the engine's own decision. The audit log has no row count, so agent rows show none.

## Credentials {#credentials}

Provider credentials are the environment variables the engine reads, as for the `stackql` command. See each provider's documentation for the variables it needs. Workbench shows which variables are set and never shows their values.

- **Windows**: the engine gets the variables of your user account and of the machine. A variable set while Workbench is open, with `setx` or in the system settings, is used after **Providers -> Reload Credentials**, which restarts the engine. Workbench does not need to be closed.
- **macOS**: an app started from Finder or the Dock does not see variables exported in a shell profile, so use a credentials file.

A credentials file is set under **Settings -> Credentials file** and passed to the engine with [`--env.file`](/command-line-usage/global-flags). A dotenv file takes one `KEY=VALUE` per line, so a value that spans several lines, such as a Google service account key, stops the engine at startup with `expected KEY=VALUE on line N`. Put such a value on one line, or use a `.json`, `.yaml` or `.toml` file holding a flat mapping of names to values. Saving the setting restarts the engine.

## Settings {#settings}

**Settings** (Ctrl+,) has two sections. Every path can be typed or chosen with **Browse**.

- **Engine**: the `stackql` location, the engine data folder and the credentials file. The data folder is where the engine keeps the providers it has pulled. By default it is `.stackql` in your home folder, which the `stackql` command uses too, so a provider pulled in one is available in the other. Saving the engine settings restarts the engine.
- **Model backend**: see [Model backends](#model-backends).

Workbench writes nothing to the folder it is installed in. It keeps its state per user:

| What | Windows | macOS |
|---|---|---|
| Settings, statement history, the agent audit log and the app's log | `%APPDATA%\io.stackql.workbench` | `~/Library/Application Support/io.stackql.workbench` |
| Cached provider icons and query library | `%LOCALAPPDATA%\io.stackql.workbench` | `~/Library/Caches/io.stackql.workbench` |
| Providers pulled by the engine | `%USERPROFILE%\.stackql` | `~/.stackql` |

## Keyboard shortcuts {#keyboard-shortcuts}

Use Cmd in place of Ctrl on macOS.

| Shortcut | Action |
|---|---|
| Ctrl+N | New chat |
| Ctrl+1, Ctrl+2, Ctrl+3, Ctrl+4 | Chat, Explorer, Activity, Library |
| Ctrl+P | Go to a resource |
| Ctrl+B | Show or hide the side menu |
| Ctrl+T | New editor tab |
| Ctrl+Enter | Run |
| Ctrl+Shift+Enter | Run the selection or the current statement |
| Ctrl+, | Settings |

Issues and feature requests go to [stackql/stackql-workbench](https://github.com/stackql/stackql-workbench/issues), also reachable from **Help -> Report an Issue**.
