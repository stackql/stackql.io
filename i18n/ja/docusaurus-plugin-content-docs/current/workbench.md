---
title: StackQL Workbench
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - stackql workbench
  - デスクトップアプリ
  - クエリエディター
  - sql ide
  - チャット
  - AI エージェント
  - mcp
  - github copilot
description: StackQL Workbench は、チャットインターフェイス、プロバイダーエクスプローラー、クエリエディター、Query Library、アクティビティログを備えた Windows と macOS 向けのデスクトップアプリです。
image: "/img/workbench/workbench-chat-chart.png"
slug: /workbench
---

StackQL Workbench は、同じマシンにインストールされた `stackql` エンジンで動作する、Windows と macOS 向けのデスクトップアプリです。プロバイダーを扱う方法は 2 つあります。1 つはチャットインターフェイスで、モデルがエンジンの安全制御の下で StackQL 文を作成して実行します。もう 1 つはプロバイダーエクスプローラーを備えたクエリエディターで、自分で書いた文を実行します。どちらも、すべての文を SQL として表示し、アクティビティログに記録します。

Workbench は、StackQL の Windows MSI インストーラーと macOS PKG インストーラーによって、`stackql` バイナリと同じ場所にインストールされます。ソースは GitHub の [stackql/stackql-workbench](https://github.com/stackql/stackql-workbench) にあります（MIT ライセンス）。

## インストール {#installing}

Workbench には専用のインストーラーはありません。[インストールページ](/installing-stackql)の MSI または PKG で StackQL をインストールすると、Workbench も一緒にインストールされます。

| プラットフォーム | インストーラー | Workbench に必要なもの |
|---|---|---|
| Windows x64 および arm64 | `stackql_windows_amd64.msi` または `stackql_windows_arm64.msi` は、`stackql-workbench.exe` を `stackql.exe` と同じ場所にインストールし、スタートメニューとデスクトップに **StackQL Workbench** のショートカットを作成します。Chocolatey パッケージも同じ MSI をインストールします。 | Microsoft Edge WebView2 ランタイム。Windows 11 に含まれており、ほとんどの Windows 10 マシンにもあります。ない場合は、Workbench の起動時にその旨が表示され、Microsoft のインストール手順へのリンクが示されます。 |
| macOS、Apple Silicon および Intel | `StackQL Workbench.app` を `/Applications` に、`stackql` を `/usr/local/bin` にインストールする `stackql_darwin_multiarch.pkg` | macOS 13 以降。それより古い macOS では、PKG は `stackql` だけをインストールします。 |

ZIP アーカイブ、Homebrew、PowerShell インストールスクリプト、Linux パッケージは `stackql` だけをインストールします。インストーラーには、StackQL [v1.1.959](https://github.com/stackql/stackql/releases/tag/v1.1.959) 以降で Workbench が含まれています。[v1.2.1028](https://github.com/stackql/stackql/releases/tag/v1.2.1028) には Workbench 0.2.0 が同梱されています。

Workbench は、一緒にインストールされたエンジンを使用します。Windows では同じフォルダーにある `stackql.exe`、macOS では `/usr/local/bin/stackql` です。**Settings** でパスを設定すると、そちらが使用されます。インストールされたアプリは `STACKQL_BIN` 環境変数を使用せず、この変数が設定されている場合はステータスバーにその旨が表示されます。

## ウィンドウ {#the-window}

Workbench は起動するとチャットを表示します。サイドメニューで **Chat**、**Explorer**、**Library**、**Activity** を切り替え、**Settings** を開きます。メニューバー（**File**、**Edit**、**View**、**Query**、**Providers**、**Help**）にも同じ操作があり、**View** ではテーマとしてライト、ダーク、システム設定のいずれかを選択します。

ステータスバーには、エンジンの状態、バージョン、`127.0.0.1` 上の Postgres ワイヤプロトコルのリスナーのアドレスが表示されます。アドレスをクリックすると、接続文字列 `postgres://stackql@127.0.0.1:<port>/stackql?sslmode=disable` がコピーされます。Workbench の実行中は、同じマシン上のどの Postgres クライアントでもこの接続文字列を使用できます。状態をクリックすると、エンジンのバイナリ、そのデータフォルダー、**Restart** ボタンが表示されます。

Workbench は、2 つの独立したチャネルでエンジンにアクセスします。エクスプローラーとクエリエディターは、`127.0.0.1` 上の Postgres ワイヤプロトコルで [`stackql srv`](/command-line-usage/srv) に文を送信します。チャットは、エンジンの [MCP サーバー](/command-line-usage/mcp)である `stackql mcp` を stdio 経由で使用します。Workbench は両方のプロセスを自ら起動して停止し、どちらのプロセスもアプリの終了後には残りません。

## チャット {#chat}

プロバイダーについて自然な言葉で質問します。アシスタントは、プロバイダーが公開しているものを検出し、StackQL 文を作成してエンジンの [MCP ツール](/mcp)で実行してから回答します。

![StackQL Workbench で棒グラフを使って回答されたチャットのターン](/img/workbench/workbench-chat-chart.png)

ターンには、回答とともに次の内容が表示されることがあります。

- **ステップ**：アシスタントが回答までに行ったこと。各ツール呼び出しを、その SQL または引数、行数、所要時間とともに示します。この一覧はターンの実行中は開いており、ターンが終わると折りたたまれます。一覧の先頭行には、モデルプロバイダーが報告したターンのトークン使用量が表示されます。入力トークン数、そのうちプロンプトキャッシュから読み取られた数、出力トークン数です。
- **結果セット**：回答の根拠となる行を表として示します。列をクリックすると、その列で並べ替えられます。カード上のコントロールで、文の表示、行の CSV でのダウンロード、エクスプローラーの結果グリッドでの表示ができます。
- **グラフ**：グラフ、プロット、傾向を求めると、アシスタントが結果からグラフを描画します。棒グラフ、折れ線グラフ、面グラフ、円グラフ、散布図のいずれかです。**Chart** と **Table** で、同じ行の 2 つの表示を切り替えます。

![チャットのターンのステップを開き、アシスタントが実行した SQL と結果の表を表示したところ](/img/workbench/workbench-chat-steps.png)

ターンの上のチップには、使用したバックエンドとモデル、安全モード、委任されたエージェントの場合はそのエージェントに与えられたツールが表示されます。回答に至る途中で失敗した文は、会話には表示されません。アシスタントがその文を修正して処理を続け、失敗はアプリのログ（**Help -> Show Log File**）に書き込まれます。[アクティビティ](#activity)ビューには、失敗したかどうかにかかわらず、アシスタントが実行したすべての文が一覧表示されます。会話が空の場合、Workbench は、インストール済みのプロバイダーに関する[Query Library](#query-library) のエントリから質問を提案します。

### モデルバックエンド {#model-backends}

チャットにはモデルバックエンドが必要です。エクスプローラー、クエリエディター、ライブラリ、アクティビティログはバックエンドなしで動作します。バックエンドを設定せずに初めてメッセージを送信すると、モデルバックエンドの設定（**File -> Model Backend...**）が開きます。

| バックエンド | サインイン | 備考 |
|---|---|---|
| GitHub Copilot | このマシンで GitHub Copilot CLI がすでに使用しているサインイン。CLI をインストールし、`copilot login` を 1 回実行します。Workbench がサインインの情報を参照することはありません。 | リクエストは Copilot プランの使用量としてカウントされます。**List models** には、各モデルと 1 回のリクエストのコストが表示されます。CLI に与えられるのはエンジンのツールだけで、シェルやファイルへのアクセスはありません。 |
| Gemini | API キー | **List models** は、そのキーで使用できるモデルを読み込みます。 |
| Anthropic | API キー | 同上。 |
| OpenAI-compatible | API キー（ローカルサーバーの場合は不要） | OpenAI と、Chat Completions API を実装したローカル推論サーバーが対象です。サーバーのベース URL を設定します。 |

API キーは、バックエンドごとに 1 つずつオペレーティングシステムのキーチェーン（Windows の資格情報マネージャー、macOS のキーチェーン）に保存され、設定ファイルに書き込まれることも、アプリに表示されることもありません。API キーを使用するバックエンドでは、モデルが 1 つのステップで要求した互いに独立したクエリが同時に実行されます。

GitHub Copilot バックエンドには、デフォルトでは無効の実験的な設定があります。この設定を有効にすると、エージェントは、複数のプロバイダー、サービス、リソースにまたがるリクエストの各部分をサブエージェントに渡せます。サブエージェントに与えられるのは、同じエンジンのツールと安全モードだけです。

![StackQL Workbench の設定のモデルバックエンドセクション](/img/workbench/workbench-settings-model-backend.png)

### 安全モードと承認 {#safety-modes-and-approvals}

安全モードはメッセージボックスの横で選択し、エンジンの MCP サーバーに[サーバーモード](/command-line-usage/mcp#server-modes)として渡されます。エンジンが各文を分類してモードを適用します。Workbench が独自の分類器を実行することはありません。

| モード | `SELECT` とメタデータ | `INSERT`、`UPDATE`、`REPLACE` | `DELETE` | `EXEC` |
|---|---|---|---|---|
| Read only | 実行 | 拒否 | 拒否 | 拒否 |
| Safe（デフォルト） | 実行 | 承認が必要 | 承認が必要 | 承認が必要 |
| Delete safe | 実行 | 実行 | 承認が必要 | 承認が必要 |
| Full access | 実行 | 実行 | 実行 | 実行 |

API キーを使用するバックエンドでは、承認が必要な文は、それを提案したステップ上に正確な SQL を含む承認カードとして表示され、承認した場合にだけ実行されます。GitHub Copilot CLI はエンジンの承認リクエストを中継しないため、このバックエンドでは、承認が必要な文は確認を求められることなくエンジンによって拒否されます。承認が不要な文は引き続き実行されます。

## エクスプローラーとクエリエディター {#explorer-and-query-editor}

**Explorer** ビューには、プロバイダーツリー、クエリエディター、結果グリッドがあります。

![github プロバイダーを展開し、エディターにクエリとその結果を表示した StackQL Workbench のエクスプローラー](/img/workbench/workbench-explorer.png)

ツリーには、インストール済みのプロバイダーと、その下にそれぞれのサービス、リソース、フィールド、メソッドが一覧表示されます。メソッドには、SQL 動詞（`SELECT`、`INSERT`、`UPDATE`、`DELETE`、`EXEC`）、**Inputs**（必須のものには印が付きます）、**Outputs** が表示されます。ツリーは、開いたときに `SHOW` 文と `DESCRIBE` 文でエンジンから読み込まれます。レジストリに新しいバージョンがあるプロバイダーには **UPDATE** マーカーが付きます。エクスプローラーでは、次の操作も行えます。

- レジストリからプロバイダーを追加する（**Providers -> Add from Registry...**）、またはコンテキストメニューからプロバイダーを更新する
- **Go to Resource**（Ctrl+P）で名前を指定してリソースに移動する、またはツリーをフィルタリングする
- リソース（**Generate SELECT**）またはメソッド（**Generate SELECT statement**、**Generate INSERT statement** など）のコンテキストメニューから文を生成する。文はテンプレートとして新しいエディタータブで開き、値が必要な箇所には `<name>` が入ります。文は実行されません
- リソースに対して `DESCRIBE EXTENDED` を実行する、フィールド名をエディターに挿入する、または修飾名をコピーする

エディターには、タブ、SQL の構文ハイライト、エクスプローラーが読み込んだ情報に基づくプロバイダー名、サービス名、リソース名、フィールド名の補完があります。**Run**（Ctrl+Enter）は、エディター内の文を 1 つずつ実行します。Ctrl+Shift+Enter は、選択範囲またはカーソル位置の文を実行します。文の履歴には、実行した文が新しい順に一覧表示され、そこから文を新しいタブで開けます。**Copy as CLI** は、その文を実行する `stackql exec` コマンドを、Windows では PowerShell 用、macOS では POSIX シェル用にコピーします。

結果グリッドでは、列をクリックするとその列で並べ替えられます。ネストされた JSON 値はセルビューアーで開き、整形表示とコピーができます。結果は CSV または JSON としてエクスポートすることも、Markdown の表としてコピーすることもできます。**Messages** には、その文に対するエンジンの通知が表示されます。結果が空になったプロバイダー側の理由は、ここに表示されます。エンジンは実行中の文をキャンセルできないため、時間のかかるクエリでは **Stop waiting** が表示されます。この場合も、文はエンジン内で完了することがあります。

## Query Library {#query-library}

**Library** ビューには、[StackQL Query Library](pathname:///docs/query-library/) のエントリがユースケースごとにグループ化されて一覧表示され、検索と、プロバイダーがインストール済みのエントリだけを表示するオプションがあります。エントリには、説明、プロバイダー、入力する値、クエリとそのバリエーションが表示されます。**Open in editor** は、値を入れる箇所に `{{name}}` を含む文を新しいエディタータブで開きます。値の入力や実行は行われません。

![エントリを開いた StackQL Workbench の Query Library](/img/workbench/workbench-library.png)

ライブラリは Query Library のリポジトリから取得されてキャッシュされます。リポジトリにアクセスできない場合は、キャッシュされたコピーがその旨を示して表示されます。

## アクティビティ {#activity}

**Activity** ビューには、エディターから実行されたすべての文と、アシスタントが行ったすべてのツール呼び出しが、新しい順に一覧表示されます。各行には、時刻、実行者（**You** または **Agent**）、安全モード、文、所要時間、行数、結果（実行、失敗、拒否、承認、却下、待機の停止）が表示されます。実行者と結果でフィルタリングでき、表示中の一覧は JSONL として保存できます。

![StackQL Workbench のアクティビティログ](/img/workbench/workbench-activity.png)

アシスタントのエントリはエンジンの MCP [監査ログ](/command-line-usage/mcp#audit-log)から取得されるため、結果はエンジン自身の判断です。監査ログには行数がないため、エージェントの行には行数が表示されません。

## 認証情報 {#credentials}

プロバイダーの認証情報は、`stackql` コマンドの場合と同じく、エンジンが読み取る環境変数です。必要な変数については、各プロバイダーのドキュメントを参照してください。Workbench は、どの変数が設定されているかを表示しますが、その値は表示しません。

- **Windows**：エンジンは、ユーザーアカウントの変数とマシンの変数を取得します。Workbench を開いている間に `setx` またはシステム設定で設定した変数は、**Providers -> Reload Credentials** の後に使用されます。この操作でエンジンが再起動します。Workbench を閉じる必要はありません。
- **macOS**：Finder または Dock から起動したアプリには、シェルプロファイルでエクスポートした変数が見えません。そのため、認証情報ファイルを使用してください。

認証情報ファイルは **Settings -> Credentials file** で設定し、[`--env.file`](/command-line-usage/global-flags) でエンジンに渡されます。dotenv ファイルは 1 行に 1 つの `KEY=VALUE` を受け付けるため、Google のサービスアカウントキーのように複数行にわたる値があると、エンジンは起動時に `expected KEY=VALUE on line N` で停止します。そのような値は 1 行にまとめるか、名前と値のフラットなマッピングを持つ `.json`、`.yaml`、`.toml` ファイルを使用してください。設定を保存すると、エンジンが再起動します。

## 設定 {#settings}

**Settings**（Ctrl+,）には 2 つのセクションがあります。すべてのパスは、入力するか **Browse** で選択できます。

- **Engine**：`stackql` の場所、エンジンのデータフォルダー、認証情報ファイル。データフォルダーは、エンジンがプルしたプロバイダーを保持する場所です。デフォルトはホームフォルダーの `.stackql` で、`stackql` コマンドも同じフォルダーを使用するため、一方でプルしたプロバイダーはもう一方でも使用できます。エンジンの設定を保存すると、エンジンが再起動します。
- **Model backend**：[モデルバックエンド](#model-backends)を参照してください。

Workbench は、インストール先のフォルダーには何も書き込みません。状態はユーザーごとに保持されます。

| 内容 | Windows | macOS |
|---|---|---|
| 設定、文の履歴、エージェントの監査ログ、アプリのログ | `%APPDATA%\io.stackql.workbench` | `~/Library/Application Support/io.stackql.workbench` |
| キャッシュされたプロバイダーアイコンと Query Library | `%LOCALAPPDATA%\io.stackql.workbench` | `~/Library/Caches/io.stackql.workbench` |
| エンジンがプルしたプロバイダー | `%USERPROFILE%\.stackql` | `~/.stackql` |

## キーボードショートカット {#keyboard-shortcuts}

macOS では Ctrl の代わりに Cmd を使用します。

| ショートカット | 操作 |
|---|---|
| Ctrl+N | 新しいチャット |
| Ctrl+1, Ctrl+2, Ctrl+3, Ctrl+4 | チャット、エクスプローラー、アクティビティ、ライブラリ |
| Ctrl+P | リソースに移動 |
| Ctrl+B | サイドメニューの表示または非表示 |
| Ctrl+T | 新しいエディタータブ |
| Ctrl+Enter | 実行 |
| Ctrl+Shift+Enter | 選択範囲または現在の文を実行 |
| Ctrl+, | 設定 |

Issue や機能リクエストは [stackql/stackql-workbench](https://github.com/stackql/stackql-workbench/issues) に送ってください。**Help -> Report an Issue** からもアクセスできます。
