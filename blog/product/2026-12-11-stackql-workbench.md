---
slug: stackql-workbench
title: "StackQL Workbench: a Desktop App for StackQL on Windows and macOS"
hide_table_of_contents: false
authors:
  - jeffreyaven
image: "/img/workbench/workbench-chat-chart.png"
description: "StackQL Workbench, a desktop app with a chat interface, a provider explorer and a query editor over the local stackql engine, is installed by the StackQL Windows MSI and macOS PKG."
keywords: [stackql, stackql workbench, desktop app, query editor, chat, ai agents, mcp, github copilot, windows, macos]
tags: [stackql, workbench, desktop, chat, mcp, release]
---

StackQL Workbench is a desktop app for Windows and macOS that runs against the `stackql` engine installed on the same machine. The StackQL Windows MSI (x64 and arm64) and macOS PKG install it beside the `stackql` binary, from StackQL [v1.1.959](https://github.com/stackql/stackql/releases/tag/v1.1.959). The current release, [v1.2.1028](https://github.com/stackql/stackql/releases/tag/v1.2.1028), ships Workbench 0.2.0.

<!-- truncate -->

![A chat turn in StackQL Workbench answered with a bar chart](/img/workbench/workbench-chat-chart.png)

## What it does

Workbench has a chat interface and a query editor, both working through the engine and both showing every statement as SQL.

- **Chat**: ask about your providers in plain language. The assistant runs StackQL statements through the engine's [MCP server](/command-line-usage/mcp) and answers with the result as a sortable table, or as a chart when you ask for one. The statements it ran are listed as steps in the turn, with the tokens the turn used.
- **Model backends**: GitHub Copilot through the Copilot CLI and the sign-in it already has, or an API key for Gemini, Anthropic or an OpenAI-compatible server, including a local one. API keys are stored in the operating system's keychain.
- **Safety modes**: read only, safe, delete safe and full access, enforced by the engine. In safe mode, a change proposed by an API key backend's model waits for your approval, with the exact SQL shown.
- **Explorer and query editor**: a provider tree down to the inputs and outputs of each method, editor tabs with completion, statement templates generated from methods, a results grid with sorting, a JSON cell viewer and CSV and JSON export, and a `stackql exec` command copied from any statement.
- **Query library**: the published [query library](pathname:///docs/query-library/), grouped by use case and filtered to the providers you have installed, opened in the editor as templates.
- **Activity**: every statement run from the editor and every tool call the assistant made, with the safety mode, the duration and the engine's decision.

![The StackQL Workbench explorer with the github provider expanded, a query in the editor and its results](/img/workbench/workbench-explorer.png)

Workbench uses the same provider folder as the `stackql` command, `.stackql` in your home folder, so a provider pulled in one is available in the other. Credentials are the environment variables the engine already reads, or a credentials file set in the app.

## Installing

Install StackQL with the Windows MSI or the macOS PKG from the [installation page](/installing-stackql). On Windows, Workbench uses the Microsoft Edge WebView2 runtime, which is part of Windows 11. On macOS it needs macOS 13 or later. The ZIP archives, Homebrew and the Linux packages install `stackql` only.

The documentation is at [StackQL Workbench](/workbench), and the source is at [stackql/stackql-workbench](https://github.com/stackql/stackql-workbench).
