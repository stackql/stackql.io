---
title: run_mutation_query
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - mcp
  - run_mutation_query
  - model context protocol
description: MCP tool executing INSERT, UPDATE, REPLACE, or DELETE against a provider via StackQL
image: "/img/stackql-featured-image.png"
---

Executes `INSERT`, `UPDATE`, `REPLACE`, or `DELETE` against the provider.  **Real side effects** - a successful call changes cloud state.

Gated by the server [mode](/command-line-usage/mcp#server-modes):

| Mode | `INSERT` / `UPDATE` / `REPLACE` | `DELETE` |
|--|--|--|
|`read_only`|refused|refused|
|`safe` (default)|needs approval (elicitation)|needs approval|
|`delete_safe`|allowed|needs approval|
|`full_access`|allowed|allowed|

<br/>

:::info

A payload holding several statements is gated by its most privileged statement

:::

When a mutation needs approval and the client did not advertise the MCP elicitation capability, the call is refused.

See also:
[[ MCP overview ]](/command-line-usage/mcp) [[ `run_lifecycle_operation` ]](/mcp/run_lifecycle_operation) [[ `describe_method` ]](/mcp/describe_method) [[ INSERT language spec ]](/language-spec/insert) [[ DELETE language spec ]](/language-spec/delete)

* * *

## Inputs {#inputs}

| Argument | Required | Description |
|--|--|--|
|`sql`|Yes|An `INSERT`, `UPDATE`, `REPLACE`, or `DELETE` statement.|
|`source`|No|Query library entry ID when the SQL came from [`query_library_get`](/mcp/query_library_get). Attribution only; does not change execution or approvals.|
|`format`|No|Text rendering: `markdown` or `json`. When omitted, uses the server's render setting.|

* * *

## Output {#output}

| Renderer | Shape |
|--|--|
| KV | `{messages: [...], timestamp}` - dispatch confirmation, not the API response body; plus `rows` when the statement returns results |

<br/>

From `v1.1.975`, a statement that returns rows, such as an `INSERT ... RETURNING` or a [native IaC](/getting-started/native-iac) statement with `RETURNING *`, includes them as `rows`.

* * *

## Native IaC statements {#native-iac-statements}

With the server started with `--preview '{"unstable":true}'`, this tool runs the native IaC statements: `INSERT INTO` and `DELETE FROM stackql_preview.iac.run`, `INSERT INTO stackql_preview.iac.plan` and `UPDATE stackql_preview.iac.recover`.  They are gated by their SQL verb like any other mutation.  When the server has the [tasks extension](/command-line-usage/mcp#tasks) enabled and the client declares it, a single `INSERT` or `DELETE` on `stackql_preview.iac.run` or `INSERT` on `stackql_preview.iac.plan` runs as a task that the client polls, after any approval; other calls are synchronous and subject to `server.request_timeout`.  Each tool call is a fresh session, so a `SET "$.document_merge" = ...;` that a deployment needs must be in the same `sql` batch.

* * *

## Example {#example}

Try this prompt with any elicitation-capable MCP client with the StackQL MCP server registered:

```
The firewall rule allow-test-old in project my-project  
is no longer needed.  Please remove it.
```

The MCP client will surface an approval prompt before the delete is dispatched, unless the server is running in `full_access` mode.

The following clip shows the elicitation flow when the StackQL MCP server is running in the default `safe` mode - the client is prompted to approve the `DELETE` before any cloud-side change is dispatched.  You can reproduce this against your own StackQL MCP server with the official [MCP Inspector](https://github.com/modelcontextprotocol/inspector), started with `npx @modelcontextprotocol/inspector`:


<video autoPlay loop muted playsInline style={{width: 'calc(100% - 4rem)', display: 'block', margin: '0 auto', border: 'none', outline: 'none'}}>
  <source src="/img/videos/mcp_inspector_run_mutation_query_web.webm" type="video/webm" />
  <source src="/img/videos/mcp_inspector_run_mutation_query_web.mp4" type="video/mp4" />
</video>
