---
title: attach_policy_document
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - mcp
  - attach_policy_document
  - 파일 업로드
  - model context protocol
description: 정책 또는 규정 준수 문서 하나를 인라인으로 받아 읽기 전용 MCP 리소스로 노출하며, 파일 확장이 활성화된 경우에 게시되는 MCP 도구
image: "/img/stackql-featured-image.png"
---

OPA/Rego 정책, 규정 준수 통제 세트 또는 기타 GRC 문서와 같은 정책 또는 규정 준수 문서 하나를 텍스트로 받아 MCP 리소스 `stackql://policies/<id>`로 읽기 전용으로 노출합니다. 따라서 에이전트는 실제 인프라가 이 문서를 준수하는지 확인하는 동안 문서를 다시 읽을 수 있습니다. 문서는 서버 메모리에만 보관됩니다. StackQL `v1.1.975` 이상에서 사용할 수 있습니다.

이 도구는 서버가 [파일 확장](/command-line-usage/mcp#file-uploads)을 활성화한 상태(`server.extensions.files.enabled: true`)로 실행될 때만 게시됩니다.

참고 항목:
[[ MCP 개요 ]](/command-line-usage/mcp) [[ MCP 확장 ]](/command-line-usage/mcp#mcp-extensions) [[ `run_select_query` ]](/mcp/run_select_query)

* * *

## 입력 {#inputs}

| 인수 | 필수 | 설명 |
|--|--|--|
|`document`|예|바이트를 인라인으로 담은 MCP `FileInput` 형식의 파일입니다. `id`, `mimeType`, `size`는 필수이고, `data`는 콘텐츠를 base64로 인코딩하여 담으며(RFC 4648, 표준 알파벳, 패딩 포함), `name`과 `digest`(`{"algorithm": "sha-256", "value": "<base64url, unpadded>"}`)는 선택 사항입니다.|
|`label`|아니요|문서의 이름입니다.|

<br/>

허용되는 파일은 텍스트 미디어 형식(`text/*`, `application/json`, `application/yaml` 또는 콘텐츠로 판단하는 `application/octet-stream`)의 `.rego`, `.yaml`, `.yml`, `.json`, `.md`, `.txt`, `.csv` 파일입니다. 문서는 비어 있지 않은 UTF-8 텍스트여야 하며, 크기는 `server.extensions.files.max_inline_bytes`(기본값 1MiB, 최대 2MiB) 이하여야 합니다. `data` 누락, 잘못된 base64, 디코딩된 바이트와 일치하지 않는 `size`, 제한을 초과하는 파일, 잘못된 다이제스트, 바이너리 콘텐츠 또는 빈 파일은 도구 오류를 반환하며 아무것도 저장하지 않습니다.

* * *

## 출력 {#output}

| 렌더러 | 형태 |
|--|--|
| 텍스트 + 리소스 링크 | 한 줄 요약 및 `stackql://policies/<id>`를 가리키는 `resource_link`(`<id>`는 서버가 생성) |

<br/>

반환된 URI에 대해 `resources/read` 메서드를 호출하여 문서를 다시 읽습니다. 저장된 문서는 재시작 후 유지되지 않으며, 문서가 100개를 넘으면 가장 오래된 문서가 삭제됩니다.

* * *

## 게이트 제어 {#gating}

모든 서버 모드에서 허용됩니다. 이 도구는 클라우드 리소스에 접근하지 않고 서버 메모리에만 기록하므로 읽기처럼 분류됩니다. 감사 레코드에는 문서의 이름, 미디어 형식, 크기, 다이제스트가 보관되며, 콘텐츠는 보관되지 않습니다.
