---
title: attach_policy_document
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - mcp
  - attach_policy_document
  - ファイルのアップロード
  - model context protocol
description: ポリシーやコンプライアンスのドキュメントを 1 つインラインで受け取り、読み取り専用の MCP リソースとして提供する MCP ツール（ファイル拡張機能が有効な場合に公開）
image: "/img/stackql-featured-image.png"
---

OPA/Rego ポリシー、コンプライアンスのコントロールセット、その他の GRC ドキュメントなど、ポリシーまたはコンプライアンスのドキュメントを 1 つテキストとして受け取り、MCP リソース `stackql://policies/<id>` として読み取り専用で提供します。これにより、エージェントは稼働中のインフラストラクチャをドキュメントに照らしてチェックする間、そのドキュメントを読み返すことができます。ドキュメントはサーバーのメモリ内にのみ保持されます。StackQL `v1.1.975` 以降で利用できます。

このツールは、サーバーが[ファイル拡張機能](/command-line-usage/mcp#file-uploads)を有効にして実行されている場合（`server.extensions.files.enabled: true`）にのみ公開されます。

関連項目：
[[ MCP の概要 ]](/command-line-usage/mcp) [[ MCP 拡張機能 ]](/command-line-usage/mcp#mcp-extensions) [[ `run_select_query` ]](/mcp/run_select_query)

* * *

## 入力 {#inputs}

| 引数 | 必須 | 説明 |
|--|--|--|
|`document`|はい|バイト列をインラインで含む MCP `FileInput` 形式のファイル。`id`、`mimeType`、`size` は必須で、`data` には base64 でエンコードされた内容（RFC 4648、標準アルファベット、パディングあり）を格納します。`name` と `digest`（`{"algorithm": "sha-256", "value": "<base64url, unpadded>"}`）は省略可能です。|
|`label`|いいえ|ドキュメントの名前。|

<br/>

受け付けるファイルは `.rego`、`.yaml`、`.yml`、`.json`、`.md`、`.txt`、`.csv` で、テキストのメディアタイプ（`text/*`、`application/json`、`application/yaml`、または内容で判定される `application/octet-stream`）である必要があります。ドキュメントは、`server.extensions.files.max_inline_bytes`（デフォルトは 1 MiB、最大 2 MiB）以下の、空でない UTF-8 テキストである必要があります。`data` がない、base64 が無効、`size` がデコード後のバイト数と一致しない、ファイルが上限を超えている、ダイジェストが正しくない、内容がバイナリである、またはファイルが空である場合は、ツールエラーが返され、何も保存されません。

* * *

## 出力 {#output}

| レンダラー | 形状 |
|--|--|
| テキスト + リソースリンク | 1 行の要約と、`stackql://policies/<id>` への `resource_link`（`<id>` はサーバーが生成します） |

<br/>

返された URI に対して `resources/read` を使用すると、ドキュメントを読み返せます。保存されたドキュメントは再起動後には残りません。また、ドキュメントが 100 件を超えると、最も古いものが削除されます。

* * *

## ゲート制御 {#gating}

すべてのサーバーモードで許可されます。このツールはクラウドリソースに一切触れず、サーバーのメモリにのみ書き込むため、読み取りと同様に分類されます。監査レコードには、ドキュメントの名前、メディアタイプ、サイズ、ダイジェストが保持され、内容は保持されません。
