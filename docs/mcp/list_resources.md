---
title: list_resources
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - mcp
  - list_resources
  - model context protocol
description: MCP tool listing resources under a StackQL provider.service
image: "/img/stackql-featured-image.png"
---

Returns the resources under a `provider.service` - the third level of the StackQL [resource hierarchy](/getting-started/resource-hierarchy).  Resources are the targets that appear in the `FROM` clause of a StackQL query.

See also:
[[ MCP overview ]](/command-line-usage/mcp) [[ `list_services` ]](/mcp/list_services) [[ `list_methods` ]](/mcp/list_methods) [[ `describe_method` ]](/mcp/describe_method)

* * *

## Inputs {#inputs}

| Argument | Required | Description |
|--|--|--|
|`provider`|Yes|Provider name.|
|`service`|Yes|Service under that provider.|

<br/>

:::info

Identifiers may not contain whitespace, semicolons or backslashes; such input is refused before any statement is built.  From `v1.2.1025` the provider name may also not contain quotes, backticks, slashes or `..`, and is refused with `forbidden characters in provider`.

:::

* * *

## Output {#output}

| Renderer | Shape |
|--|--|
| Table | One row per resource under `provider.service` |

* * *

## Gating {#gating}

Allowed in every server mode.  Read only.

* * *

## Example {#example}

Try this prompt with any MCP client with the StackQL MCP server registered:

```
List the resources in the google.storage service
```

Here's an example in Claude Desktop:

<video autoPlay loop muted playsInline style={{maxWidth: '600px', width: '100%', display: 'block', margin: '0 auto', border: 'none', outline: 'none'}}>
  <source src="/img/videos/claude_desktop_mcp_list_resources_web.webm" type="video/webm" />
  <source src="/img/videos/claude_desktop_mcp_list_resources_web.mp4" type="video/mp4" />
</video>
