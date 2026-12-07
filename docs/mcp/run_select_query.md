---
title: run_select_query
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - mcp
  - run_select_query
  - model context protocol
description: MCP tool executing a StackQL SELECT against a provider
image: "/img/stackql-featured-image.png"
---

Executes a `SELECT` statement against the configured providers and returns the result rows.  Read only - mutations and lifecycle operations are not accepted; use [`run_mutation_query`](/mcp/run_mutation_query) or [`run_lifecycle_operation`](/mcp/run_lifecycle_operation) for those.

Result rows are returned to the client but are deliberately excluded from the audit log.

See also:
[[ MCP overview ]](/command-line-usage/mcp) [[ `validate_select_query` ]](/mcp/validate_select_query) [[ `list_methods` ]](/mcp/list_methods) [[ SELECT language spec ]](/language-spec/select)

* * *

## Inputs {#inputs}

| Argument | Required | Description |
|--|--|--|
|`sql`|Yes|A `SELECT` statement.  Metadata statements (`SHOW`, `DESCRIBE`, `DESC`, `EXPLAIN`) are classed as read-only by the policy gate and accepted too; `DESC` is recognised in StackQL releases from `v0.12.732`.|
|`row_limit`|No|Cap on the number of rows returned to the client.  `0` (default) means no client-side cap.  Enforced by every server type from `v1.2.1028`; earlier releases of the `http` and `stdio` server types returned every row whatever the limit.|
|`source`|No|Query library entry ID when the SQL came from [`query_library_get`](/mcp/query_library_get). Attribution only; does not change execution or approvals.|
|`format`|No|Text rendering: `markdown` or `json`. When omitted, uses the server's render setting.|

* * *

## Output {#output}

| Renderer | Shape |
|--|--|
| Table | `{rows: [...]}` - one object per row, keyed by column name; plus `{messages: [...]}` when the engine reported messages for the statement |

<br/>

From `v1.1.959`, per-statement engine messages, such as a provider HTTP error, are returned in the tool result: a `messages` array beside `rows` in the structured payload and a labelled `messages` block after the rendered rows.  Long messages are truncated and the list is capped, with a marker reporting anything cut; a statement with no messages has no `messages` field.  An empty result with a 404 message is the normal answer for an object that does not exist.  Over the `reverse_proxy` backend, engine messages are not available to the client.

A SQL `NULL` is returned as JSON `null` in `rows` and as an empty cell in the markdown rendering.  Before `v1.2.1028` the `reverse_proxy` server type returned `""`, `false` or `0` for a `NULL` value, depending on the column type, and rendered it as `<nil>`.

* * *

## Gating {#gating}

Allowed in every server mode (`read_only`, `safe`, `delete_safe`, `full_access`) when every statement in the payload is read-only.  From `v1.0`, `INSERT`, `UPDATE`, `REPLACE`, `DELETE` and `EXEC` are refused by this tool in every mode, including `full_access`, with an error naming [`run_mutation_query`](/mcp/run_mutation_query) or [`run_lifecycle_operation`](/mcp/run_lifecycle_operation).  A payload holding several statements is classed by its most privileged statement, so a mutation behind a leading `SELECT` is refused in the same way.  The tool declares `destructiveHint: false` and `openWorldHint: true`.

* * *

## Example {#example}

Try this prompt with any MCP client with the StackQL MCP server registered:

```
List the VPC networks in my Google Cloud project my-project  
and tell me which ones use auto subnet creation.
```

Here's an example in Claude Desktop:

<video autoPlay loop muted playsInline style={{maxWidth: '600px', width: '100%', display: 'block', margin: '0 auto', border: 'none', outline: 'none'}}>
  <source src="/img/videos/claude_desktop_mcp_run_select_query_web.webm" type="video/webm" />
  <source src="/img/videos/claude_desktop_mcp_run_select_query_web.mp4" type="video/mp4" />
</video>
