---
title: mcp
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - mcp
  - model context protocol
  - infrastructure-as-code
  - configuration-as-data
  - 클라우드 인벤토리
description: "AI 에이전트용 Model Context Protocol 서버로 StackQL을 실행하는 stackql mcp 명령: 배포 모드, 클라이언트 인증, 안전 모드, 요청 제한, 확장, 자격 증명 다시 로드, 감사 로그."
image: "/img/stackql-featured-image.png"
---

StackQL을 Model Context Protocol(MCP) 서버로 시작하는 명령입니다. AI 에이전트와 어시스턴트가 StackQL의 쿼리 기능을 사용하여 클라우드 인프라와 상호 작용할 수 있습니다.

:::info[MCP란?]

[Model Context Protocol (MCP)](https://modelcontextprotocol.io/)는 AI 애플리케이션이 외부 데이터 원본 및 도구와 상호 작용하는 방식을 표준화하는 개방형 프로토콜입니다. StackQL을 MCP 서버로 실행하면 AI 에이전트(Claude, Cursor, Continue, 사용자 지정 에이전트 등)가 자연어를 사용하여 여러 프로바이더에 걸친 클라우드 인프라를 쿼리하고 관리할 수 있습니다.

:::

* * *

### 구문 {#syntax}

독립 실행형 MCP 서버에는 `stackql mcp [flags]` 명령을 사용합니다.

MCP 서버를 PostgreSQL 와이어 프로토콜 서버와 같은 프로세스에서 함께 실행하려면 `stackql srv [flags]` 명령을 사용합니다.

* * *

### 배포 모드 {#deployment-modes}

StackQL의 MCP 서버는 다양한 아키텍처 요구 사항에 맞게 3가지 구성으로 배포할 수 있습니다. 아래 예제는 `"allow_unauthenticated": true` 설정으로 인증되지 않은 서비스에 옵트인하며, 이는 로컬 개발에 적합합니다. 다른 프로세스나 호스트가 접근할 수 있는 서버에는 대신 Bearer 토큰을 구성하세요. [HTTP 클라이언트 인증](#http-client-authentication)을 참조하세요.

#### 1. 독립 실행형 MCP 서버 {#1-standalone-mcp-server}

지정한 포트에서 StackQL을 전용 MCP 서버로 실행합니다.

```bash
stackql mcp \
  --mcp.server.type=http \
  --mcp.config '{"server": {"transport": "http", "address": "127.0.0.1:9912", "allow_unauthenticated": true}}'
```

**사용 사례:** MCP 프로토콜 액세스만 필요하고 PostgreSQL 와이어 프로토콜 호환성은 필요하지 않은 경우입니다.

#### 2. MCP + PostgreSQL 서버(인메모리) {#2-mcp--postgresql-server-in-memory}

MCP 서버와 PostgreSQL 서버를 동시에 실행하며, 두 서버는 인메모리 방식으로 통신합니다.

```bash
stackql srv \
  --mcp.server.type=http \
  --mcp.config '{"server": {"transport": "http", "address": "127.0.0.1:9912", "allow_unauthenticated": true}}' \
  --pgsrv.port 5665
```

**사용 사례:** AI 에이전트용 MCP 프로토콜 액세스와 기존 데이터베이스 클라이언트용 PostgreSQL 와이어 프로토콜이 모두 필요하고, 인메모리 통신으로 최대 성능을 얻으려는 경우입니다.

#### 3. MCP + PostgreSQL 서버(역방향 프록시) {#3-mcp--postgresql-server-reverse-proxy}

TCP 기반 통신으로 두 서버를 실행합니다. 분산 배포와 TLS 암호화를 지원합니다.

```bash
stackql srv \
  --mcp.server.type=reverse_proxy \
  --mcp.config '{"server": {"transport": "http", "address": "127.0.0.1:9004", "allow_unauthenticated": true}, "backend": {"dsn": "postgres://stackql:stackql@127.0.0.1:5446?default_query_exec_mode=simple_protocol"}}' \
  --pgsrv.port 5446
```

**TLS 암호화 사용:**

```bash
stackql srv \
  --mcp.server.type=reverse_proxy \
  --mcp.config '{"server": {"tls_cert_file": "/path/to/server_cert.pem", "tls_key_file": "/path/to/server_key.pem", "transport": "http", "address": "127.0.0.1:9004", "auth_token_env_var": "STACKQL_MCP_TOKEN"}, "backend": {"dsn": "postgres://stackql:stackql@127.0.0.1:5446?default_query_exec_mode=simple_protocol"}}' \
  --pgsrv.port 5446
```

TLS는 통신을 암호화하지만 클라이언트를 인증하지는 않으므로, 이 예제에서는 `STACKQL_MCP_TOKEN` 환경 변수에 저장된 Bearer 토큰도 요구합니다.

**사용 사례:** MCP 워크로드와 PostgreSQL 워크로드를 서로 다른 프로세스나 호스트로 분리해야 하거나, MCP 엔드포인트에 TLS 암호화가 필요한 경우입니다.

* * *

### 구성 옵션 {#configuration-options}

#### MCP 서버 유형 {#mcp-server-type}

| 유형 | 설명 |
|--|--|
|`http`|직접 HTTP 서버 모드입니다. MCP 요청은 StackQL 엔진이 프로세스 내에서 처리합니다.|
|`reverse_proxy`|역방향 프록시 모드입니다. MCP 요청은 구성된 DSN을 통해 백엔드 PostgreSQL 서버로 전달됩니다. `stackql srv` 명령과 함께 사용합니다.|
|`stdio`|표준 입력/출력 전송 방식입니다. 서버는 `stdin`에서 요청을 읽고 `stdout`에 응답을 씁니다. 편집기에 내장된 MCP 클라이언트(Claude Desktop, Cursor 등)에서 사용합니다.|

#### MCP 로그 형식 {#mcp-log-format}

`--mcp.log.format` 플래그는 감사 로그 인코딩을 선택합니다. 인코딩은 `jsonl`(기본값) 또는 `otel`(OpenTelemetry OTLP/JSON 로그 레코드) 중 하나입니다. 이 플래그는 구성 객체의 `server.audit.format` 설정을 재정의합니다. [로그 형식](#log-format)을 참조하세요.

#### MCP 프로토콜 버전 {#mcp-protocol-version}

`--mcp.protocol.version` 플래그는 서버가 알리는 최신 프로토콜 리비전을 설정합니다. 값은 `auto`(기본값, 지원되는 모든 리비전), `2026-07-28`(세션 없는 방식만) 또는 `2025-11-25` 같은 이전 리비전(해당 리비전과 그 이전 리비전)입니다. 이 플래그는 구성 객체의 `server.protocol_version` 설정을 재정의합니다. [리비전 고정](#pinning-the-revision)을 참조하세요.

#### MCP 구성 객체 {#mcp-configuration-object}

`--mcp.config` 플래그는 다음 구조의 JSON 객체를 받습니다.

##### 서버 구성 {#server-configuration}

| 필드 | 설명 | 필수 |
|--|--|--|
|`server.transport`|전송 프로토콜: `http` 또는 `stdio`.|예|
|`server.address`|MCP 서버를 바인딩할 주소와 포트입니다(예: `127.0.0.1:9912`). HTTP 전송 방식 전용입니다.|`http`인 경우|
|`server.tls_cert_file`|HTTPS용 TLS 인증서 파일의 경로입니다.|아니요|
|`server.tls_key_file`|HTTPS용 TLS 개인 키 파일의 경로입니다.|아니요|
|`server.auth_token_env_var`|사전 공유 Bearer 토큰을 저장한 환경 변수의 이름입니다. 설정하면 모든 HTTP 요청에 `Authorization: Bearer <token>` 헤더가 있어야 합니다. 변수가 설정되지 않았거나 비어 있으면 서버가 시작되지 않습니다. [HTTP 클라이언트 인증](#http-client-authentication)을 참조하세요.|`http`인 경우 이 필드, `oauth` 필드 또는 `allow_unauthenticated` 필드 중 하나|
|`server.oauth`|OAuth 리소스 서버 구성입니다. 모든 HTTP 요청에는 신뢰할 수 있는 외부 권한 부여 서버가 발급한 서명된 JWT가 있어야 합니다. `auth_token_env_var` 또는 `allow_unauthenticated` 필드와 함께 사용할 수 없습니다. [OAuth JWT 인증](#oauth-jwt-authentication)을 참조하세요.|`http`인 경우 이 필드, `auth_token_env_var` 필드 또는 `allow_unauthenticated` 필드 중 하나|
|`server.allow_unauthenticated`|클라이언트 인증 없이 HTTP 전송 방식을 제공하기 위한 명시적 옵트인입니다. 기본값은 `false`입니다.|`http`인 경우 이 필드, `auth_token_env_var` 필드 또는 `oauth` 필드 중 하나|
|`server.approval_key_env_var`|[승인 요청](#server-modes)과 함께 반환되는 요청 상태에 서명하는 HMAC-SHA256 키를 저장한 환경 변수의 이름입니다. 값은 32바이트 이상이어야 하며, 로그에 기록되거나 감사되지 않습니다. 설정하지 않으면 각 프로세스가 임의의 키를 사용하며, 이는 `stdio`와 단일 HTTP 인스턴스에 적합합니다. 부하 분산 장치 뒤에 있는 세션 없는 HTTP 배포에서는 모든 인스턴스에 같은 값을 설정하세요.|아니요|
|`server.mode`|변경 작업과 수명 주기 작업을 게이트 제어하는 안전 계약입니다. `read_only`, `safe`(기본값), `delete_safe`, `full_access` 중 하나입니다. [서버 모드](#server-modes)를 참조하세요.|아니요|
|`server.read_only`|`mode: read_only`의 **레거시** 부울 별칭입니다. 두 필드가 모두 설정되면 `mode` 필드가 우선합니다.|아니요|
|`server.max_concurrent_requests`|프로세스의 모든 클라이언트에 걸쳐 동시에 진행 중인 백엔드 호출의 최대 수입니다. 이를 초과하는 호출은 큐에서 대기합니다. 기본값은 `100`이며, `0` 또는 음수 값을 지정하면 상한이 제거됩니다. [요청 제한](#request-limits)을 참조하세요.|아니요|
|`server.request_timeout`|백엔드 호출 하나에 허용되는 시간(큐 대기 시간 포함)으로, `"30s"` 또는 `"2m"` 같은 기간 문자열로 지정합니다. 기본값은 `"30s"`이며, `"0s"` 또는 음수 값을 지정하면 기한이 제거됩니다. [요청 제한](#request-limits)을 참조하세요.|아니요|
|`server.render`|도구 결과 텍스트의 기본 렌더링 형식: `markdown`(기본값) 또는 `json`. 도구 호출의 `format` 인수가 이 설정을 재정의합니다.|아니요|
|`server.stateless`|세션 없이(`Mcp-Session-Id` 없이) Streamable HTTP를 제공합니다. HTTP에서는 이 방식으로 프로토콜 리비전 `2026-07-28`을 제공합니다. 기본값은 `false`입니다. `stdio`에서는 무시됩니다. [프로토콜 리비전 지원](#protocol-revision-support)을 참조하세요.|아니요|
|`server.protocol_version`|알리는 최신 프로토콜 리비전: `auto`(기본값), `2026-07-28` 또는 `2025-11-25` 같은 이전 리비전. `2026-07-28` 리비전을 지정하면 Streamable HTTP에서 `stateless` 설정이 암시적으로 적용됩니다. [리비전 고정](#pinning-the-revision)을 참조하세요.|아니요|
|`server.audit`|감사 하위 시스템 구성입니다. `audit.format` 키(`jsonl` 또는 `otel`)를 포함합니다. [감사 로그](#audit-log)를 참조하세요.|아니요|
|`server.extensions`|옵트인 MCP 확장: `skills`, `tasks`, `files`이며, 각각 기본적으로 꺼져 있습니다. [MCP 확장](#mcp-extensions)을 참조하세요.|아니요|

##### 백엔드 구성(역방향 프록시 모드 전용) {#backend-configuration-reverse-proxy-mode-only}

| 필드 | 설명 | 필수 |
|--|--|--|
|`backend.dsn`|백엔드 StackQL 서버의 PostgreSQL 연결 문자열입니다.|예(`reverse_proxy`인 경우)|

<br />

:::info

최적의 호환성을 위해 백엔드 DSN에 `default_query_exec_mode=simple_protocol` 매개 변수를 포함하는 것이 좋습니다.

:::

##### 허용 목록 {#allowlists}

| 필드 | 설명 |
|--|--|
|`enabled_tools`|서버가 게시할 수 있는 도구 이름의 배열입니다. 생략하거나 비어 있으면 모든 기본 제공 도구가 등록됩니다. 좁은 범위의 하위 집합(예: 읽기 전용 인벤토리 서버)을 노출할 때 사용합니다.|
|`enabled_prompts`|프롬프트 이름의 배열입니다. `enabled_tools` 필드와 같은 방식으로 동작하지만 프롬프트에 적용됩니다.|
|`enabled_resources`|리소스 이름의 배열입니다. `enabled_tools` 필드와 같은 방식으로 동작하지만 리소스에 적용됩니다. 모든 리소스가 필터링되어 제외되면 리소스 기능이 선언되지 않습니다.|

<br/>

다음 예제는 `server_info` 도구와 `list_providers` 도구만 게시하는 서버입니다:

```json
{
  "server": {"transport": "http", "address": "127.0.0.1:9912", "allow_unauthenticated": true},
  "enabled_tools": ["server_info", "list_providers"]
}
```

##### 기타 최상위 필드 {#other-top-level-fields}

| 필드 | 설명 |
|--|--|
|`disable_instructions`|`true`로 설정하면 원래 `initialize` 결과(및 `stackql://docs/instructions` 리소스)에 반환되는 서버 지침이 반환되지 않습니다. 기본값은 `false`입니다.|
|`query_library`|[`query_library_search`](/mcp/query_library_search) 도구와 [`query_library_get`](/mcp/query_library_get) 도구가 게시된 Query Library를 읽는 위치입니다. 키: `base_url`(기본값 `https://stackql.io/docs/query-library` 또는 `STACKQL_QUERY_LIBRARY_BASE_URL` 환경 변수), `fallback_url`(기본값은 원시 GitHub 미러), `offline`(`true`이면 바이너리에 내장된 스냅샷만 제공, `STACKQL_QUERY_LIBRARY_OFFLINE` 환경 변수로도 설정 가능), `ttl_seconds`(매니페스트 캐시 수명, 기본값 `300`, `STACKQL_QUERY_LIBRARY_TTL` 환경 변수로도 설정 가능). 구성 값이 환경 변수보다 우선합니다. 모든 가져오기가 실패하면 도구는 캐시된 사본이나 내장된 사본을 제공하고 응답에 `stale` 플래그를 지정합니다.|

* * *

### 프로토콜 리비전 지원 {#protocol-revision-support}

프로토콜 리비전 `2026-07-28`, `server.stateless` 필드, `otel` 감사 로그 형식은 StackQL `v0.11.660` 이상에서 사용할 수 있습니다. `server.protocol_version` 필드와 `--mcp.protocol.version` 플래그는 StackQL `v0.12.732` 이상에서 사용할 수 있습니다.

서버는 [Go MCP SDK](https://github.com/modelcontextprotocol/go-sdk)가 지원하는 Model Context Protocol의 모든 리비전을 지원하며 클라이언트별로 협상합니다. 따라서 여러 종류의 클라이언트가 섞여 있어도 하나의 서버로 작동합니다.

| 리비전 | 수명 주기 | 승인 요청(`safe` / `delete_safe`) |
|--|--|--|
|`2026-07-28`(알림 대상)|핸드셰이크 없음: `server/discover` 요청 후, 모든 요청이 `_meta`에 `io.modelcontextprotocol/protocolVersion` 키와 `io.modelcontextprotocol/clientCapabilities` 키를 포함합니다(HTTP에서는 `Mcp-Protocol-Version`, `Mcp-Method`, `Mcp-Name` 헤더도 포함).|`input_required` 결과이며, 클라이언트가 `inputResponses` 필드와 함께 다시 시도합니다(SEP-2322).|
|`2025-11-25`, `2025-06-18`|`initialize` / `notifications/initialized` 핸드셰이크.|서버가 시작하는 `elicitation/create` 요청.|
|`2025-03-26`, `2024-11-05`|위와 같음.|위와 같음.|

<br />

**stdio**는 하나의 프로세스에서 모든 리비전을 제공합니다. `2026-07-28` 클라이언트의 첫 요청은 핸드셰이크 없이 처리되고, 이전 클라이언트의 `initialize` 요청도 계속 작동합니다. Claude Desktop, npm / PyPI 런처, Docker 이미지에서는 따로 구성할 것이 없습니다.

**Streamable HTTP**는 기본적으로 클라이언트마다 세션을 두는 상태 저장 모델(`Mcp-Session-Id`)을 사용하며, SDK는 `2025-11-25`까지의 리비전에 이 모델을 제공합니다. `2026-07-28` 요청에는 JSON-RPC 오류 `-32022`(지원되지 않는 프로토콜 버전, `v0.12.718`까지의 릴리스에서는 일반 HTTP 400)로 응답하며, 이 오류의 `data.supported` 필드에는 핸드셰이크 리비전이 나열됩니다. `server/discover` 요청도 같은 리비전을 알립니다. 따라서 클라이언트는 낮은 리비전으로 협상하고, 기존 HTTP 통합은 세션과 승인 요청을 그대로 유지합니다. HTTP에서 `2026-07-28` 리비전을 네이티브로 제공하려면 `server.stateless` 필드를 설정합니다(또는 [아래](#pinning-the-revision)와 같이 리비전을 `2026-07-28`로 고정합니다):

```bash
stackql mcp \
  --mcp.server.type=http \
  --mcp.config '{"server": {"transport": "http", "address": "127.0.0.1:9912", "allow_unauthenticated": true, "stateless": true}}'
```

세션 없는 서버는 `Mcp-Session-Id` 헤더를 발급하지 않습니다. `GET` 요청과 `DELETE` 요청에는 405로 응답합니다(해제할 세션이 없음). `tools/list`, `prompts/list`, `resources/list` 결과는 연결과 관계없이 동일하게 유지하며, 승인 왕복은 `input_required` 결과를 통해 처리합니다. 이전 클라이언트의 `initialize` 요청은 여전히 받아들이고 읽기 요청도 처리합니다. 하지만 해당 클라이언트가 초기화 시 선언한 엘리시테이션(elicitation) 기능은 유지할 수 없습니다(각 요청이 임시 세션을 받기 때문입니다). 따라서 이전 클라이언트는 세션 없는 서버에서 승인이 필요한 쓰기를 승인할 수 없습니다. 현재 리비전을 사용하는 호스트에는 `stateless` 설정을, 이전 클라이언트가 아직 포함된 환경에는 기본 설정을 선택하세요.

서버는 호출 간 상태를 보유하지 않습니다. 모드, 감사, 프로바이더 자격 증명은 프로세스 수준 구성이므로 명시적 핸들 뒤로 옮겨야 할 것이 없습니다.

#### 리비전 고정 {#pinning-the-revision}

기본적으로 서버는 지원되는 모든 리비전을 알리고 클라이언트별로 협상합니다. `--mcp.protocol.version` 플래그 또는 구성 객체의 `server.protocol_version` 필드(플래그가 우선함)로 알릴 최신 리비전을 설정합니다:

```bash
# sessionless only; stateless Streamable HTTP is implied
stackql mcp \
  --mcp.server.type=http \
  --mcp.protocol.version=2026-07-28 \
  --mcp.config '{"server": {"transport": "http", "address": "127.0.0.1:9912", "allow_unauthenticated": true}}'

# handshake lifecycle only
stackql mcp --mcp.server.type=stdio --mcp.protocol.version=2025-11-25
```

| 값 | 알리는 리비전 | 효과 |
|--|--|--|
|`auto`(기본값) 또는 생략|지원되는 모든 리비전.|위와 같은 협상: 양쪽이 모두 지원하는 가장 높은 리비전.|
|`2026-07-28`|`2026-07-28`만.|세션 없는 방식만 사용하며, Streamable HTTP에서는 `stateless` 설정이 암시적으로 적용됩니다. 이전 클라이언트의 `initialize` 요청에는 `2025-11-25`로 응답합니다. 이는 해당 클라이언트가 응답을 새 수명 주기로 해석하지 않고 연결을 끊도록 하는 신호입니다.|
|`2025-11-25`(또는 그 이전의 모든 리비전)|해당 리비전과 그 이전의 모든 리비전.|핸드셰이크 수명 주기만 사용합니다. `2026-07-28` 요청은 JSON-RPC 오류 `-32022`를 받으며, `data.supported` 필드에 알리는 리비전이 나열되므로 클라이언트가 다시 협상할 수 있습니다. 이전 핸드셰이크 클라이언트는 자체 리비전을 유지합니다.|

<br />

그 밖의 값은 시작 시 구성 유효성 검사에 실패하며, 오류 메시지에 허용되는 값이 표시됩니다.

#### 전송 방식 제한 {#transport-limits}

Streamable HTTP 요청 본문은 4MiB로 제한되며(초과 시 HTTP 413), 1000단계보다 깊게 중첩된 JSON은 구문 분석 전에 거부되고, 단일 `stdio` 프레임은 8MiB로 제한됩니다. 이 제한은 구성할 수 없으며, 모두 서버가 받아들이는 어떤 SQL 문보다도 훨씬 큽니다.

Streamable HTTP 리스너는 고정된 연결 제한도 적용합니다. 요청 헤더 읽기 시간 제한은 10초, 전체 요청 읽기 시간 제한은 30초, keep-alive 유휴 시간 제한은 60초이며, 요청 헤더의 최대 크기는 1MiB입니다. Streamable HTTP 응답은 이벤트를 전달하는 동안 열린 상태로 유지될 수 있으므로 쓰기 시간 제한은 없습니다. 이 제한은 아래의 [요청 제한](#request-limits)과 별개로 적용됩니다.

#### 응답 캐시 메타데이터 {#response-cache-metadata}

리비전 `2026-07-28`에서 목록 결과(`tools/list`, `prompts/list`, `resources/list` 및 스킬 목록)에는 수명이 30초인 비공개 캐시 메타데이터가 포함됩니다. 리소스 콘텐츠와 `server/discover` 결과는 비공개이며 즉시 만료된 것으로 표시됩니다. 쿼리 결과는 캐시되지 않습니다.

* * *

### 요청 제한 {#request-limits}

:::note

이 제한은 StackQL `v1.1.959` 이상에서 적용됩니다.

:::

`server.max_concurrent_requests` 필드와 `server.request_timeout` 필드는 서버의 백엔드 작업을 제한합니다. 기본값은 동시 백엔드 호출 100개와 30초 시간 제한이며, `server` 객체에 다른 필드를 설정하더라도 생략된 설정은 기본값을 유지합니다. 명시적인 `0`(시간 제한의 경우 `"0s"`) 또는 음수 값은 해당 제한을 비활성화합니다.

```bash
stackql mcp \
  --mcp.server.type=http \
  --mcp.config '{"server": {"transport": "http", "address": "127.0.0.1:9912", "allow_unauthenticated": true, "max_concurrent_requests": 8, "request_timeout": "2m"}}'
```

- 이 제한은 백엔드 작업(쿼리, 탐색, 레지스트리 및 자격 증명 호출)에 적용되며 프로세스의 모든 클라이언트가 공유합니다. `server_info` 도구는 백엔드 작업을 수행하지 않으므로 제한되지 않습니다.
- `max_concurrent_requests` 설정은 동시에 진행 중인 호출 수의 상한을 정하며, 이를 초과하는 호출은 큐에서 대기합니다. `request_timeout` 설정은 큐 대기 시간을 포함하여 호출 하나에 허용되는 시간이므로 두 설정을 모두 지정하세요. 시간 제한이 없으면 큐에 있는 호출은 클라이언트가 포기할 때까지 대기합니다.
- [모드](#server-modes)에 의해 거부된 호출이나 사용자 승인을 기다리는 호출은 슬롯을 점유하지 않으며 허용 시간도 소비하지 않습니다.
- 두 결과 모두 해당 설정의 이름을 표시하는 도구 오류이며 감사 로그에 기록됩니다. `server busy` 오류는 호출이 실행되지 않았음을 의미하므로 안전하게 다시 시도할 수 있습니다. 시간 제한을 초과한 변경 작업 호출이나 수명 주기 작업 호출은 이미 프로바이더에 적용되었을 수 있으므로, 다시 시도하기 전에 상태를 확인하세요.
- `request_timeout` 값은 예상되는 가장 느린 호출보다 크게 설정하세요. 이 값을 초과하는 호출은 취소됩니다. 오래 걸리는 네이티브 IaC 실행은 자체 시간 제한이 있는 [태스크](#tasks)로 실행할 수 있습니다.

* * *

### 자격 증명 로드 및 다시 로드(`--env.file` + `reload_credentials`) {#credential-resourcing---envfile--reload_credentials}

:::note

`--env.file` 플래그와 `reload_credentials` 도구는 StackQL `v0.10.542` 이후 릴리스에서 사용할 수 있습니다.

:::

프로세스 환경 블록은 생성 시점에 고정됩니다. 이로 인해 MCP 서버에 2가지 문제가 생깁니다:

- 자격 증명 환경 변수 없이 데스크톱 클라이언트(Claude Desktop, Cursor 등)가 생성한 MCP `stdio` 서버는 해당 변수를 볼 수 없습니다. 클라이언트가 자체 환경을 하위 프로세스에 전달하기 때문입니다.
- 교체된 단기 자격 증명이 장기 실행 서버 세션에 전달되지 않습니다.

`--env.file` 플래그는 변경 가능한 자격 증명 저장소 역할을 하는 자격 증명 파일을 지정하여 두 문제를 모두 해결합니다:

```bash
stackql mcp --mcp.server.type=stdio --env.file /path/to/stackql-credentials.env
```

#### 로드 동작 방식 {#sourcing-semantics}

파일은 모든 진입점(`exec`, `shell`, `srv`, `registry`, `mcp`)에서 시작 시 프로세스 환경으로 로드됩니다:

- 플래그가 비어 있거나 설정되지 않은 경우 아무 작업도 수행하지 않습니다. 자격 증명은 요청 시점에 프로세스 환경에서 지연 방식으로 확인되며, 이는 기존 동작과 정확히 같습니다.
- 파일이 없으면 시작 시 접미사에 따라 선택된 형식의 빈 파일로 생성됩니다(Unix에서는 모드 `0600`, 상위 디렉터리 포함). 따라서 패키지 설치에서는 이 플래그를 조건 없이 전달할 수 있습니다. 기존 파일은 수정되지 않습니다.
- 형식이 잘못되었거나 읽을 수 없는 파일은 시작 시 치명적 오류가 됩니다. dotenv 파일에서 빈 줄이나 주석이 아니면서 `=` 문자가 없는 줄이 있으면 `expected KEY=VALUE on line N` 오류와 함께 시작이 중단됩니다(`v1.0.888`까지의 릴리스에서는 이러한 줄을 건너뛰었습니다).
- 값이 비어 있지 않은 키만 설정합니다. 기존 프로세스 환경 변수는 **덮어씁니다**(파일이 단일 정보 출처입니다). 변수를 해제하는 일은 없습니다.
- 이 플래그는 명령줄 전용이며, `.stackqlrc` 파일에서 로드되지 않습니다.

형식은 파일 접미사로 결정됩니다. `.toml`, `.yaml`, `.yml` 또는 `.json`으로 끝나는 파일에는 문자열 키를 스칼라 값에 매핑하는 단일 평면 매핑이 있어야 합니다(구조화된 `null`은 텍스트 `null`이 됩니다). 구조화된 형식은 StackQL `v1.1.959` 이상에서 사용할 수 있습니다. 그 밖의 접미사는 dotenv로 읽으며, 한 줄에 하나의 `KEY=VALUE` 쌍을 지정합니다. `#` 주석, 빈 줄, 선택적 `export ` 접두사, 값을 감싸는 선택적 작은따옴표 또는 큰따옴표, CRLF 줄 끝을 모두 허용합니다:

```bash
# stackql-credentials.env
export OKTA_SECRET_KEY="00abc...xyz"
STACKQL_GITHUB_USERNAME=myuser
STACKQL_GITHUB_PASSWORD='ghp_mytoken'
```

다음은 같은 자격 증명을 `stackql-credentials.yaml` 파일에 YAML로 작성한 예입니다:

```yaml
OKTA_SECRET_KEY: "00abc...xyz"
STACKQL_GITHUB_USERNAME: myuser
STACKQL_GITHUB_PASSWORD: ghp_mytoken
```

#### `reload_credentials` {#reload_credentials}

[`reload_credentials`](/mcp/reload_credentials) 도구는 세션 도중에 `--env.file` 파일을 프로세스 환경으로 다시 로드한 다음, 프로바이더별 자격 증명 확인 상태를 보고합니다. 시크릿 값은 반환하거나 로그에 기록하거나 감사하지 않으며, 이름과 상태만 다룹니다. `--env.file` 플래그가 구성되지 않은 경우 이 도구는 상태 확인 기능만 수행합니다.

쿼리가 자격 증명 확인에 실패하면 MCP 오류에 에이전트가 `reload_credentials` 도구를 호출하고 다시 시도하도록 안내하는 힌트가 포함됩니다. 따라서 에이전트형 클라이언트는 자가 복구됩니다. 자격 증명을 파일에 쓰고 에이전트에 다시 로드를 요청하면 실패한 쿼리가 재시도 시 성공합니다. 서버를 다시 시작할 필요가 없습니다.

`reload_credentials` 도구는 `reverse_proxy` 백엔드 모드에서 지원되지 않습니다. 쿼리가 원격 stackql 서버 프로세스에서 실행되므로, 이 도구는 백엔드 서버에서 다시 로드하도록 사용자에게 안내하는 오류를 반환합니다.

#### Windows 및 Claude Desktop {#windows-and-claude-desktop}

`setx` 명령은 실행 중인 프로세스가 아니라 레지스트리에 기록하며, Claude Desktop은 자체(오래된) 환경을 MCP 하위 프로세스에 전달합니다. 따라서 자격 증명을 변경하려면 일반적으로 Claude Desktop을 완전히 다시 시작해야 합니다. `--env.file` 플래그를 사용하면 자격 증명 파일을 언제든지 생성하거나 교체할 수 있으며, `reload_credentials` 도구가 다시 시작 없이 변경 사항을 반영합니다. 구성 예제는 [Claude Desktop에서 StackQL 사용](/getting-started/claude-desktop)을 참조하세요.

* * *

### HTTP 클라이언트 인증 {#http-client-authentication}

:::note

`server.auth_token_env_var` 필드와 `server.allow_unauthenticated` 필드는 StackQL `v0.12.742` 이상에서 사용할 수 있습니다.

:::

HTTP 전송 방식에는 클라이언트 인증이 필요합니다. `server.auth_token_env_var` 필드는 사전 공유 Bearer 토큰을 저장한 환경 변수의 이름을 지정합니다. 모든 요청은 `Authorization: Bearer <token>` 헤더를 포함해야 하며, 그렇지 않으면 `401`로 응답합니다. 토큰은 환경에서 읽으므로 `--mcp.config` 값이나 프로세스 인수에 나타나지 않습니다.

```bash
export STACKQL_MCP_TOKEN="$(openssl rand -hex 32)"

stackql mcp \
  --mcp.server.type=http \
  --mcp.config '{"server": {"transport": "http", "address": "127.0.0.1:9912", "auth_token_env_var": "STACKQL_MCP_TOKEN"}}'
```

:::info[서버 인증 필요]

클라이언트 인증 없이 제공하려면 명시적으로 옵트인해야 합니다. `server` 객체에 `"allow_unauthenticated": true` 값을 설정하세요. `auth_token_env_var`, [`oauth`](#oauth-jwt-authentication), `allow_unauthenticated` 키가 모두 없으면 서버는 시작 시 `auth_token_env_var` 키와 `allow_unauthenticated` 키의 이름을 표시하는 메시지와 함께 종료됩니다. 토큰 변수가 설정되지 않았거나 비어 있는 경우에도 종료됩니다. `v0.12.742` 릴리스부터는 `http` 전송 방식을 사용할 때 `server` 객체에 이 중 하나를 추가해야 합니다.

:::

TLS(`tls_cert_file` / `tls_key_file`)는 통신을 암호화하지만 클라이언트를 인증하지는 않습니다. 루프백 이외의 리스너에는 토큰과 함께 사용하세요. 교차 출처 브라우저 요청(일치하지 않는 `Origin` 헤더 또는 교차 사이트 `Sec-Fetch-Site` 헤더)은 인증 여부와 관계없이 `403`으로 거부됩니다. 번들로 제공되는 `stackql_mcp_client` 클라이언트는 `Authorization` 헤더를 보내지 않으므로, 이 클라이언트가 사용하는 서버는 인증되지 않은 서비스에 옵트인해야 합니다.

`v1.0`부터 [`--access.config`](/command-line-usage/access-management) 플래그로 서버를 시작하면 공유 토큰 게이트 대신 호출자별 인증이 적용됩니다. 각 HTTPS 요청은 구성된 JWT, 정적 Bearer 또는 상호 TLS(mTLS) 방식으로 확인되고, 정책 규칙에 따라 권한이 부여됩니다. 이 경우 서버 TLS는 필수입니다. HTTP를 통한 `local_os` 인증은 거부되며, 자격 증명이 없는 요청은 서버의 환경 토큰으로 대체되지 않습니다. 액세스 관리는 `reverse_proxy` 서버 유형에서 사용할 수 없습니다.

#### OAuth JWT 인증 {#oauth-jwt-authentication}

:::note

`server.oauth` 필드는 StackQL `v1.1.959` 이상에서 사용할 수 있습니다.

:::

`server.oauth` 필드를 설정하면 HTTP 전송 방식이 OAuth 리소스 서버가 됩니다. 모든 MCP 요청은 신뢰할 수 있는 외부 권한 부여 서버가 발급한 서명된 JWT를 `Authorization: Bearer` 헤더에 포함해야 합니다. StackQL은 토큰 검증만 수행하며, 토큰을 획득하거나 권한 부여 서버 역할을 하지 않습니다. `jwks_ca_file`, `cache_ttl`, `clock_skew`를 제외한 모든 키는 필수입니다:

```yaml
server:
  transport: http
  address: 127.0.0.1:9912
  tls_cert_file: /etc/stackql/server_cert.pem
  tls_key_file: /etc/stackql/server_key.pem
  oauth:
    issuer: https://auth.example.com/
    audience: https://mcp.example.com/
    resource: https://mcp.example.com/
    jwks_url: https://auth.example.com/.well-known/jwks.json
    # jwks_ca_file: /etc/stackql/oauth-issuer-ca.pem
    metadata_url: https://mcp.example.com/.well-known/oauth-protected-resource
    scopes: [stackql:query]
    algorithms: [RS256]
    cache_ttl: 5m
    clock_skew: 30s
```

| 키 | 설명 |
|--|--|
|`issuer`|예상되는 `iss` 클레임입니다.|
|`audience`|예상되는 `aud` 클레임입니다.|
|`resource`|리소스 메타데이터에 게시되는 보호된 리소스 URI입니다.|
|`jwks_url`|권한 부여 서버가 서명 키를 게시하는 위치입니다. 리디렉션은 따르지 않습니다.|
|`jwks_ca_file`|비공개 권한 부여 서버용 선택적 PEM CA 번들입니다. 생략하면 시스템 신뢰 루트를 사용합니다.|
|`metadata_url`|보호된 리소스 메타데이터 문서의 URL입니다. 이 URL의 경로는 루트가 아니어야 하며, 자격 증명 없이 제공됩니다.|
|`scopes`|모든 토큰이 포함해야 하는 범위입니다.|
|`algorithms`|허용되는 서명 알고리즘입니다(예: `RS256`). RSA 키는 2048비트에서 4096비트 사이여야 합니다.|
|`cache_ttl`|가져온 서명 키를 캐시하는 기간입니다(범위가 제한됨).|
|`clock_skew`|토큰 시간 클레임에 적용되는 허용 오차입니다(범위가 제한됨).|

<br/>

- 토큰에는 구성된 발급자와 대상, 만료 시간, 구성된 모든 범위가 포함되어야 합니다. 발급자, JWKS, 리소스, 메타데이터 URL은 모두 HTTPS여야 합니다.
- 알 수 없는 키 ID가 있으면 키 캐시를 새로 고치며, 새로 고침은 최대 초당 1번 수행됩니다. 따라서 이전 키를 사용 중지하기 전에 대체 키를 게시하세요.
- JWKS 응답을 사용할 수 없거나 응답이 유효하지 않으면 서버 오류로 처리되어 요청이 차단됩니다. 유효하지 않은 토큰은 인증 거부를 받습니다.
- `oauth` 설정은 `transport: http`에서만 지원되며, `auth_token_env_var`, `allow_unauthenticated` 또는 클라이언트 인증서 인증과 함께 사용할 수 없습니다. 신뢰할 수 있는 역방향 프록시에서 TLS가 종료되는 경우를 포함하여 엔드포인트는 HTTPS로 제공하세요.
- 불투명 토큰 인트로스펙션, 즉시 해지, DPoP 또는 mTLS 바인딩 액세스 토큰은 지원되지 않습니다. `oauth` 설정이 없으면 사전 공유 Bearer 토큰과 `stdio`는 이전과 같이 동작합니다.

* * *

### 서버 모드 {#server-modes}

`server.mode` 필드는 4가지 안전 계약 중 하나를 선택합니다. 4가지 모두 메타데이터 읽기와 읽기 전용으로 분류된 `SELECT` 문을 허용하며, 변경 작업, 수명 주기 작업, 효과를 분류할 수 없는 문을 처리하는 방식이 다릅니다.

| 모드 | `SELECT` / 메타데이터 | `INSERT` / `UPDATE` / `REPLACE` | `DELETE` | `EXEC`(수명 주기) |
|--|--|--|--|--|
|`read_only`|허용|거부|거부|거부|
|`safe`(기본값)|허용|승인 필요|승인 필요|승인 필요|
|`delete_safe`|허용|허용|승인 필요|승인 필요|
|`full_access`|허용|허용|허용|허용|

<br />

**거부**는 클라이언트에 즉시 오류를 반환합니다.

**승인 필요**는 협상된 [프로토콜 리비전](#protocol-revision-support)에 따라 MCP 엘리시테이션 흐름을 사용합니다:

- 클라이언트가 엘리시테이션 기능을 알린 경우(초기화 시, 또는 `2026-07-28`에서는 요청별 `_meta` 클라이언트 기능에서), 서버는 짧은 메시지(도구 이름, 쿼리 클래스, SQL)로 사용자에게 작업 승인을 요청합니다. `2026-07-28`에서는 승인 요청이 `stackql_approval` ID의 `elicitation/create` 입력 요청을 담은 `input_required` 결과로 반환되고, 클라이언트는 `inputResponses` 필드에 응답을 넣어 호출을 다시 시도합니다. 이전 리비전에서는 서버가 호출 도중에 `elicitation/create` 요청을 직접 보냅니다. 사용자는 수락, 거절 또는 취소할 수 있습니다.
- 클라이언트가 엘리시테이션 기능을 알리지 **않은** 경우, 도구는 부족한 기능을 설명하고 운영자에게 `full_access` 모드를 안내하는 메시지와 함께 거부됩니다.

승인은 클라이언트가 응답하므로, 사용자 모르게 에이전트가 작업하는 것은 막지만 신뢰할 수 없는 호출자는 막지 못합니다. 호출자를 신뢰할 수 없는 경우 HTTP 전송 방식을 [클라이언트 인증](#http-client-authentication)과 함께 사용하세요.

모드는 서버 전체에 적용됩니다. 도구별 재정의는 없습니다.

`v1.0`부터 [`run_select_query`](/mcp/run_select_query) 도구는 `full_access` 모드를 포함한 모든 모드에서 `INSERT`, `UPDATE`, `REPLACE`, `DELETE`, `EXEC` 문을 거부하며, 오류 메시지에 `run_mutation_query` 도구 또는 `run_lifecycle_operation` 도구가 표시됩니다. 또한 모든 도구는 `title` 필드와 4가지 MCP 동작 힌트(`readOnlyHint`, `destructiveHint`, `idempotentHint`, `openWorldHint`)를 명시적 부울 값으로 포함합니다. 이 힌트는 정책 게이트가 적용하는 것과 같은 분류에서 파생됩니다. `openWorldHint` 힌트는 레지스트리나 프로바이더 엔드포인트에 접근하는 `list_registry`, `pull_provider`, `run_select_query`, `run_mutation_query`, `run_lifecycle_operation` 도구에서는 `true`이고, 로컬 상태만 읽는 도구에서는 `false`입니다. 힌트는 클라이언트 UX를 위한 권고 사항이며, 적용은 정책 게이트가 담당합니다.

:::info[페이로드 게이트 제어]

`v0.12.742` 릴리스부터는 여러 문을 담은 페이로드가 모든 모드에서 가장 높은 권한의 문에 의해 게이트 제어됩니다. 따라서 `SELECT 1; DELETE ...` 페이로드는 `DELETE` 문으로 처리되며, 감사 레코드의 `query_class` 값은 `mutation_delete`입니다. `validate_select_query` 도구는 정확히 1개의 문만 받습니다.

:::

#### 문 분류 {#statement-classification}

게이트는 하위 쿼리, 중첩된 `EXEC`, 같은 문에서 정의된 공통 테이블 식을 따라가며 구문 분석된 문을 기준으로 SQL을 분류합니다. `v1.1.959`부터는 효과를 확정할 수 없는 문이 `unknown`으로 분류됩니다. 여기에는 프로바이더 없이 관계 이름을 지정하는 `SELECT` 문(`USE aws` 다음의 `ec2.instances`, 또는 같은 문의 CTE가 아닌 단순 이름), `WITH RECURSIVE` 쿼리, 구문 분석할 수 없는 `SELECT` 또는 `WITH` 문, 그리고 게이트가 인식하지 못하는 키워드로 시작하는 그 밖의 모든 문(`SET`과 `UNSET` 포함)이 해당됩니다. `read_only` 모드는 `unknown` 문을 거부하고, `safe` 모드와 `delete_safe` 모드는 승인을 요청하며, `full_access` 모드는 허용합니다. 일반적인 읽기에는 정규화된 `provider.service.resource` 이름을 사용하고, `SET`으로 시작하는 배치(예: 같은 호출에서 구성한 [프로바이더 세션](/getting-started/provider-sessions))는 `full_access` 모드가 아니면 승인이 필요하다는 점을 고려하세요.

[네이티브 IaC](/getting-started/native-iac) 문은 SQL 동사에 의해 게이트 제어됩니다. `INSERT INTO stackql_preview.iac.run`, `INSERT INTO stackql_preview.iac.plan`, `UPDATE stackql_preview.iac.recover`는 `mutation_create`이고, `DELETE FROM stackql_preview.iac.run`은 `mutation_delete`이며, `stackql_preview.iac.plan` 또는 `stackql_preview.iac.ledger`에 대한 `SELECT` 문은 읽기입니다. `v1.2.1028`부터는 열 목록에 `prune` 열이 포함된 `INSERT INTO stackql_preview.iac.run` 문이 `mutation_delete`로 분류됩니다. [정리를 포함한 수렴](/getting-started/native-iac#pruning-omitted-resources)은 리소스를 삭제하기 때문입니다. 클래스는 값이 아니라 열 목록에 따라 결정되므로 `prune` 값이 `0`이어도 같은 방식으로 분류됩니다. 정리가 필요하지 않으면 이 열을 생략하세요. `INSERT INTO stackql_preview.iac.plan` 문은 적용하는 변경 세트를 정리를 포함하여 미리 본 경우에도 `mutation_create`로 유지되므로, 정리를 포함한 미리 보기는 적용하기 전에 검토하세요.

[재귀 CTE](/language-spec/with#recursive-ctes)는 `v1.2.1028`부터 실행되지만 여전히 `unknown`으로 분류되므로, `read_only` 모드는 이를 거부하고 `safe` 모드와 `delete_safe` 모드는 승인을 요청합니다.

분류는 완전한 효과 분석이 아닙니다. 정규화된 이름이라도 게이트가 효과를 확인할 수 없는 뷰, 프로바이더 별칭 또는 세션 변수 대체로 확인될 수 있습니다. 따라서 클라우드 효과에 대한 보안 경계로 `read_only` 모드에만 의존하지 말고, 게시되는 도구와 프로바이더 자격 증명도 제한하세요.

#### 기본 모드 동작 변경 {#default-mode-behaviour-change}

이전 릴리스에서는 기본값이 "적용 안 함"인 단일 `read_only: true/false` 플래그로만 안전을 적용했습니다. 현재 기본값(`mode: safe`)에서는 별도 설정 없이도 변경 작업에 사용자 승인이 필요합니다. 엘리시테이션을 지원하는 클라이언트(Claude Desktop, Cursor, Continue 등)를 사용하는 운영자에게는 변경 작업마다 승인 요청이 1번 표시됩니다. 자동화나 번들로 제공되는 `stackql_mcp_client` 클라이언트(엘리시테이션 기능을 알리지 않음)를 사용하는 경우, 덜 제한적인 모드에 명시적으로 옵트인하세요. `INSERT`, `UPDATE`, `REPLACE`를 실행하려면 `mode: delete_safe`를, `DELETE`와 수명 주기 작업까지 실행하려면 `mode: full_access`를 사용합니다.

레거시 `read_only: true` JSON / YAML 키는 이전 버전과의 호환성을 위해 여전히 허용되며, `mode: read_only`와 동일하게 처리됩니다.

#### 예제 {#examples}

```bash
# Read-only: SELECTs proceed; mutations and lifecycle refused immediately.
stackql mcp \
  --mcp.server.type=http \
  --mcp.config '{"server": {"transport": "http", "address": "127.0.0.1:9912", "allow_unauthenticated": true, "mode": "read_only"}}'

# Delete-safe: INSERT/UPDATE/REPLACE proceed; DELETE and EXEC need approval.
stackql mcp \
  --mcp.server.type=http \
  --mcp.config '{"server": {"transport": "http", "address": "127.0.0.1:9912", "allow_unauthenticated": true, "mode": "delete_safe"}}'

# Full access: everything proceeds without prompting.  Use only with trusted
# clients and operators.
stackql mcp \
  --mcp.server.type=http \
  --mcp.config '{"server": {"transport": "http", "address": "127.0.0.1:9912", "allow_unauthenticated": true, "mode": "full_access"}}'
```

* * *

### 감사 로그 {#audit-log}

모든 도구 호출은 구성된 감사 싱크에 레코드 1개를 기록합니다. 기본적으로 JSONL로 기록하며, OpenTelemetry 로그 레코드로 기록할 수도 있습니다([로그 형식](#log-format) 참조). 감사는 **기본적으로 켜져 있습니다**. 감사는 "에이전트가 무엇을 했는가"에 답하며 "에이전트가 무엇을 보았는가"에는 답하지 않습니다. `SELECT` 문의 결과 행은 어느 형식에서도 의도적으로 기록하지 않습니다.

#### 기록되는 항목 {#what-gets-recorded}

| 필드 | 설명 |
|--|--|
|`timestamp`|호출 시작 시점의 실제 시각(RFC3339).|
|`tool`|도구 이름(예: `run_select_query`).|
|`mode`|호출 시점에 적용된 서버 모드.|
|`decision`|`allow` / `refuse_immediate` / `needs_approval_accepted` / `needs_approval_declined` / `needs_approval_cancelled` / `needs_approval_unavailable`.|
|`query_class`|`select` / `mutation_create` / `mutation_delete` / `lifecycle` / `unknown`. 여러 문을 담은 페이로드의 경우 가장 높은 권한을 가진 문의 클래스.|
|`sql`|쿼리 도구(`run_select_query`, `run_mutation_query`, `run_lifecycle_operation`, `validate_select_query`)의 SQL 문자열.|
|`args`|메타데이터 도구(`list_*`, `describe_method`)의 경우 계층 구조 필드, 쿼리 도구의 경우 SQL + `row_limit`. [`attach_policy_document`](/mcp/attach_policy_document) 도구의 경우 문서의 이름, 미디어 형식, 크기, 다이제스트만 포함되며 콘텐츠는 포함되지 않습니다.|
|`duration_ms`|게이트 + 핸들러의 실제 소요 시간.|
|`error`|도구에서 오류가 발생했거나 도구가 거부된 경우의 오류 메시지.|
|`task_id`, `task_status`|[태스크](#tasks)로 실행된 호출의 경우: 태스크 ID, 그리고 태스크 시작 시 기록되는 결정 레코드에는 `working`, 완료 시 기록되는 레코드에는 최종 상태.|

<br />

`SELECT` 문의 결과 행은 의도적으로 제외됩니다. 결과 행은 매우 클 수 있으며 민감한 데이터를 포함할 수 있습니다.

#### 파일 싱크 {#file-sink}

현재 제공되는 싱크는 `file` 싱크뿐입니다. 한 줄에 JSON 객체 1개를 기록하고, 각 레코드 후에 fsync를 수행하며, 크기 / 기간 / 백업 수 기준의 lumberjack 스타일 로테이션을 지원합니다.

```bash
stackql mcp \
  --mcp.server.type=http \
  --mcp.config '{
    "server": {
      "transport": "http",
      "address": "127.0.0.1:9912",
      "allow_unauthenticated": true,
      "audit": {
        "file": {
          "path": "/var/log/stackql-mcp.log",
          "max_size_mb": 100,
          "max_backups": 5,
          "max_age_days": 30
        }
      }
    }
  }'
```

위치를 지정하는 방법은 2가지입니다:

- `audit.file.path`: 전체 파일 경로(절대 경로 또는 cwd 기준 상대 경로).
- `audit.file.dir`: 디렉터리. 싱크가 그 안에서 `stackql_mcp_server_<RFC3339-utc-second>.log` 기본 이름을 선택합니다.

`mcp.config`에 둘 다 설정하지 않으면 MCP 서버는 `dir` 값을 cwd로 기본 설정하므로, 기존 운영자는 이전과 같은 동작을 보게 됩니다. 기반이 되는 범용 싱크 패키지 자체는 디렉터리를 암묵적으로 선택하지 않습니다. "로그가 어디에 기록되는가"는 항상 호출자가 결정합니다.

확인된 절대 경로는 시작 시 stderr에 `sink file: /path/to/file.log` 형식으로 기록됩니다.

#### 로그 형식 {#log-format}

감사 스트림에는 2가지 인코딩이 있으며, 둘 다 같은 파일 싱크에 기록됩니다:

```bash
stackql mcp --mcp.server.type=stdio --mcp.log.format=jsonl   # default, unchanged
stackql mcp --mcp.server.type=stdio --mcp.log.format=otel    # OTLP/JSON log records
```

이 플래그는 `mcp.config`의 `server.audit.format` 설정(`"audit": {"format": "otel"}`)을 재정의합니다. `jsonl` 형식은 위에서 설명한 레코드와 바이트 단위로 호환됩니다. `otel` 형식은 한 줄에 OTLP/JSON `LogsData` 객체 1개를 기록합니다. 이는 OpenTelemetry Collector의 `otlp_json_file` 리시버가 그대로 수집하는 형태이므로(otelcol-contrib 0.160.0에서 확인), 변환 프로세서 없이 모든 OTLP 파이프라인으로 스트림을 보낼 수 있습니다:

```yaml
receivers:
  otlp_json_file:
    include: [/var/log/stackql-mcp.log]
exporters:
  debug: {}
service:
  pipelines:
    logs:
      receivers: [otlp_json_file]
      exporters: [debug]
```

각 도구 호출은 로그 레코드 1개를 생성하며, 승인 게이트를 거친 호출은 엘리시테이션 결정에 대한 2번째 레코드를 생성합니다. 한 호출의 레코드는 `gen_ai.tool.call.id` 값과 트레이스 ID를 공유합니다. 호출자가 `params._meta`에 W3C `traceparent` 값을 제공하면 이를 따르고, 그렇지 않으면 MCP 세션마다 트레이스 ID를 1개 생성하여 에이전트 세션의 레코드를 서로 연관시킵니다.

내보내는 속성 집합은 버전이 지정된 인터페이스입니다. 계측 범위는 `github.com/stackql/stackql/pkg/mcp_server/audit`(버전 `1.0.0`)이며, `schemaUrl` 값은 안정적인 규칙을 `https://opentelemetry.io/schemas/1.44.0`으로 고정합니다. `gen_ai.*` 속성과 `mcp.*` 속성은 [GenAI](https://github.com/open-telemetry/semantic-conventions-genai/blob/main/docs/gen-ai/gen-ai-spans.md#execute-tool-span) 및 [MCP](https://github.com/open-telemetry/semantic-conventions-genai/blob/main/docs/gen-ai/mcp.md) 시맨틱 규칙을 따르며, 이 규칙은 Development 상태입니다. 속성 집합이 변경되면 범위 버전이 올라갑니다.

| 속성 | 레코드 | 값 |
|--|--|--|
|`service.name`, `service.version`|리소스|`stackql`, StackQL 버전|
|`gen_ai.operation.name`|도구 호출|`execute_tool`|
|`mcp.method.name`|둘 다|도구 호출 레코드에서는 `tools/call`, 결정 레코드에서는 `elicitation/create`|
|`gen_ai.tool.name`|둘 다|도구 이름|
|`gen_ai.tool.call.id`|둘 다|호출마다 생성되며 두 레코드가 공유|
|`mcp.protocol.version`|둘 다|협상된 리비전|
|`mcp.session.id`|둘 다|세션 ID(세션 없는 HTTP 요청에서는 없음)|
|`stackql.mode`|둘 다|서버 모드|
|`stackql.decision`|둘 다|위 표의 `decision` 값|
|`stackql.query`|도구 호출|쿼리 도구의 경우 원본 그대로의 SQL|
|`stackql.query_class`|도구 호출|`query_class` 값|
|`stackql.provider`|도구 호출|메타데이터 도구의 경우 프로바이더|
|`stackql.query.source`|도구 호출|제공된 경우 Query Library 항목 ID|
|`stackql.duration_ms`|도구 호출|실제 소요 시간|
|`stackql.rows_returned`|도구 호출|행을 반환하는 도구의 경우 행 수|
|`error.type`, `error.message`|도구 호출|실패 시: 거부 결정, 또는 게이트를 통과한 후에는 `tool_error`|

<br />

본문은 `execute_tool <tool>` / `elicitation <tool>`이고, 심각도는 `INFO`이며 호출이 실패하거나 거부된 경우 `ERROR`입니다. 비공개 처리 계약은 두 형식에서 동일합니다. 결과 값은 직렬화되지 않으며, 결과를 생성한 문만 기록됩니다.

#### 실패 모드 {#failure-modes}

싱크가 오류를 반환하면 응답 동작은 `audit.failure_mode` 설정에 따라 달라집니다.

| failure_mode | 효과 |
|--|--|
|`strict`(기본값)|기본 도구가 성공한 경우에도 도구 호출은 감사 오류를 클라이언트에 반환합니다. 의도된 동작입니다: 탐지되지 않은 `DELETE` 작업보다 모호한 클라이언트 응답이 낫습니다.|
|`strict_mutations`|`SELECT` / 메타데이터 읽기는 stderr에 메모를 남기고 진행하며, 변경 작업과 수명 주기 작업은 감사 오류를 표시합니다.|
|`best_effort`|항상 stderr에 로그를 기록하고 진행합니다.|

#### 순서 {#sequencing}

감사 기록은 도구가 실행된(또는 게이트에서 차단된) **후**, 그리고 응답이 클라이언트에 반환되기 **전**에 수행됩니다. strict 모드에서 성공한 DELETE 작업의 감사 기록이 실패하면 행은 삭제되었지만 클라이언트는 오류를 받습니다. 이는 의도된 설계로, 감사되지 않은 변경 작업이 없도록 하기 위한 것입니다.

#### 감사 비활성화 {#disabling-audit}

감사 기능이 없던 `v0.10.474` 이전 릴리스처럼 감사를 완전히 끄는 방법:

```bash
stackql mcp \
  --mcp.server.type=http \
  --mcp.config '{"server": {"transport": "http", "address": "127.0.0.1:9912", "allow_unauthenticated": true, "audit": {"disabled": true}}}'
```

* * *

### 사용 가능한 MCP 도구 {#available-mcp-tools}

MCP 서버로 실행할 때 StackQL은 구성된 `enabled_tools` 허용 목록에 따라 다음 도구를 노출합니다. 각 도구는 렌더링된 텍스트 뷰(LLM용)와 형식화된 구조적 페이로드(프로그래밍 방식 클라이언트용)를 모두 반환합니다. 기본 텍스트 렌더링은 균일한 여러 행 결과에는 Markdown 표이고, 희소하거나 단일 레코드인 결과에는 Markdown KV 블록입니다. 인수가 있는 도구는 선택적 `format` 인수(`markdown` 또는 `json`)로 렌더링을 재정의할 수 있으며, 지정하지 않으면 서버의 렌더링 설정이 사용됩니다. 아래 입력 열에는 작업별 인수가 나열되며, `?`는 선택적 입력을 나타냅니다.

도구 이름을 클릭하면 입력, 게이트 제어 동작, 예제 프롬프트를 포함한 전체 참조 페이지를 볼 수 있습니다.

| 도구 | 렌더러 | 설명 | 입력 |
|--|--|--|--|
|[`server_info`](/mcp/server_info)|KV|서버 ID 및 런타임: stackql 버전, 기반 SQL 엔진, 프로바이더 레지스트리 위치, 모드, 읽기 전용 플래그. 필요할 때 호출하세요. 예를 들어 거부되었거나 게이트 제어 대상인 작업을 진단하거나 버전별 동작을 확인할 때 호출합니다.|없음|
|[`list_providers`](/mcp/list_providers)|테이블|로컬 캐시로 이미 가져온 프로바이더(계층 구조의 최상위).|없음|
|[`list_services`](/mcp/list_services)|테이블|프로바이더 아래의 서비스.|`provider`|
|[`list_resources`](/mcp/list_resources)|테이블|`provider`.`service` 아래의 리소스.|`provider`, `service`|
|[`list_methods`](/mcp/list_methods)|테이블|리소스의 액세스 메서드(HTTP 작업)와 각 메서드에 매핑되는 SQL 동사 및 필수 매개 변수. 쿼리를 작성하기 전에 호출하세요. 필수 `WHERE` 매개 변수는 여기서 추론합니다.|`provider`, `service`, `resource`|
|[`describe_method`](/mcp/describe_method)|KV|하나의 메서드에 대한 형식이 지정된 I/O 계약: 필수 입력과 선택적 입력, `SELECT` 문이 참조할 수 있는 출력 필드. 중첩 스키마는 기본적으로 한 수준만 확장되며, `depth`와 `path`로 더 깊이 살펴볼 수 있습니다.|`provider`, `service`, `resource`, `method`, `depth?`, `path?`, `descriptions?`, `param_type?`, `include_global?`|
|[`query_library_search`](/mcp/query_library_search)|테이블|자연어 의도로 엄선된 쿼리 템플릿을 찾습니다. 읽기 전용이며, 변경 작업 항목은 옵트인이 필요하고 `read_only` 모드에서는 제외됩니다.|`intent`, `provider?`, `service?`, `tags?`, `include_mutations?`, `limit?`|
|[`query_library_get`](/mcp/query_library_get)|KV|템플릿과 해당 매개 변수 선언을 조회합니다. `params` 인수가 비어 있지 않으면 실행하지 않고 값의 유효성을 검사한 후 렌더링된 SQL과 `next_tool` 값을 반환합니다.|`id`, `params?`|
|[`validate_select_query`](/mcp/validate_select_query)|KV|단일 `SELECT` 문을 실행하지 않고 구문 분석하고 실행 계획을 수립합니다. `{valid, errors}`를 반환합니다. `SELECT` 문만 지원하며 정확히 1개의 문이어야 합니다.|`sql`|
|[`run_select_query`](/mcp/run_select_query)|테이블|`SELECT` 문을 실행합니다. `{rows}`를 반환하며, 엔진이 프로바이더 404 같은 문별 메시지를 보고한 경우 `{messages}`도 반환합니다. 읽기만 수행합니다.|`sql`, `row_limit?`|
|[`run_mutation_query`](/mcp/run_mutation_query)|KV|프로바이더에 대해 `INSERT`/`UPDATE`/`REPLACE`/`DELETE` 문을 실행합니다. **실제 부작용이 있습니다.** `{messages, timestamp}`를 반환하며, 문이 결과를 반환하는 경우(예: `RETURNING` 사용) `rows`도 반환합니다. 서버 [모드](#server-modes)에 의해 게이트 제어됩니다.|`sql`|
|[`run_lifecycle_operation`](/mcp/run_lifecycle_operation)|KV|stackql `EXEC` 수명 주기 작업을 실행합니다. `{messages, timestamp}`를 반환하며, 문이 결과를 반환하는 경우 `rows`도 반환합니다. 서버 [모드](#server-modes)에 의해 게이트 제어됩니다.|`sql`|
|[`list_registry`](/mcp/list_registry)|테이블|구성된 레지스트리에서 사용할 수 있는 프로바이더(및 해당 버전). 이미 가져온 프로바이더만 나열하는 `list_providers` 도구와 다릅니다.|`provider?`|
|[`pull_provider`](/mcp/pull_provider)|KV|레지스트리에서 단일 프로바이더를 로컬 캐시에 설치합니다. 로컬 캐시 상태에만 영향을 주며, 클라우드 컨트롤 플레인이나 데이터 플레인에는 영향이 없습니다.|`provider`, `version?`|
|[`reload_credentials`](/mcp/reload_credentials)|테이블|`--env.file` 파일에서 자격 증명을 프로세스 환경으로 다시 로드하고 프로바이더별 확인 상태(`ok`, `unresolved`, `not_checked`)를 보고합니다. 시크릿 값은 반환하지 않습니다. 모든 모드에서 허용됩니다.|`provider?`|
|[`attach_policy_document`](/mcp/attach_policy_document)|텍스트 + 리소스 링크|[파일 확장](#file-uploads)이 활성화된 경우에만 게시됩니다. 정책 또는 규정 준수 문서 하나를 인라인으로 받아 리소스 `stackql://policies/<id>`로 노출합니다. 서버 메모리에만 보관합니다. 모든 모드에서 허용됩니다.|`document`, `label?`|

SQL을 처음부터 작성하기 전에 `query_library_search` 도구를 먼저 확인하고, `query_library_get` 도구로 일치하는 템플릿을 검사하고 렌더링하세요. 쿼리 도구는 출처 표시만을 위해 라이브러리 항목 ID를 담은 선택적 `source` 인수도 받습니다. 실행은 여전히 일반 서버 모드와 승인 정책을 따릅니다.

:::note

`describe_resource` 도구는 StackQL `v0.12.732`에서 사용 중지되었습니다. 이 도구를 호출하던 MCP 클라이언트, 프롬프트 또는 에이전트 지침은 대신 [`list_methods`](/mcp/list_methods) 도구를 호출한 다음 `describe_method` 도구를 호출해야 합니다. 각 액세스 메서드는 고유한 형태를 반환하므로 리소스에는 단일 필드 목록이 없습니다. 열 이름은 쿼리가 라우팅되는 메서드에 대한 [`describe_method`](/mcp/describe_method) 도구에서 가져옵니다. SQL [`DESCRIBE`](/language-spec/describe) 문은 변경되지 않았습니다.

:::

### 사용 가능한 MCP 프롬프트 {#available-mcp-prompts}

구성된 `enabled_prompts` 허용 목록에 따라 프롬프트 7개가 게시됩니다. 각 프롬프트는 에이전트가 StackQL MCP 도구로 실행하는 안내형 워크플로이며, 어느 프롬프트도 클라우드 리소스를 변경하지 않습니다.

| 프롬프트 | 설명 |
|--|--|
|`getting_started`|신규 사용자를 위한 StackQL 및 StackQL MCP 서버의 대화형 안내 투어입니다. 개념, 프로바이더 탐색, 첫 쿼리, 다음에 살펴볼 내용을 다룹니다.|
|`cloud_audit`|여러 클라우드(AWS, Google Cloud, Azure, Entra ID)에 걸친 보안 및 FinOps 감사입니다. 발견 사항 보고서를 반환합니다.|
|`cost_cleanup`|유휴 리소스와 분리된 리소스를 찾고, 월별 절감액을 추정하고, 안전하게 삭제할 수 있는 리소스의 우선순위 목록을 반환하는 FinOps 정리 작업입니다.|
|`drift_report`|선언된 코드형 인프라(Terraform 상태나 계획, 또는 붙여 넣은 인벤토리)를 실제 클라우드 리소스와 비교하는 드리프트 보고서입니다. 드리프트 표를 반환합니다.|
|`iam_access_review`|AWS IAM, Entra ID, Okta, GitHub 전반의 ID 및 액세스 검토입니다. 감사자에게 바로 제출할 수 있는 액세스 검토(SOC 2 또는 ISO 형식)를 반환합니다.|
|`public_exposure_scan`|인터넷에서 연결할 수 있는 리소스(공용 스토리지, 열린 보안 그룹, 공용 IP 주소, 공용 데이터베이스 엔드포인트, 노출된 Kubernetes 서비스)를 찾는 검사입니다. 우선순위가 지정된 노출 표를 반환합니다.|
|`create_deploy_stack`|실시간으로 테스트한 쿼리를 사용하여 `stackql-deploy` 스택(매니페스트와 `.iql` 리소스 파일)을 생성하는 과정을 사용자에게 안내합니다. 변경 작업은 `stackql-deploy`용으로 렌더링될 뿐 실행되지 않습니다.|

### 사용 가능한 MCP 리소스 {#available-mcp-resources}

구성된 `enabled_resources` 허용 목록에 따라 참조 문서 4개가 `resources/list` 및 `resources/read`를 통해 제공됩니다.

| 리소스 | URI | 설명 |
|--|--|--|
|`stackql_scope_discovery`|`stackql://docs/scope_discovery`|클라우드별로 감사 스윕의 범위(리전, 프로젝트, 구독)를 탐색하는 방법과 테스트된 쿼리가 있는 Query Library 항목을 설명합니다.|
|`stackql_server_instructions`|`stackql://docs/instructions`|`initialize` 페이로드와 동일한 서버 지침으로, 해당 지침을 모델에 전달하지 않는 클라이언트를 위한 것입니다.|
|`stackql_audit_rubric`|`stackql://docs/audit_rubric`|감사 프롬프트가 공유하는 심각도, 드리프트, 삭제 신뢰도 정의로, 각 보고서를 서로 비교할 수 있게 합니다.|
|`stackql_deploy_stack_authoring`|`stackql://docs/deploy_stack_authoring`|`create_deploy_stack` 프롬프트에서 사용하는, `stackql-deploy` 스택을 작성하는 방법입니다.|

<br/>

[파일 확장](#file-uploads)을 활성화하면 `attach_policy_document` 도구로 첨부한 문서도 `stackql://policies/<id>`로 읽을 수 있으며, [스킬 확장](#skills)을 활성화하면 `skill://{+path}` 리소스 템플릿을 통해 스킬 파일을 읽을 수 있습니다.

* * *

### MCP 확장 {#mcp-extensions}

:::note

MCP 확장은 StackQL `v1.1.975` 이상에서 사용할 수 있습니다.

:::

서버는 MCP 확장 3개를 구현합니다. 각 확장은 기본적으로 꺼져 있으며 `--mcp.config`의 `server.extensions` 블록에서 활성화합니다. 3개가 모두 꺼져 있으면 알리는 기능, 도구, 프롬프트, 리소스 목록, 모든 결과가 이 블록이 없을 때와 같으므로 확장을 지원하지 않는 클라이언트는 영향을 받지 않습니다.

```json
{"server": {"extensions": {
  "skills": {"enabled": false, "enabled_skills": []},
  "tasks":  {"enabled": false, "timeout": "30m", "retention": "1h", "poll_interval": "5s"},
  "files":  {"enabled": false, "max_inline_bytes": 1048576}
}}}
```

| 키 | 기본값 | 설명 |
|--|--|--|
|`skills.enabled`|`false`|스킬 확장을 통해 내장된 스킬을 제공합니다.|
|`skills.enabled_skills`|모두|스킬 이름의 허용 목록으로, `enabled_prompts`와 같은 방식입니다.|
|`tasks.enabled`|`false`|확장을 선언한 클라이언트에 대해 `run_mutation_query` 도구의 오래 걸리는 네이티브 IaC 호출을 태스크로 실행합니다.|
|`tasks.timeout`|`30m`|태스크 하나의 백엔드 작업에 허용되는 실제 시간입니다. 태스크에는 `server.request_timeout` 대신 이 값이 적용됩니다.|
|`tasks.retention`|`1h`|완료된 태스크를 읽을 수 있는 기간입니다.|
|`tasks.poll_interval`|`5s`|알리는 폴링 간격입니다.|
|`files.enabled`|`false`|인라인 파일 전송 기능을 알리고 `attach_policy_document` 도구를 게시합니다.|
|`files.max_inline_bytes`|`1048576`|허용되는 최대 파일 크기(바이트)입니다. 최대 2MiB이며, 이를 통해 인코딩된 파일이 4MiB HTTP 요청 제한 안에 들어갑니다.|

<br/>

활성화된 확장은 `server/discover` 및 `initialize` 결과의 `capabilities.extensions` 아래에 알려집니다. 클라이언트는 지원하는 확장을 클라이언트 기능에서 선언합니다(`2026-07-28`에서는 요청별로, 이전 리비전에서는 `initialize`에서). 서버는 각 확장의 초기 리비전을 구현하므로, `revision` 필드가 포함된 클라이언트 선언은 선언되지 않은 것으로 처리됩니다. `stdio`는 모든 프로토콜 리비전을 제공합니다. Streamable HTTP에서는 `2026-07-28` 클라이언트에 `"stateless": true` 설정으로 제공하세요. 상태 저장 서버는 이러한 클라이언트를 `2025-11-25`로 낮춰 협상하며, 이 리비전에서는 `initialize`에서 확장을 선언한 클라이언트만 확장을 사용하기 때문입니다.

#### 스킬 {#skills}

스킬 확장(`io.modelcontextprotocol/skills`)은 바이너리에 내장된 스킬 2개를 제공합니다. 실시간으로 테스트한 쿼리로 [stackql-deploy](https://stackql-deploy.io/) 스택을 작성하기 위한 `stackql-deploy` 스킬과, [네이티브 IaC](/getting-started/native-iac) SQL 문을 위한 `stackql-iac` 스킬입니다.

```bash
stackql mcp --mcp.server.type=stdio \
  --mcp.config '{"server": {"transport": "stdio", "extensions": {"skills": {"enabled": true}}}}'
```

- `skills/list` 요청은 활성화된 각 스킬을 하나의 완전한 항목으로 반환합니다. 항목에는 URI(`skill://<name>/SKILL.md`), YAML 프런트 매터, 파일 매니페스트가 포함되며, 매니페스트의 각 파일에는 제공되는 바이트의 `sha256:` 다이제스트와 크기가 있습니다.
- `skills/get` 요청은 `{"uri": ...}` 인수를 받아 해당 스킬의 항목을 반환합니다. 알 수 없는 URI는 오류 `-32602`가 됩니다.
- 스킬 파일은 리소스 템플릿 `skill://{+path}`를 통해 `resources/read`로 읽으므로 `resources/list`는 변경되지 않습니다.

Claude Code는 버전 2.1.331부터 프로토콜 리비전 `2026-07-28`에서 MCP 서버의 스킬을 로드합니다.

#### 태스크 {#tasks}

오래 걸리는 IaC 수렴은 태스크를 사용하지 않으면 `server.request_timeout`에 의해 중단됩니다. 태스크 확장(`io.modelcontextprotocol/tasks`)을 활성화하면, 요청이 확장을 선언하고 도구가 `run_mutation_query`이며 SQL이 `stackql_preview.iac.run`에 대한 단일 `INSERT` 또는 `DELETE` 문이거나 `stackql_preview.iac.plan`에 대한 `INSERT` 문인 경우에만 `tools/call`이 태스크가 됩니다. 그 밖의 모든 호출은 동기적으로 유지됩니다.

```bash
stackql mcp --mcp.server.type=stdio --preview '{"unstable":true}' \
  --mcp.config '{"server": {"transport": "stdio", "mode": "safe", "extensions": {"tasks": {"enabled": true, "timeout": "45m"}}}}'
```

- 승인 왕복을 포함한 모드 게이트가 먼저 완료되며, 실행이 허가된 호출만 태스크가 됩니다.
- 호출은 태스크(`resultType: "task"`, `taskId`, `status: "working"`, 폴링 간격, 시간 제한과 보존 기간을 더한 수명)를 반환합니다. 작업은 동기 호출과 같은 동시성 슬롯을 통해 백그라운드에서 실행되며, `server.request_timeout` 대신 `tasks.timeout`이 적용됩니다.
- `tasks/get` 요청은 태스크를 반환합니다. `completed` 태스크에는 프로바이더나 SQL에서 발생한 도구 오류를 포함하여 동기 호출이 반환했을 결과와 같은 결과가 담깁니다. 태스크는 프로토콜 오류, 내부 오류 또는 엄격한 [실패 모드](#failure-modes)에서의 감사 기록 실패가 발생한 경우에만 `failed`가 됩니다.
- `tasks/cancel` 요청은 수신 확인되고 기록되지만 실행을 중단하지는 않습니다. 수렴을 중간에 멈추면 배포가 일부만 완료된 상태로 남을 수 있기 때문입니다. `tasks/update` 요청은 알려진 태스크에 대해 수신 확인을 반환합니다. `tasks/list`, `tasks/result`, 태스크 알림은 구현되어 있지 않습니다.
- 태스크는 해당 태스크를 생성한 호출자(OAuth 주체, Bearer 토큰 클라이언트 또는 `stdio` 프로세스)에 속합니다. 다른 호출자의 태스크나 알 수 없거나 만료된 태스크에 대한 요청은 오류 `-32602`가 됩니다.
- 태스크는 메모리에 보관됩니다. 재시작 후에는 유지되지 않으며 HTTP 인스턴스 간에 공유되지 않으므로, 여러 인스턴스로 구성된 HTTP 배포에서는 태스크를 지원하지 않습니다.

Claude Code는 CLI 버전 2.1.304부터 기본 대화에서 MCP 태스크를 실행합니다.

#### 파일 업로드 {#file-uploads}

파일 확장(`io.modelcontextprotocol/files`)은 인라인 전송에 대해서만 구현됩니다. 이 확장은 `maxInlineBytes` 값과 함께 업로드 대상 없이 알려지므로, 클라이언트는 파일을 base64로 인코딩하여 도구 호출 안에 담아 보냅니다. 이 확장을 활성화하면 [`attach_policy_document`](/mcp/attach_policy_document) 도구 하나가 추가로 게시됩니다. 이 도구는 정책 또는 규정 준수 문서(UTF-8 텍스트 형식의 OPA/Rego 정책, 통제 세트 또는 기타 GRC 문서)를 서버 메모리에 저장하고 `stackql://policies/<id>`로 노출합니다.

```bash
stackql mcp --mcp.server.type=stdio \
  --mcp.config '{"server": {"transport": "stdio", "extensions": {"files": {"enabled": true}}}}'
```

Claude는 승인된 스토리지 호스트가 있으며 Connector Directory에 등재된 커넥터에 대해서만 파일을 전송하므로, 로컬에서 실행하는 StackQL 서버는 아직 Claude로부터 파일을 받지 않습니다.

* * *

### 플래그 {#flags}

| 플래그 | 설명 |
|--|--|
|`--mcp.server.type`|MCP 서버 유형: `http`, `stdio` 또는 `reverse_proxy`(후자는 `stackql srv` 명령과 함께 사용).|
|`--mcp.config`|MCP 서버의 JSON 구성 객체입니다. YAML도 허용됩니다.|
|`--mcp.log.format`|감사 로그 인코딩: `jsonl`(기본값) 또는 `otel`(OpenTelemetry OTLP/JSON 로그 레코드). `server.audit.format` 설정을 재정의합니다. [로그 형식](#log-format)을 참조하세요.|
|`--mcp.protocol.version`|알리는 최신 프로토콜 리비전: `auto`(기본값), `2026-07-28` 또는 `2025-11-25` 같은 이전 리비전. [리비전 고정](#pinning-the-revision)을 참조하세요.|
|`--env.file`|시작 시 로드되고 `reload_credentials` 도구가 요청 시 다시 로드하는 자격 증명 파일(dotenv, 또는 파일 접미사에 따라 TOML, YAML, JSON)입니다. [자격 증명 로드 및 다시 로드](#credential-resourcing---envfile--reload_credentials)를 참조하세요.|
|`--pgsrv.port`|PostgreSQL 와이어 프로토콜 서버의 TCP 포트(`stackql srv` 명령과 함께 사용).|
|`-h`, `--help`|도움말 정보를 출력합니다.|
|`-v`, `--verbose`|추가 출력이 포함된 자세한 정보 표시 모드로 실행합니다.|

&nbsp;
&nbsp;
> 추가 옵션은 [전역 플래그](/command-line-usage/global-flags)를 참조하세요

:::info

MCP 서버를 시작하기 전에 프로바이더 인증에 필요한 환경 변수를 설정하거나, [`--env.file`](#credential-resourcing---envfile--reload_credentials) 플래그로 자격 증명 파일을 지정하세요. 자세한 내용은 [프로바이더 사용](/getting-started/using-a-provider)을 참조하세요.

:::

* * *

### 예제 {#examples-1}

#### 기본 독립 실행형 MCP 서버 {#basic-standalone-mcp-server}

프로바이더 인증과 클라이언트용 Bearer 토큰을 사용하여 독립 실행형 MCP 서버를 시작합니다:

```bash
export GOOGLE_CREDENTIALS=$(cat /path/to/google-credentials.json)
export STACKQL_MCP_TOKEN="$(openssl rand -hex 32)"

stackql mcp \
  --mcp.server.type=http \
  --mcp.config '{"server": {"transport": "http", "address": "127.0.0.1:9912", "auth_token_env_var": "STACKQL_MCP_TOKEN"}}' \
  --registry='{"url": "https://registry.stackql.app/providers"}' \
  --auth='{"google": {"type": "service_account", "credentialsfilepath": "/path/to/google-credentials.json"}}'
```

#### PostgreSQL 서버와 함께 실행하는 MCP 서버(인메모리) {#mcp-server-with-postgresql-server-in-memory}

이중 프로토콜 액세스를 위해 MCP 서버와 PostgreSQL 서버를 모두 실행합니다:

```bash
export GOOGLE_CREDENTIALS=$(cat /path/to/google-credentials.json)

stackql srv \
  --mcp.server.type=http \
  --mcp.config '{"server": {"transport": "http", "address": "127.0.0.1:9912", "allow_unauthenticated": true}}' \
  --pgsrv.port 5665 \
  --registry='{"url": "https://registry.stackql.app/providers"}' \
  --auth='{"google": {"type": "service_account", "credentialsfilepath": "/path/to/google-credentials.json"}}'
```

#### 지정된 경로에 감사 로그를 기록하는 읽기 전용 인벤토리 서버 {#read-only-inventory-server-with-audit-to-a-known-path}

변경 작업을 절대 수행하지 않아야 하는 인벤토리 스캔 에이전트에 유용합니다:

```bash
stackql mcp \
  --mcp.server.type=http \
  --mcp.config '{
    "server": {
      "transport": "http",
      "address": "127.0.0.1:9912",
      "allow_unauthenticated": true,
      "mode": "read_only",
      "audit": {"file": {"path": "/var/log/stackql-mcp-audit.log"}}
    }
  }' \
  --registry='{"url": "https://registry.stackql.app/providers"}' \
  --auth='{"google": {"type": "service_account", "credentialsfilepath": "/path/to/google-credentials.json"}}'
```

#### 전체 액세스 자동화 서버 {#full-access-automation-server}

변경 작업이 필요하고 엘리시테이션 요청에 응답할 수 없는 신뢰할 수 있는 자동화 파이프라인용입니다. 파이프라인은 `STACKQL_MCP_TOKEN` 환경 변수에 저장된 Bearer 토큰을 제시합니다:

```bash
stackql mcp \
  --mcp.server.type=http \
  --mcp.config '{
    "server": {
      "transport": "http",
      "address": "127.0.0.1:9912",
      "auth_token_env_var": "STACKQL_MCP_TOKEN",
      "mode": "full_access"
    }
  }' \
  --registry='{"url": "https://registry.stackql.app/providers"}' \
  --auth='{"google": {"type": "service_account", "credentialsfilepath": "/path/to/google-credentials.json"}}'
```

#### TLS를 사용하는 보안 MCP 서버 {#secure-mcp-server-with-tls}

역방향 프록시 모드에서 TLS 암호화를 사용하는 MCP 서버를 시작합니다:

먼저 TLS 인증서를 생성합니다(개발용 자체 서명 인증서):

```bash
openssl req -x509 -newkey rsa:4096 -keyout server_key.pem -out server_cert.pem -days 365 -nodes
```

그런 다음 서버를 시작합니다:

```bash
export STACKQL_MCP_TOKEN="$(openssl rand -hex 32)"

stackql srv \
  --mcp.server.type=reverse_proxy \
  --mcp.config '{
    "server": {
      "tls_cert_file": "server_cert.pem",
      "tls_key_file": "server_key.pem",
      "transport": "http",
      "address": "127.0.0.1:9004",
      "auth_token_env_var": "STACKQL_MCP_TOKEN"
    },
    "backend": {
      "dsn": "postgres://stackql:stackql@127.0.0.1:5446?default_query_exec_mode=simple_protocol"
    }
  }' \
  --pgsrv.port 5446 \
  --registry='{"url": "https://registry.stackql.app/providers"}' \
  --auth='{"google": {"type": "service_account", "credentialsfilepath": "/path/to/google-credentials.json"}}'
```

* * *

### MCP 서버 테스트 {#testing-your-mcp-server}

리포지토리에는 스크립팅 및 회귀 테스트용 개발 MCP 클라이언트(`stackql_mcp_client`)가 포함되어 있습니다. 다음 명령으로 빌드합니다:

```bash
python cicd/python/build.py --build-mcp-client
```

이 명령은 `./build/stackql_mcp_client` 파일을 생성합니다.

`stackql_mcp_client` 클라이언트는 `Authorization` 헤더를 보내지 않으므로, 대상 서버는 `"allow_unauthenticated": true` 값을 설정해야 합니다(위 예제와 같이). 토큰으로 보호되는 서버는 이 클라이언트에 `401`로 응답합니다. 또한 이 클라이언트는 MCP 엘리시테이션 기능을 알리지 **않습니다**. 비대화형 스크립팅용입니다. `safe` 서버에서는 변경 작업과 수명 주기 작업을 호출할 때 "client does not support elicitation" 거부를 받고, `delete_safe` 서버에서는 `DELETE` 및 `EXEC` 호출에서 이 거부를 받습니다. 엘리시테이션 요청을 사용한 대화형 테스트에는 편집기에 내장된 MCP 클라이언트(Claude Desktop, Cursor, Continue)를 사용하세요.

```bash
# List all available tools
./build/stackql_mcp_client exec \
  --client-type=http \
  --url=http://127.0.0.1:9912

# Server identity, mode and registry
./build/stackql_mcp_client exec \
  --client-type=http \
  --url=http://127.0.0.1:9912 \
  --exec.action server_info

# Re-source the --env.file credentials file and report per-provider
# credential status - a good first diagnostic when queries fail on auth
./build/stackql_mcp_client exec \
  --client-type=http \
  --url=http://127.0.0.1:9912 \
  --exec.action reload_credentials

# List providers already pulled into the local cache
./build/stackql_mcp_client exec \
  --client-type=http \
  --url=http://127.0.0.1:9912 \
  --exec.action list_providers

# List providers (and versions) available in the registry
./build/stackql_mcp_client exec \
  --client-type=http \
  --url=http://127.0.0.1:9912 \
  --exec.action list_registry

# Install a provider from the registry into the local cache
./build/stackql_mcp_client exec \
  --client-type=http \
  --url=http://127.0.0.1:9912 \
  --exec.action pull_provider \
  --exec.args '{"provider": "kafka"}'

# List services for a provider
./build/stackql_mcp_client exec \
  --client-type=http \
  --url=http://127.0.0.1:9912 \
  --exec.action list_services \
  --exec.args '{"provider": "google"}'

# List access methods for a resource (this is how an agent finds required
# WHERE parameters before writing a query)
./build/stackql_mcp_client exec \
  --client-type=http \
  --url=http://127.0.0.1:9912 \
  --exec.action list_methods \
  --exec.args '{"provider": "google", "service": "compute", "resource": "networks"}'

# Validate a SELECT without executing
./build/stackql_mcp_client exec \
  --client-type=http \
  --url=http://127.0.0.1:9912 \
  --exec.action validate_select_query \
  --exec.args '{"sql": "select name from google.compute.networks where project = '"'"'my-project'"'"';"}'

# Execute a SELECT
./build/stackql_mcp_client exec \
  --client-type=http \
  --url=http://127.0.0.1:9912 \
  --exec.action run_select_query \
  --exec.args '{"sql": "select name from google.compute.networks where project = '"'"'my-project'"'"';"}'

# Mutation (a DELETE) - succeeds only against a full_access server:
# stackql_mcp_client does not support elicitation, so safe and delete_safe
# servers refuse it.
./build/stackql_mcp_client exec \
  --client-type=http \
  --url=http://127.0.0.1:9912 \
  --exec.action run_mutation_query \
  --exec.args '{"sql": "delete from google.compute.firewalls where project = '"'"'my-project'"'"' and firewall = '"'"'old-rule'"'"';"}'
```

#### 응답 예제 {#example-responses}

`server_info`(기본 모드 서버 대상, Windows에서 stdio로 실행하는 StackQL `v1.0.888`):

```json
{
  "version": "1.0.888",
  "commit": "f7b4116",
  "build_date": "2026-11-05T00:26:03Z",
  "platform": "Windows",
  "transport": "stdio",
  "sql_backend": "sqlite3",
  "provider_registry": "https://registry.stackql.app/providers",
  "mode": "safe",
  "is_read_only": false
}
```

`run_select_query`:

```json
{
  "rows": [
    {"name": "default"},
    {"name": "pathfinders-test-01"},
    {"name": "returning-test-03"}
  ]
}
```

`run_mutation_query`(`full_access` 서버 대상):

```json
{
  "messages": ["The operation was despatched successfully"],
  "timestamp": "2026-05-16T10:47:33+10:00 AEST"
}
```

같은 변경 작업에 대한 감사 로그 줄 예제:

```json
{"timestamp":"2026-05-16T00:47:33Z","tool":"run_mutation_query","mode":"full_access","decision":"allow","query_class":"mutation_delete","sql":"delete from google.compute.firewalls where project = 'my-project' and firewall = 'old-rule';","args":{"sql":"delete from google.compute.firewalls where project = 'my-project' and firewall = 'old-rule';","row_limit":0},"duration_ms":42}
```

* * *

### AI 어시스턴트와의 통합 {#integration-with-ai-assistants}

StackQL의 MCP 서버를 AI 어시스턴트와 통합하려면 어시스턴트 구성에 `stackql`을 MCP 서버로 등록하세요. 편집기에 내장된 대부분의 MCP 클라이언트는 `stdio` 전송 방식으로 서버를 실행합니다. 이러한 클라이언트에는 `--mcp.server.type=stdio` 플래그를 사용하세요. 그러면 어시스턴트가 프로세스를 직접 시작합니다. HTTP를 사용하는 독립 실행형 에이전트는 장기 실행 중인 `stackql mcp --mcp.server.type=http` 프로세스에 연결할 수 있습니다.

Anthropic Connector Directory 목록(권장 설치 방법), 다운로드 가능한 MCP Bundle(`.mcpb`), 수동 구성 등 Claude Desktop 관련 내용은 [Claude Desktop에서 StackQL 사용](/getting-started/claude-desktop)을 참조하세요.

:::note

구성 파일 위치는 운영 체제와 AI 어시스턴트에 따라 다릅니다. 올바른 경로와 형식은 AI 어시스턴트의 문서를 참조하세요.

:::

* * *

### 아키텍처 고려 사항 {#architecture-considerations}

배포 모드를 선택할 때 다음을 고려하세요:

1. **독립 실행형(`stackql mcp`)**: 가장 간단한 설정이며, 개발 환경과 `stdio` 전송 방식을 사용하는 편집기 내장 클라이언트에 적합합니다.
2. **인메모리 이중 서버(`mcp.server.type=http` 설정을 사용하는 `stackql srv`)**: 단일 프로세스가 MCP와 PostgreSQL 와이어 프로토콜을 모두 제공합니다. 최고의 성능을 제공하며 대부분의 프로덕션 배포에 적합합니다.
3. **역방향 프록시(`mcp.server.type=reverse_proxy` 설정을 사용하는 `stackql srv`)**:
   - 프로세스나 호스트 간 워크로드 분리 가능
   - 보안 MCP 엔드포인트를 위한 TLS 암호화 지원
   - MCP 인터페이스와 PostgreSQL 인터페이스의 독립적인 확장 가능
   - 엔터프라이즈 CA 통합을 위한 유연성 제공(참고: 엔터프라이즈 CA 지원은 실험적 기능입니다)

그리고 안전 측면에서는 별도로 다음을 고려하세요:

- 기본값인 `mode: safe`로 시작하세요. 엘리시테이션을 지원하는 클라이언트(Claude Desktop, Cursor, Continue)는 변경 작업 전에 사용자에게 확인을 요청합니다.
- 쓰기를 절대 수행하지 않아야 하는 인벤토리 또는 분석 에이전트에는 `mode: read_only`로 고정하세요.
- 생성/업데이트는 자유롭게 허용하되 파괴적 작업에는 사람이 개입하도록 하려면 `mode: delete_safe`로 고정하세요.
- `mode: full_access`는 신뢰할 수 있는 자동화 파이프라인에만 사용하고, 반드시 누군가가 검토하는 감사 로그와 함께 사용하세요.
- 다른 프로세스나 호스트가 접근할 수 있는 모든 HTTP 리스너에는 `server.auth_token_env_var` 필드 또는 `server.oauth` 필드를 설정하세요. `allow_unauthenticated` 설정은 로컬 개발용입니다. TLS만으로는 클라이언트를 인증하지 않습니다.
- `server.request_timeout` 값은 예상되는 가장 느린 호출보다 크게 설정하고, 오래 걸리는 네이티브 IaC 실행에는 [태스크](#tasks)를 활성화하세요.

:::caution

엔터프라이즈 인증 기관(CA)과 함께 TLS를 사용하는 경우 추가 구성이 필요할 수 있습니다. 이 기능은 실험적이며 사용하는 CA 구현에 따라 조정이 필요할 수 있습니다.

:::

* * *

### 추가 자료 {#further-reading}

- 패키지 개발자용 참조는 stackql 리포지토리의 [`pkg/mcp_server` README](https://github.com/stackql/stackql/blob/main/pkg/mcp_server/README.md)입니다.
- 기여자용 기술 문서는 stackql 리포지토리의 [`docs/mcp.md`](https://github.com/stackql/stackql/blob/main/docs/mcp.md)에 있으며, 모든 도구에 대한 응답 예제를 포함합니다.
