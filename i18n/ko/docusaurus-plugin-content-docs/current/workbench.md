---
title: StackQL Workbench
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - stackql workbench
  - 데스크톱 앱
  - 쿼리 편집기
  - SQL IDE
  - 채팅
  - AI 에이전트
  - mcp
  - github copilot
description: StackQL Workbench는 채팅 인터페이스, 프로바이더 탐색기, 쿼리 편집기, Query Library, 활동 로그를 갖춘 Windows 및 macOS용 데스크톱 앱입니다.
image: "/img/workbench/workbench-chat-chart.png"
slug: /workbench
---

StackQL Workbench는 같은 컴퓨터에 설치된 `stackql` 엔진에서 동작하는 Windows 및 macOS용 데스크톱 앱입니다. 프로바이더를 다루는 방법은 2가지입니다. 하나는 모델이 엔진의 안전 제어 아래에서 StackQL 문을 작성하고 실행하는 채팅 인터페이스이고, 다른 하나는 직접 작성하는 문을 위한 프로바이더 탐색기가 있는 쿼리 편집기입니다. 두 방법 모두 모든 문을 SQL로 표시하고 활동 로그에 기록합니다.

Workbench는 StackQL의 Windows MSI 및 macOS PKG 설치 관리자를 통해 `stackql` 바이너리와 함께 설치됩니다. 소스는 GitHub의 [stackql/stackql-workbench](https://github.com/stackql/stackql-workbench)에 있으며 MIT 라이선스로 제공됩니다.

## 설치 {#installing}

Workbench에는 자체 설치 관리자가 없습니다. [설치 페이지](/installing-stackql)에서 MSI 또는 PKG로 StackQL을 설치하면 Workbench도 함께 설치됩니다.

| 플랫폼 | 설치 관리자 | Workbench에 필요한 항목 |
|---|---|---|
| Windows x64 및 arm64 | `stackql.exe` 파일과 같은 위치에 `stackql-workbench.exe` 파일을 설치하고 시작 메뉴와 바탕 화면에 **StackQL Workbench** 바로 가기를 만드는 `stackql_windows_amd64.msi` 또는 `stackql_windows_arm64.msi`. Chocolatey 패키지는 같은 MSI를 설치합니다. | Windows 11에 포함되어 있고 대부분의 Windows 10 컴퓨터에 설치되어 있는 Microsoft Edge WebView2 런타임. 런타임이 없으면 Workbench가 시작할 때 이를 알리고 Microsoft의 설치 지침 링크를 표시합니다. |
| macOS, Apple Silicon 및 Intel | `StackQL Workbench.app` 앱을 `/Applications` 폴더에, `stackql` 바이너리를 `/usr/local/bin` 디렉터리에 설치하는 `stackql_darwin_multiarch.pkg` | macOS 13 이상. 이전 macOS에서는 PKG가 `stackql` 바이너리만 설치합니다. |

ZIP 아카이브, Homebrew, PowerShell 설치 스크립트, Linux 패키지는 `stackql` 바이너리만 설치합니다. 설치 관리자에는 StackQL [v1.1.959](https://github.com/stackql/stackql/releases/tag/v1.1.959)부터 Workbench가 포함됩니다. [v1.2.1028](https://github.com/stackql/stackql/releases/tag/v1.2.1028)에는 Workbench 0.2.0이 포함되어 있습니다.

Workbench는 함께 설치된 엔진을 사용합니다. Windows에서는 같은 폴더의 `stackql.exe` 파일이고, macOS에서는 `/usr/local/bin/stackql` 바이너리입니다. **Settings**에서 경로를 설정하면 이 엔진 대신 해당 경로가 사용됩니다. 설치된 앱은 `STACKQL_BIN` 환경 변수를 사용하지 않으며, 이 변수가 설정되어 있으면 상태 표시줄에 그 사실이 표시됩니다.

## 창 {#the-window}

Workbench는 채팅 뷰로 열립니다. 사이드 메뉴에서 **Chat**, **Explorer**, **Library**, **Activity** 뷰를 전환하고 **Settings**를 엽니다. 메뉴 모음(**File**, **Edit**, **View**, **Query**, **Providers**, **Help**)에서도 같은 작업을 할 수 있으며, **View** 메뉴에서 테마를 밝게, 어둡게 또는 시스템 설정으로 지정합니다.

상태 표시줄에는 엔진의 상태, 버전, `127.0.0.1`의 Postgres 와이어 프로토콜 리스너 주소가 표시됩니다. 주소를 클릭하면 `postgres://stackql@127.0.0.1:<port>/stackql?sslmode=disable` 연결 문자열이 복사되며, Workbench가 실행되는 동안 같은 컴퓨터의 모든 Postgres 클라이언트가 이 연결 문자열을 사용할 수 있습니다. 상태를 클릭하면 엔진 바이너리, 데이터 폴더, **Restart** 버튼이 표시됩니다.

Workbench는 서로 다른 2개의 채널로 엔진에 연결합니다. 탐색기와 쿼리 편집기는 `127.0.0.1`에서 Postgres 와이어 프로토콜을 통해 [`stackql srv`](/command-line-usage/srv) 프로세스에 문을 보냅니다. 채팅은 stdio를 통해 엔진의 [MCP 서버](/command-line-usage/mcp)인 `stackql mcp` 프로세스를 거칩니다. Workbench는 두 프로세스를 직접 시작하고 중지하며, 어느 프로세스도 앱이 종료된 후에 남지 않습니다.

## 채팅 {#chat}

프로바이더에 대해 일상적인 언어로 질문하세요. 어시스턴트는 프로바이더가 노출하는 항목을 탐색하고, StackQL 문을 작성하여 엔진의 [MCP 도구](/mcp)로 실행한 다음 답변합니다.

![StackQL Workbench에서 막대 차트로 답변한 채팅 턴](/img/workbench/workbench-chat-chart.png)

각 턴에는 답변과 함께 다음 항목이 표시될 수 있습니다:

- **단계**: 어시스턴트가 답변까지 거친 과정으로, 각 도구 호출과 해당 SQL 또는 인수, 행 수, 소요 시간이 표시됩니다. 이 목록은 턴이 실행되는 동안 펼쳐져 있고 턴이 끝나면 접힙니다. 목록 맨 위 줄에는 모델 제공업체가 보고한 턴의 토큰 사용량이 표시됩니다. 입력 토큰 수, 그중 프롬프트 캐시에서 읽은 토큰 수, 출력 토큰 수입니다.
- **결과 집합**: 답변의 근거가 되는 행을 표로 보여 줍니다. 열을 클릭하면 해당 열을 기준으로 정렬됩니다. 카드의 컨트롤로 문을 표시하거나, 행을 CSV로 다운로드하거나, 탐색기의 결과 그리드에서 행을 열 수 있습니다.
- **차트**: 차트, 플롯 또는 추세를 요청하면 어시스턴트가 결과에서 막대형, 꺾은선형, 영역형, 원형 또는 분산형 차트를 그립니다. **Chart**와 **Table**로 같은 행의 두 뷰를 전환합니다.

![어시스턴트가 실행한 SQL과 결과 표가 표시된, 펼쳐진 채팅 턴의 단계](/img/workbench/workbench-chat-steps.png)

턴 위의 칩에는 턴에서 사용한 백엔드와 모델, 안전 모드가 표시되고, 위임된 에이전트의 경우 해당 에이전트에 제공된 도구도 표시됩니다. 답변을 찾는 도중 실패한 문은 대화에 나열되지 않습니다. 어시스턴트가 문을 수정하여 계속 진행하고, 실패는 앱 로그(**Help -> Show Log File**)에 기록됩니다. [활동](#activity) 뷰에는 어시스턴트가 실행한 모든 문이 실패 여부와 관계없이 나열됩니다. 대화가 비어 있으면 Workbench가 그 아래에 설치된 프로바이더의 [Query Library](#query-library) 항목에서 가져온 질문을 제안합니다.

### 모델 백엔드 {#model-backends}

채팅에는 모델 백엔드가 필요합니다. 탐색기, 쿼리 편집기, 라이브러리, 활동 로그는 모델 백엔드 없이도 동작합니다. 백엔드가 설정되지 않은 상태에서 처음 메시지를 보내면 모델 백엔드 설정(**File -> Model Backend...**)이 열립니다.

| 백엔드 | 로그인 | 참고 |
|---|---|---|
| GitHub Copilot | 이 컴퓨터의 GitHub Copilot CLI가 이미 사용하는 로그인. CLI를 설치하고 `copilot login` 명령을 한 번 실행하세요. Workbench는 로그인 정보를 볼 수 없습니다. | 요청은 Copilot 요금제 사용량에 포함됩니다. **List models**는 각 모델과 요청 1회의 비용을 표시합니다. CLI에는 엔진의 도구만 제공되며, 셸 액세스와 파일 액세스는 제공되지 않습니다. |
| Gemini | API 키 | **List models**는 키로 사용할 수 있는 모델을 읽어 옵니다. |
| Anthropic | API 키 | 위와 같습니다. |
| OpenAI-compatible | API 키, 로컬 서버의 경우 없음 | OpenAI와 Chat Completions API를 구현하는 로컬 추론 서버에 사용합니다. 서버의 기본 URL을 설정하세요. |

API 키는 운영 체제의 키 저장소(Windows 자격 증명 관리자, macOS 키체인)에 백엔드마다 1개씩 저장되며, 설정 파일에 기록되거나 앱에 표시되지 않습니다. API 키 백엔드에서는 모델이 한 단계에서 요청한 서로 독립적인 쿼리가 동시에 실행됩니다.

GitHub Copilot 백엔드에는 기본적으로 꺼져 있는 실험적 설정이 있습니다. 이 설정을 사용하면 에이전트가 여러 프로바이더, 서비스 또는 리소스에 걸친 요청의 각 부분을 하위 에이전트에 맡길 수 있습니다. 하위 에이전트에는 같은 엔진 도구와 안전 모드만 제공됩니다.

![StackQL Workbench 설정의 모델 백엔드 섹션](/img/workbench/workbench-settings-model-backend.png)

### 안전 모드 및 승인 {#safety-modes-and-approvals}

안전 모드는 메시지 입력란 옆에서 선택하며, 엔진의 MCP 서버에 [서버 모드](/command-line-usage/mcp#server-modes)로 전달됩니다. 엔진이 각 문을 분류하고 모드를 적용하며, Workbench는 자체 분류기를 실행하지 않습니다.

| 모드 | `SELECT` 및 메타데이터 | `INSERT`, `UPDATE`, `REPLACE` | `DELETE` | `EXEC` |
|---|---|---|---|---|
| Read only | 실행 | 거부 | 거부 | 거부 |
| Safe(기본값) | 실행 | 승인 필요 | 승인 필요 | 승인 필요 |
| Delete safe | 실행 | 실행 | 승인 필요 | 승인 필요 |
| Full access | 실행 | 실행 | 실행 | 실행 |

API 키 백엔드에서는 승인이 필요한 문이 그 문을 제안한 단계에 정확한 SQL과 함께 승인 카드로 표시되며, 승인한 경우에만 실행됩니다. GitHub Copilot CLI는 엔진의 승인 요청을 전달하지 않으므로, 이 백엔드에서는 승인이 필요한 문을 사용자에게 묻지 않고 엔진이 거부합니다. 승인이 필요하지 않은 문은 그대로 실행됩니다.

## 탐색기 및 쿼리 편집기 {#explorer-and-query-editor}

**Explorer** 뷰에는 프로바이더 트리, 쿼리 편집기, 결과 그리드가 있습니다.

![github 프로바이더가 펼쳐져 있고 편집기에 쿼리와 그 결과가 표시된 StackQL Workbench 탐색기](/img/workbench/workbench-explorer.png)

트리에는 설치된 프로바이더가 나열되고, 각 프로바이더 아래에 서비스, 리소스, 필드, 메서드가 나열됩니다. 메서드에는 SQL 동사(`SELECT`, `INSERT`, `UPDATE`, `DELETE`, `EXEC`), 필수 항목이 표시된 **Inputs**, **Outputs**가 표시됩니다. 트리는 펼칠 때 `SHOW` 문과 `DESCRIBE` 문으로 엔진에서 읽어 옵니다. 레지스트리에 더 새로운 버전이 있는 프로바이더에는 **UPDATE** 표시가 붙습니다. 탐색기에서는 다음 작업도 할 수 있습니다:

- 레지스트리에서 프로바이더 추가(**Providers -> Add from Registry...**) 또는 컨텍스트 메뉴에서 프로바이더 업데이트
- **Go to Resource**(Ctrl+P)로 이름을 입력하여 리소스로 이동 또는 트리 필터링
- 리소스의 컨텍스트 메뉴(**Generate SELECT**) 또는 메서드의 컨텍스트 메뉴(**Generate SELECT statement**, **Generate INSERT statement** 등)에서 문 생성. 생성된 문은 값이 필요한 자리에 `<name>` 자리 표시자가 있는 템플릿으로 새 편집기 탭에서 열리며 실행되지 않습니다
- 리소스에 대한 `DESCRIBE EXTENDED` 문 실행, 편집기에 필드 이름 삽입 또는 정규화된 이름 복사

편집기는 탭, SQL 구문 강조, 그리고 탐색기에서 로드한 정보를 바탕으로 프로바이더, 서비스, 리소스, 필드 이름의 자동 완성을 지원합니다. **Run**(Ctrl+Enter)은 편집기의 문을 한 번에 하나씩 실행하고, Ctrl+Shift+Enter는 선택 영역 또는 커서가 있는 문을 실행합니다. 문 기록에는 실행한 문이 최신 항목부터 나열되며, 문을 새 탭에서 열 수 있습니다. **Copy as CLI**는 문에 대한 `stackql exec` 명령을 복사합니다. Windows에서는 PowerShell용, macOS에서는 POSIX 셸용 명령입니다.

결과 그리드에서 열을 클릭하면 해당 열을 기준으로 정렬됩니다. 중첩된 JSON 값은 보기 좋은 서식으로 표시하고 복사할 수 있는 셀 뷰어에서 열립니다. 결과는 CSV 또는 JSON으로 내보내거나 Markdown 표로 복사할 수 있습니다. **Messages**에는 문에 대한 엔진의 알림이 표시되며, 결과가 비어 있는 이유를 프로바이더가 알려 주는 곳도 여기입니다. 엔진은 실행 중인 문을 취소할 수 없으므로 오래 걸리는 쿼리에는 **Stop waiting**이 제공되며, 이 경우에도 문은 엔진에서 완료될 수 있습니다.

## Query Library {#query-library}

**Library** 뷰에는 [StackQL Query Library](pathname:///docs/query-library/)의 항목이 사용 사례별로 그룹화되어 나열되며, 검색 기능과 프로바이더가 설치된 항목만 표시하는 옵션이 있습니다. 항목에는 설명, 프로바이더, 채울 값, 쿼리와 그 변형이 표시됩니다. **Open in editor**는 값이 들어갈 자리에 `{{name}}` 자리 표시자가 있는 문을 새 편집기 탭에서 엽니다. 값이 채워지거나 실행되지는 않습니다.

![항목이 열려 있는 StackQL Workbench Query Library](/img/workbench/workbench-library.png)

라이브러리는 Query Library 리포지토리에서 가져와 캐시됩니다. 리포지토리에 연결할 수 없으면 캐시된 사본이 표시되며, 캐시된 사본이라는 표시가 붙습니다.

## 활동 {#activity}

**Activity** 뷰에는 편집기에서 실행한 모든 문과 어시스턴트의 모든 도구 호출이 최신 항목부터 나열되며, 시간, 실행 주체(**You** 또는 **Agent**), 안전 모드, 문, 소요 시간, 행 수, 결과(실행됨, 실패, 거부됨, 승인됨, 거절됨 또는 대기 중지됨)가 표시됩니다. 실행 주체와 결과로 필터링할 수 있으며, 표시된 목록을 JSONL로 저장할 수 있습니다.

![StackQL Workbench 활동 로그](/img/workbench/workbench-activity.png)

어시스턴트의 항목은 엔진의 MCP [감사 로그](/command-line-usage/mcp#audit-log)에서 가져오므로, 결과는 엔진 자체의 결정입니다. 감사 로그에는 행 수가 없으므로 에이전트 행에는 행 수가 표시되지 않습니다.

## 자격 증명 {#credentials}

프로바이더 자격 증명은 `stackql` 명령과 마찬가지로 엔진이 읽는 환경 변수입니다. 필요한 변수는 각 프로바이더의 문서를 참조하세요. Workbench는 어떤 변수가 설정되어 있는지 표시하며, 변수 값은 표시하지 않습니다.

- **Windows**: 엔진은 사용자 계정의 변수와 컴퓨터의 변수를 가져옵니다. Workbench가 열려 있는 동안 `setx` 명령이나 시스템 설정으로 설정한 변수는 엔진을 다시 시작하는 **Providers -> Reload Credentials**를 실행한 후에 사용됩니다. Workbench를 닫을 필요는 없습니다.
- **macOS**: Finder나 Dock에서 시작한 앱은 셸 프로필에서 내보낸 변수를 볼 수 없으므로 자격 증명 파일을 사용하세요.

자격 증명 파일은 **Settings -> Credentials file**에서 설정하며, [`--env.file`](/command-line-usage/global-flags) 플래그로 엔진에 전달됩니다. dotenv 파일은 한 줄에 `KEY=VALUE` 하나를 받으므로, Google 서비스 계정 키처럼 여러 줄에 걸친 값이 있으면 엔진이 시작할 때 `expected KEY=VALUE on line N` 오류와 함께 중지됩니다. 이런 값은 한 줄로 작성하거나, 이름과 값의 단일 수준 매핑을 담은 `.json`, `.yaml` 또는 `.toml` 파일을 사용하세요. 설정을 저장하면 엔진이 다시 시작됩니다.

## 설정 {#settings}

**Settings**(Ctrl+,)에는 2개의 섹션이 있습니다. 모든 경로는 직접 입력하거나 **Browse**로 선택할 수 있습니다.

- **Engine**: `stackql` 위치, 엔진 데이터 폴더, 자격 증명 파일. 데이터 폴더는 엔진이 가져온 프로바이더를 보관하는 곳입니다. 기본값은 홈 폴더의 `.stackql` 폴더이며 `stackql` 명령도 이 폴더를 사용하므로, 한쪽에서 가져온 프로바이더를 다른 쪽에서도 사용할 수 있습니다. 엔진 설정을 저장하면 엔진이 다시 시작됩니다.
- **Model backend**: [모델 백엔드](#model-backends)를 참조하세요.

Workbench는 설치된 폴더에 아무것도 기록하지 않습니다. 상태는 사용자별로 다음 위치에 보관합니다:

| 항목 | Windows | macOS |
|---|---|---|
| 설정, 문 기록, 에이전트 감사 로그, 앱 로그 | `%APPDATA%\io.stackql.workbench` | `~/Library/Application Support/io.stackql.workbench` |
| 캐시된 프로바이더 아이콘 및 Query Library | `%LOCALAPPDATA%\io.stackql.workbench` | `~/Library/Caches/io.stackql.workbench` |
| 엔진이 가져온 프로바이더 | `%USERPROFILE%\.stackql` | `~/.stackql` |

## 바로 가기 키 {#keyboard-shortcuts}

macOS에서는 Ctrl 대신 Cmd를 사용하세요.

| 바로 가기 키 | 작업 |
|---|---|
| Ctrl+N | 새 채팅 |
| Ctrl+1, Ctrl+2, Ctrl+3, Ctrl+4 | Chat, Explorer, Activity, Library |
| Ctrl+P | 리소스로 이동 |
| Ctrl+B | 사이드 메뉴 표시 또는 숨기기 |
| Ctrl+T | 새 편집기 탭 |
| Ctrl+Enter | 실행 |
| Ctrl+Shift+Enter | 선택 영역 또는 현재 문 실행 |
| Ctrl+, | Settings |

이슈와 기능 요청은 [stackql/stackql-workbench](https://github.com/stackql/stackql-workbench/issues)에 등록하세요. **Help -> Report an Issue**에서도 이동할 수 있습니다.
