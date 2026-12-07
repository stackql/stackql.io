---
title: list_methods
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - mcp
  - list_methods
  - model context protocol
description: MCP tool listing access methods for a StackQL resource
image: "/img/stackql-featured-image.png"
---

Returns the access methods (HTTP operations) bound to a resource - the read methods, mutations, and lifecycle operations available.  This is the tool an agent should call **before writing any query**, because the required `WHERE` parameters are inferred from the chosen read method.  Pick the method whose SQL verb matches the intent and whose required parameters can be supplied, then call [`describe_method`](/mcp/describe_method) on it for the full contract, including the output fields.

See also:
[[ MCP overview ]](/command-line-usage/mcp) [[ `list_resources` ]](/mcp/list_resources) [[ `describe_method` ]](/mcp/describe_method) [[ `validate_select_query` ]](/mcp/validate_select_query)

* * *

## Inputs {#inputs}

| Argument | Required | Description |
|--|--|--|
|`provider`|Yes|Provider name.|
|`service`|Yes|Service under that provider.|
|`resource`|Yes|Resource under `provider.service`.|

<br/>

:::info

Identifiers may not contain whitespace, semicolons or backslashes; such input is refused before any statement is built.  From `v1.2.1028` the provider name may also not contain quotes, backticks, slashes or `..`, and is refused with `forbidden characters in provider`.

:::

* * *

## Output {#output}

| Renderer | Shape |
|--|--|
| Table | One row per access method, including the SQL verb it maps to and the required parameters |

* * *

## Gating {#gating}

Allowed in every server mode.  Read only.

* * *

## Example {#example}

Try this prompt with any MCP client with the StackQL MCP server registered:

```
For Google Compute instances, what methods are available  
and what parameters are required?
```

Here's an example in Claude Desktop:

<video autoPlay loop muted playsInline style={{maxWidth: '600px', width: '100%', display: 'block', margin: '0 auto', border: 'none', outline: 'none'}}>
  <source src="/img/videos/claude_desktop_mcp_list_methods_web.webm" type="video/webm" />
  <source src="/img/videos/claude_desktop_mcp_list_methods_web.mp4" type="video/mp4" />
</video>
