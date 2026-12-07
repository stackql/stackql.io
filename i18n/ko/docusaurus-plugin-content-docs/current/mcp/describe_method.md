---
title: describe_method
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - mcp
  - describe_method
  - model context protocol
description: 중첩 스키마를 깊이 또는 경로별로 확장하여 StackQL 액세스 메서드 하나의 형식이 지정된 I/O 계약을 반환하는 MCP 도구
image: "/img/stackql-featured-image.png"
---

단일 액세스 메서드의 형식이 지정된 I/O 계약, 즉 요청 본문 필드를 포함한 입력과 각 행의 응답 필드를 반환합니다. 에이전트는 이 도구에서 열 이름을 얻습니다. 각 행에는 `param_type` 값이 있으며, 이 값은 `input_required`(필수이며 정확히 일치해야 하는 `WHERE` 조건자), `input_optional` 또는 `output`(`SELECT` 문이나 `RETURNING` 절에서 참조할 수 있는 필드) 중 하나입니다. 각 메서드는 고유한 형태를 반환하므로 리소스에는 단일 필드 목록이 없습니다. 따라서 [`list_methods`](/mcp/list_methods) 도구에서 선택한 메서드에 대해 첫 번째 쿼리를 실행하기 전에 이 도구를 호출하세요.

`v1.1.959`부터 결과는 기본적으로 얕은 형태입니다. 중첩된 객체와 배열은 한 수준만 확장되며, 스키마가 이어지는 위치에는 하위 항목 수와 잘림 표시가 포함되고, 설명은 생략됩니다. 중첩 필드를 자세히 살펴보려면 `depth` 및 `path` 인수를 사용하고, 필드 설명을 포함하려면 `descriptions` 인수를 사용하세요. 탐색은 검증된 프로바이더 문서를 읽으며 프로바이더 API를 호출하지 않습니다. 이전 릴리스에서는 이 도구가 항상 확장된 전체 계약을 반환했습니다.

참고 항목:
[[ MCP 개요 ]](/command-line-usage/mcp) [[ `list_methods` ]](/mcp/list_methods) [[ `run_select_query` ]](/mcp/run_select_query)

* * *

## 입력 {#inputs}

| 인수 | 필수 | 설명 |
|--|--|--|
|`provider`|예|프로바이더 이름입니다.|
|`service`|예|해당 프로바이더의 서비스입니다.|
|`resource`|예|`provider.service` 아래의 리소스입니다.|
|`method`|예|[`list_methods`](/mcp/list_methods) 도구가 반환하는 메서드 이름입니다.|
|`depth`|아니요|확장할 중첩 스키마의 수준 수입니다. 기본값은 `1`이고 최댓값은 `32`입니다.|
|`path`|아니요|전체 계약 대신 확장할 중첩 필드의 점으로 구분된 경로입니다(예: `data__networkInterfaces.accessConfigs`). 배열 항목은 암시적으로 순회됩니다.|
|`descriptions`|아니요|`true`이면 필드 설명을 포함합니다. 기본값은 `false`입니다.|
|`param_type`|아니요|`input`, `output`, `input_required` 또는 `input_optional` 필드만 반환합니다.|
|`include_global`|아니요|`true`이면 프로바이더 문서가 메서드별이 아니라 전역으로 선언한 선택적 쿼리 컨트롤을 포함합니다. 기본값은 `false`입니다.|
|`format`|아니요|텍스트 렌더링 형식으로, `markdown` 또는 `json`입니다. 생략하면 서버의 렌더링 설정을 사용합니다.|

<br/>

하나의 뷰는 스키마 노드 4096개로 제한됩니다. 이보다 큰 뷰는 더 좁은 `path` 또는 `depth`를 요청하는 오류와 함께 실패합니다. 같은 뷰를 SQL에서 [`DESCRIBE METHOD`](/language-spec/describe) 문과 `stackql_preview.metadata.method_fields` 관계를 통해 사용할 수 있습니다.

<br/>

:::info

식별자에는 공백 문자, 세미콜론 또는 백슬래시를 포함할 수 없습니다. 이러한 입력은 문이 만들어지기 전에 거부됩니다. `v1.2.1025`부터는 프로바이더 이름에 따옴표, 백틱, 슬래시 또는 `..`도 포함할 수 없으며, 이러한 이름은 `forbidden characters in provider` 오류로 거부됩니다.

:::

* * *

## 출력 {#output}

| 렌더러 | 형태 |
|--|--|
| KV | 입력 및 출력 필드당 1행: 이름, 형식, `param_type`(`input_required`, `input_optional` 또는 `output`), `shape`(속성 또는 항목, 열거형, 형식, 와이어 이름, 하위 항목 수, 잘림 표시를 포함하는 JSON Schema 하위 집합) 및 `descriptions` 인수를 지정한 경우 설명 |

* * *

## 게이트 제어 {#gating}

모든 서버 모드에서 허용됩니다. 읽기 전용입니다.

* * *

## 예제 {#example}

StackQL MCP 서버가 등록된 MCP 클라이언트에서 다음 프롬프트를 사용해 보세요:

```
Show me everything I need to know to call the insert method  
on Google Compute networks -- required parameters,  
optional parameters, and the request body shape.
```

다음은 Claude Desktop의 예제입니다:

<video autoPlay loop muted playsInline style={{maxWidth: '600px', width: '100%', display: 'block', margin: '0 auto', border: 'none', outline: 'none'}}>
  <source src="/img/videos/claude_desktop_mcp_describe_method_web.webm" type="video/webm" />
  <source src="/img/videos/claude_desktop_mcp_describe_method_web.mp4" type="video/mp4" />
</video>
