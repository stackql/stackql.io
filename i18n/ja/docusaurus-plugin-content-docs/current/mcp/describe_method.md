---
title: describe_method
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - mcp
  - describe_method
  - model context protocol
description: StackQL のアクセスメソッド 1 つについて型付きの I/O コントラクトを返し、ネストされたスキーマを深さまたはパスで展開する MCP ツール
image: "/img/stackql-featured-image.png"
---

単一のアクセスメソッドの型付きの I/O コントラクトを返します。リクエストボディのフィールドを含む入力と、各行のレスポンスフィールドが含まれます。エージェントは列名をここから取得します。各行には `param_type` があり、その値は `input_required`（必須の完全一致 `WHERE` 述語）、`input_optional`、`output`（`SELECT` または `RETURNING` で参照できるフィールド）のいずれかです。各メソッドはそれぞれ独自の形状を返すため、リソースには単一のフィールドリストがありません。そのため、[`list_methods`](/mcp/list_methods) で選択したメソッドに対して最初のクエリを実行する前に、このツールを呼び出してください。

`v1.1.959` 以降、結果はデフォルトで浅くなります。ネストされたオブジェクトと配列は 1 レベルだけ展開され、スキーマが続く箇所には子の数と切り詰めマーカーが付き、説明は省かれます。ネストされたフィールドを掘り下げるには `depth` と `path` を使用し、フィールドの説明を含めるには `descriptions` を使用します。検出では検証済みのプロバイダードキュメントを読み取り、プロバイダー API の呼び出しは行いません。以前のリリースでは、このツールは常に完全な拡張コントラクトを返していました。

関連項目：
[[ MCP の概要 ]](/command-line-usage/mcp) [[ `list_methods` ]](/mcp/list_methods) [[ `run_select_query` ]](/mcp/run_select_query)

* * *

## 入力 {#inputs}

| 引数 | 必須 | 説明 |
|--|--|--|
|`provider`|はい|プロバイダー名。|
|`service`|はい|そのプロバイダー配下のサービス。|
|`resource`|はい|`provider.service` 配下のリソース。|
|`method`|はい|[`list_methods`](/mcp/list_methods) が返すメソッド名。|
|`depth`|いいえ|展開するネストされたスキーマのレベル数。デフォルトは `1`、最大は `32` です。|
|`path`|いいえ|コントラクト全体の代わりに展開する、ネストされたフィールドへのドット区切りのパス。たとえば `data__networkInterfaces.accessConfigs`。配列の項目は暗黙的にたどられます。|
|`descriptions`|いいえ|`true` の場合、フィールドの説明を含めます。デフォルトは `false` です。|
|`param_type`|いいえ|`input`、`output`、`input_required`、`input_optional` のいずれかのフィールドのみを返します。|
|`include_global`|いいえ|`true` の場合、プロバイダードキュメントがメソッドごとではなくグローバルに宣言している省略可能なクエリ制御を含めます。デフォルトは `false` です。|
|`format`|いいえ|テキストのレンダリング：`markdown` または `json`。省略した場合は、サーバーのレンダリング設定を使用します。|

<br/>

1 回の表示は 4096 個のスキーマノードまでに制限されます。それより大きい場合は、より狭い `path` または `depth` を求めるエラーで失敗します。同じ表示内容は、SQL では [`DESCRIBE METHOD`](/language-spec/describe) と `stackql_preview.metadata.method_fields` リレーションで利用できます。

<br/>

:::info

識別子には空白文字、セミコロン、バックスラッシュを含めることはできません。このような入力は、文が構築される前に拒否されます。`v1.2.1028` 以降では、プロバイダー名に引用符、バッククォート、スラッシュ、`..` も含めることはできず、含まれている場合は `forbidden characters in provider` で拒否されます。

:::

* * *

## 出力 {#output}

| レンダラー | 形状 |
|--|--|
| KV | 入力フィールドおよび出力フィールドごとに 1 行：名前、型、`param_type`（`input_required`、`input_optional` または `output`）、`shape`（プロパティまたは項目、列挙値、形式、ワイヤ名、子の数、切り詰めマーカーを含む JSON Schema のサブセット）、および `descriptions` を指定した場合は説明 |

* * *

## ゲート制御 {#gating}

すべてのサーバーモードで許可されます。読み取り専用です。

* * *

## 例 {#example}

StackQL MCP サーバーを登録した任意の MCP クライアントで、次のプロンプトを試してください：

```
Show me everything I need to know to call the insert method  
on Google Compute networks -- required parameters,  
optional parameters, and the request body shape.
```

Claude Desktop での例を次に示します：

<video autoPlay loop muted playsInline style={{maxWidth: '600px', width: '100%', display: 'block', margin: '0 auto', border: 'none', outline: 'none'}}>
  <source src="/img/videos/claude_desktop_mcp_describe_method_web.webm" type="video/webm" />
  <source src="/img/videos/claude_desktop_mcp_describe_method_web.mp4" type="video/mp4" />
</video>
