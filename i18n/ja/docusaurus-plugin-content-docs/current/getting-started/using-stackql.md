---
title: StackQL の使用
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - クラウドインベントリ
description: "StackQL の使用：対話型シェルでのクエリの実行、.stackqlrc ファイルによるシェルの設定、exec によるインラインまたは IQL 入力ファイルからの非対話的な実行。"
image: "/img/stackql-featured-image.png"
---
関連項目：  
[[` exec `]](/command-line-usage/exec) [[` shell `]](/command-line-usage/shell)

StackQL には、StackQL 対話型シェル、StackQL 文を使用する StackQL コマンドライン、入力ファイル（IQL ファイル）での 1 つ以上の StackQL 文の実行という、いくつかの使用モードがあります。各モードについては、以下で詳しく説明します。

- StackQL 対話型シェルの使用（[`stackql shell`](/command-line-usage/shell)）
- StackQL コマンドラインユーティリティの使用（[`stackql exec`](/command-line-usage/exec)）
- 入力ファイル（IQL ファイル）の使用（[`stackql exec -i`](/command-line-usage/exec)）

### StackQL 対話型シェルの使用 {#using-the-stackql-interactive-shell}
StackQL シェルは、エンジニアがクラウドリソースをデプロイして操作するための対話型プログラミング環境を提供します。また、（[`SELECT`](/language-spec/select) 文を使用した）クラウド環境の対話的な分析も可能にします。シェルは、機能的には MySQL シェルやその他の REPL（Read Evaluate Print Loop）シェルに似ています。シェルは有効な StackQL 文を受け付け、結果をユーザーに返します。文は複数行にわたって記述でき、終端のセミコロンが入力されると実行されます。

StackQL シェルは、次のように `shell` コマンドで起動できます（プロバイダーの認証については、[StackQL Provider Registry](/providers) を参照してください）。

```shell
# Launching the StackQL Interactive Shell
stackql shell --auth="${AUTH}"
```
クラウドベンダーに認証済みのシェルに入ると、StackQL クエリ（`SELECT` クエリ、または Infrastructure as Code の DDL 操作）の実行を開始できます。

StackQL シェルはデフォルトで表形式の結果を返しますが、`--output` フラグを使用すると `json`、`jsonl`、`csv`、`text`、`otel` の出力形式も利用できます。[出力モード](/getting-started/output-modes)を参照してください。

### `.stackqlrc` 初期化ファイル {#the-stackqlrc-initialization-file}

出力形式など、StackQL のコマンドオプションのデフォルトは、`.stackqlrc` 初期化ファイルで設定できます。このファイルが StackQL 実行ファイルの使用するカレントディレクトリに存在する場合は、自動的に読み込まれます。または、次のように `--configfile` フラグを使用して参照することもできます。

```shell
# Specifying an Initialization (.stackqlrc) File
./stackql shell --configfile /tmp/.stackqlrc
```

このファイルには、フラグ名と値を記述します。名前が `.toml`、`.yaml`、`.yml`、`.json` で終わるファイルは、フラグ名とスカラー値の 1 つのフラットなマッピングとして読み込まれます（`v1.1.959` 以降）。デフォルトの `.stackqlrc` を含むそれ以外の名前のファイルは、1 行に 1 つの `name=value` を記述した Java のプロパティファイルとして読み込まれます。コマンドラインで指定したフラグはファイルの値より優先され、ファイル内の `configfile` エントリは無視されます。また、解析できないファイルがあると、StackQL は起動時に停止します。たとえば、次の `stackql.yaml` を：

```yaml
output: json
http.response.pageLimit: 50
```

次のように使用します：

```shell
./stackql exec --configfile stackql.yaml "SELECT 1 AS x"
```

コマンドオプションの詳細については、[グローバルフラグ](/command-line-usage/global-flags)を参照してください。

### StackQL コマンドラインユーティリティの使用 {#using-the-stackql-command-line-utility}
StackQL のコマンドは、StackQL 実行ファイルの exec コマンドを使用して非対話的に実行できます。個々のコマンドをセミコロン（`;`）で終端すれば、複数のコマンドをバッチで実行できます。`--output` フラグなどのコマンドフラグは、コマンドラインで指定することも、前述の `.stackqlrc` 初期化ファイルで指定することもできます。

StackQL 実行ファイルの出力は、使用しているシステムの stdout に送られます。この出力は、BASH または PowerShell スクリプト内で解析できます。

StackQL コマンドを含む Windows PowerShell スクリプトの例を次に示します。

```shell
$gcp_project = "stackql-demo"
$gcp_zone = "australia-southeast1-a"
$env:GOOGLE_CREDENTIALS = Get-Content -Raw "C:\tmp\stackql-demo.json"

Write-Output "Selecting instances in ${gcp_zone}..."

$query = "`"select id, name, machineType `
			from google.compute.instances `
			where project = '${gcp_project}' `
			and zone = '${gcp_zone}';`""
$flags = "--output json"
$cmd = "stackql.exe exec"

$select = $cmd, $query, $flags -join " "

(iex $select | ConvertFrom-Json) | Out-GridView -Title 'StackQL Query Results'
```
上記の PowerShell コマンドは、Compute Engine インスタンスを選択し、その出力を `Out-GridView` で表示する例です。

### 入力ファイル（IQL ファイル）の使用 {#using-an-input-file-iql-file}
StackQL の入力ファイルを使用すると、セミコロンで終端された複数のコマンドを実行できます。これは、非対話型またはバッチ型のインフラストラクチャプログラミングのもう 1 つの選択肢です。入力ファイルは、次のように `-i` または `--infile` オプションで指定します。

```shell
# create an iql file
echo "select id, name from google.compute.instances \
where project = 'stackql-demo' \
and zone = 'australia-southeast1-a'" > listinstances.iql
# execute an iql file
./stackql exec -i listinstances.iql \
--auth '{ "google": { "type": "service_account", "credentialsfilepath": "/mnt/c/tmp/stackql-demo.json" } }' \
--output json | jq '.[] | .name'
```
