---
title: DESCRIBE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 클라우드 인벤토리
description: "StackQL의 DESCRIBE: 쿼리하거나 변경하기 전에 리소스의 필드 또는 특정 메서드의 매개 변수와 반환 형식을 나열합니다."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';
import Tabs from '@theme/Tabs';
import TabItem from '@theme/TabItem';

리소스 또는 리소스의 특정 메서드를 설명합니다.

참고 항목:
[[ StackQL 리소스 계층 구조 ]](/getting-started/resource-hierarchy)

* * *

## 구문 {#syntax}

*describeStatement::=*

<RailroadDiagram
type="describe"
/>

&nbsp;
&nbsp;

```sql
DESCRIBE [ METHOD ] [ EXTENDED ] <multipartIdentifier> ;
DESC [ EXTENDED ] <multipartIdentifier> ;
```

리소스를 설명할 때는 `DESC` 키워드를 `DESCRIBE` 키워드의 별칭으로 사용할 수 있습니다. `DESCRIBE METHOD` 문에서는 전체 키워드를 사용해야 합니다.

## 응답 {#response}

<Tabs
  defaultValue="describe-resource"
  values={[
    { label: 'DESCRIBE', value: 'describe-resource', },
    { label: 'DESCRIBE METHOD', value: 'describe-method', },
  ]
}>
<TabItem value="describe-resource">

| 열 | 설명 |
| --- | --- |
| `name` | 필드 이름 |
| `type` | 데이터 형식(`string`, `integer`, `boolean`, `number`, `object`, `array`) |
| `description` | 필드 설명(`EXTENDED` 키워드를 지정한 경우) |

</TabItem>
<TabItem value="describe-method">

| 열 | 설명 |
| --- | --- |
| `name` | 필드 이름 |
| `type` | 데이터 형식(`string`, `integer`, `boolean`, `number`, `object`, `array`) |
| `param_type` | `input_required`, `input_optional` 또는 `output` |
| `shape` | 필드를 설명하는 JSON 객체입니다. `type` 키와, 해당하는 경우 `format`, `enum`, `wire_name`(API 자체의 필드 이름), `child_count`, `properties`, `required`, `items` 키를 포함합니다. 중첩된 객체와 배열은 한 수준까지 확장되며, 스키마가 더 이어지는 노드에는 `truncated: true`가 포함됩니다. `EXTENDED` 키워드를 지정하면 `description` 키도 포함됩니다 |
| `description` | 필드 설명(`EXTENDED` 키워드를 지정한 경우) |

</TabItem>
</Tabs>

* * *

## 예제 {#examples}

### 기본 `DESCRIBE` 문 {#basic-describe-statement}
인증된 세션에서 기본 `DESCRIBE` 문을 실행하여 리소스의 필드를 나열합니다.

```sql
-- Show the available fields in a Compute Engine resource
DESCRIBE google.compute.instances;
```

### 확장 `DESCRIBE` 문 {#extended-describe-statement}
인증된 세션에서 확장 `DESCRIBE` 문을 실행하여 리소스의 필드와 각 필드의 설명을 나열합니다.

```sql
-- Show the available fields in a Compute Engine resource
DESCRIBE EXTENDED google.compute.instances;
```

### `DESC` 별칭 {#desc-alias}
`DESC` 키워드는 리소스에 대한 `DESCRIBE` 키워드의 약식 표현이며, `EXTENDED` 키워드 유무와 관계없이 사용할 수 있습니다. `DESCRIBE` 문이 읽기 전용 문으로 처리되는 모든 곳에서 이 별칭도 읽기 전용 문으로 처리되며, 여기에는 `read_only` 및 `safe` 모드에서 MCP 서버의 `run_select_query` 도구가 포함됩니다.

```sql
-- Same result as DESCRIBE EXTENDED google.compute.instances
DESC EXTENDED google.compute.instances;
```

### 기본 `DESCRIBE METHOD` 문 {#basic-describe-method-statement}
리소스의 단일 메서드를 검사합니다. 결과에는 입력 매개 변수와 응답 필드가 포함되며, 중첩 구조의 첫 번째 수준은 `shape` 열에 렌더링됩니다. `v1.1.959`부터 `DESCRIBE METHOD` 문은 이러한 형식이 지정된 얕은 뷰를 반환하며, 프로바이더 API를 호출하지 않고 검증된 프로바이더 문서만 읽습니다. `EXTENDED` 키워드를 지정하면 설명이 추가됩니다.

```sql
-- Show the inputs and outputs for the buckets.get method
DESCRIBE METHOD google.storage.buckets.get;
```

### 확장 `DESCRIBE METHOD` 문 {#extended-describe-method-statement}
확장 `DESCRIBE METHOD` 문을 실행하여 형태와 함께 필드별 설명을 포함합니다.

```sql
-- Show inputs, outputs, and descriptions for the buckets.insert method
DESCRIBE METHOD EXTENDED google.storage.buckets.insert;
```

### `INSERT` 페이로드 확인 {#discovering-an-insert-payload}
`DESCRIBE METHOD` 문은 `INSERT` 문(또는 모든 변경 메서드)이 허용하는 필드를 확인하는 표준 방법입니다. 요청 본문 필드는 선언된 형식과 함께 `data__` 입력으로 표시되며, `shape` 열은 각 중첩 필드의 첫 번째 수준을 보여 줍니다.

```sql
-- See what google.compute.instances.insert accepts
DESCRIBE METHOD EXTENDED google.compute.instances.insert;
```

### 중첩 필드 세부 탐색 {#drilling-into-a-nested-field}
`stackql_preview.metadata.method_fields` 관계는 확장을 제어할 수 있는 같은 뷰를 반환하며, `--preview` 플래그가 필요하지 않습니다. 이 관계에는 `SELECT *` 문을 사용하며, `provider`, `service`, `resource`, `method` 조건자가 필요합니다. 선택적 조건자는 `path`(확장할 필드에 대한 점으로 구분된 경로이며, 배열 항목은 암시적으로 순회됨), `depth`(확장할 수준 수, 기본값 `1`, 최대 `32`), `descriptions`(설명을 포함하려면 `'true'`), `param_type`(`input`, `output`, `input_required` 또는 `input_optional`), `include_global`(프로바이더 문서가 전역으로 선언한 선택적 쿼리 매개 변수를 포함하려면 `'true'`)입니다. 하나의 뷰는 스키마 노드 4096개로 제한됩니다. MCP [`describe_method`](/mcp/describe_method) 도구도 같은 옵션을 받습니다.

다음 쿼리는 인스턴스 네트워크 인터페이스의 액세스 구성을 설명과 함께 2개 수준 깊이까지 확장하며, 요청 입력만 표시합니다:

```sql
SELECT * FROM stackql_preview.metadata.method_fields
WHERE provider = 'google' AND service = 'compute'
  AND resource = 'instances' AND method = 'insert'
  AND path = 'data__networkInterfaces.accessConfigs'
  AND depth = 2 AND descriptions = 'true' AND param_type = 'input';
```
