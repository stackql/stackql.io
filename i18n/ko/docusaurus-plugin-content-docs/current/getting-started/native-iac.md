---
title: 네이티브 IaC(미리 보기)
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - 코드형 인프라
  - iac
  - 원하는 상태
  - 수렴
  - 미리 보기
description: "stackql_preview.iac 관계에 대한 SQL 문으로 원하는 상태의 리소스 사양에서 클라우드 배포를 수렴, 미리 보기, 적용, 제거, 복구하는 StackQL의 미리 보기 기능입니다."
image: "/img/stackql-featured-image.png"
---

참고 항목:  
[[ 트랜잭션 ]](/language-spec/transactions) [[ 프로바이더 세션 및 시크릿 ]](/getting-started/provider-sessions) [[` mcp `]](/command-line-usage/mcp) [[ 전역 플래그 ]](/command-line-usage/global-flags)

StackQL은 원하는 상태 엔진을 `stackql_preview.iac` 아래의 SQL 관계로 제공합니다. JSON 리소스 사양으로 선언하거나 기본 제공 블루프린트에서 렌더링한, 이름이 지정된 리소스 컬렉션은 `INSERT` 문으로 수렴시키고, `SELECT` 문으로 미리 보고, `DELETE` 문으로 제거하고, `UPDATE` 문으로 복구합니다. StackQL은 관리하는 리소스를 해당 ID 및 종속성과 함께 로컬 원장에 기록하며, 이후 같은 컬렉션에 대한 실행은 이 원장을 사용하여 같은 리소스를 업데이트하거나 삭제합니다. 원장에는 리소스 속성의 사본이 아니라 소유권과 진행 상황이 보관됩니다. 원하는 상태는 실행할 때마다 프로바이더의 실제 상태와 비교됩니다.

:::caution[미리 보기]

네이티브 IaC는 미리 보기 기능입니다. 동작, 구문, 출력은 릴리스 간에 예고 없이 변경될 수 있으므로 프로덕션 환경에서 이 기능에 의존하지 마세요. 여기에서 설명하는 SQL 동사는 StackQL `v1.1.975` 이상에서 사용할 수 있습니다. `v1.0`부터 `v1.1.959`까지의 릴리스는 대신 `stackql_preview.iac.run` 및 `stackql_preview.iac.destroy`에 대한 `SELECT` 문을 사용했으며, 이제 두 형식 모두 허용되지 않습니다.

:::

네이티브 IaC는 StackQL 배포 프레임워크인 [stackql-deploy](https://stackql-deploy.io/)와 별개입니다. stackql-deploy는 매니페스트에서 일반 StackQL 쿼리를 실행하며 자체 상태를 보관하지 않습니다.

## 네이티브 IaC 활성화 {#enabling-native-iac}

이 관계는 미리 보기 옵트인을 지정하여 StackQL을 시작한 경우에만 존재합니다. 옵트인이 없으면 문이 `could not locate table` 오류로 실패합니다.

```bash
stackql shell --preview '{"unstable":true}'
```

같은 플래그를 `exec`, `srv`, `mcp` 명령에서도 사용할 수 있습니다. `--preview` 플래그의 `iacStateRoot` 키는 원장을 애플리케이션 루트 아래의 기본 위치에서 다른 위치로 옮깁니다([원장 및 상태 위치](#ledger-and-state-location) 참조).

```bash
stackql shell --preview '{"unstable":true,"iacStateRoot":"/srv/stackql/iac"}'
```

수렴, 미리 보기, 제거에는 사양에 포함된 프로바이더의 자격 증명도 필요하며, 이 자격 증명은 다른 쿼리와 마찬가지로 확인됩니다.

## 관계 및 동사 {#relations-and-verbs}

<div className="table-stack-mobile">

| 문 | 효과 |
|--|--|
| `INSERT INTO stackql_preview.iac.run` | 컬렉션을 원하는 상태로 수렴시킵니다. 각 리소스를 생성하거나 업데이트하거나 변경 없이 그대로 둡니다. |
| `DELETE FROM stackql_preview.iac.run` | 원장의 ID와 종속성을 사용하여 컬렉션의 리소스를 제거합니다. 종속 리소스가 먼저 삭제됩니다. |
| `SELECT ... FROM stackql_preview.iac.plan` | 수렴을 미리 봅니다. 리소스당 1행을 반환하며, 각 행에는 계획된 작업과 변경 세트가 포함됩니다. 원장과 프로바이더 상태를 읽으며, 변경 작업을 전송하지 않고 아무것도 기록하지 않습니다. |
| `INSERT INTO stackql_preview.iac.plan` | 미리 보기에서 반환된 변경 세트를 적용합니다. |
| `UPDATE stackql_preview.iac.recover` | 보류 중인 원장 항목에 대해 운영자가 확인한 결과를 기록합니다. 로컬 원장에만 적용되며 프로바이더를 호출하지 않습니다. |
| `SELECT ... FROM stackql_preview.iac.ledger` | 리소스 ID와 단계를 읽습니다. 잠금, 저널, 프로바이더 호출은 없습니다. |
| `INSERT INTO stackql_preview.iac.run (blueprint, ...)` | `aws_vpc_subnet` 같은 기본 제공 블루프린트를 수렴시킵니다. |

</div>

<br/>

그 밖의 동사는 사용할 문을 알려 주는 메시지와 함께 거부됩니다. 다음은 `run`에 대한 `SELECT` 문의 예입니다.

```sql
/*
SELECT * FROM stackql_preview.iac.run WHERE collection = 'demo';
-- FAILS with use INSERT INTO stackql_preview.iac.run to converge or DELETE FROM stackql_preview.iac.run to destroy
*/
```

### 탐색 {#discovery}

`SHOW` 문과 `DESCRIBE` 문은 관계와 각 관계가 허용하는 입력을 나열하며, 컬렉션이 필요 없고 프로바이더를 호출하지 않습니다.

```sql
SHOW RESOURCES IN stackql_preview.iac;
```

```
|----------------|------------------------------------|
|      name      |                 id                 |
|----------------|------------------------------------|
| run            | stackql_preview.iac.run            |
|----------------|------------------------------------|
| recover        | stackql_preview.iac.recover        |
|----------------|------------------------------------|
| ledger         | stackql_preview.iac.ledger         |
|----------------|------------------------------------|
| plan           | stackql_preview.iac.plan           |
|----------------|------------------------------------|
| aws_vpc_subnet | stackql_preview.iac.aws_vpc_subnet |
|----------------|------------------------------------|
```

`SHOW METHODS` 문은 관계의 동사와 필수 입력을 보여 줍니다.

```sql
SHOW METHODS IN stackql_preview.iac.run;
```

```
|------------|------------------------------------|---------|
| MethodName |           RequiredParams           | SQLVerb |
|------------|------------------------------------|---------|
| run        | collection, one of                 | INSERT  |
|            | blueprint/resources/resources_file |         |
|------------|------------------------------------|---------|
| destroy    | collection                         | DELETE  |
|------------|------------------------------------|---------|
```

`SHOW METHODS IN stackql_preview.iac.plan` 문은 `preview`(`SELECT`, `collection` 및 `resources` 필요)와 `apply`(`INSERT`, `collection` 및 `change_set` 필요)를 나열합니다. `DESCRIBE stackql_preview.iac.plan` 문은 미리 보기의 5개 열을 나열하고, `DESCRIBE EXTENDED stackql_preview.iac.aws_vpc_subnet` 문은 블루프린트의 입력을 나열합니다. `run`, `ledger` 또는 `recover`에 대한 `DESCRIBE` 문은 해당 관계가 열이 아니라 사양을 받는다고 응답합니다.

## 문 규칙 {#statement-rules}

- 항상 `stackql_preview.iac.<relation>` 형식의 정규화된 이름을 사용하세요.
- `INSERT` 문에는 열 목록과 정확히 1개의 `VALUES` 행이 필요합니다.
- 모든 값은 문자열 리터럴 또는 숫자 리터럴입니다. `concat(...)` 같은 식은 거부됩니다. JSON은 SQL 문자열 리터럴에 넣습니다. [세션 변수](/getting-started/session-variables)(`$name`)는 먼저 리터럴로 평가되므로 허용됩니다.
- `WHERE` 절은 `AND`로 연결된 `column = literal` 조건자만 허용합니다. `LIKE`, `>`, `OR`, `ORDER BY`는 거부됩니다.
- `RETURNING *` 절을 지정하면 문이 결과 행을 반환합니다. 지정하지 않아도 수렴이나 제거는 끝까지 실행되지만, 행을 반환하지 않으며 실패했거나 미완료 상태인 리소스가 있으면 실패합니다.
- 실패했거나 오류가 발생했거나 미완료 상태인 리소스가 있으면 문이 실패하고 `stackql exec` 명령은 상태 `1`로 종료됩니다. 이 경우에도 `RETURNING *` 절을 사용하면 진단 행이 반환됩니다.

## 매개 변수 {#parameters}

| 매개 변수 | 사용하는 문 | 규칙 |
|--|--|--|
| `collection` | 모든 문 | 필수입니다. 원장 키 접두사이자 임대 범위이며, 이후 실행에서 같은 리소스를 지정하는 수단입니다. |
| `resources` | `run` `INSERT`, `plan` `SELECT` | 인라인 JSON [리소스 사양](#resource-specification)입니다. 미리 보기에서 허용하는 유일한 소스입니다. |
| `resources_file` | `run` `INSERT` | StackQL 프로세스가 읽는 JSON 사양 파일의 경로입니다. |
| `blueprint` | `run` `INSERT` | [블루프린트](#blueprints) 핸들입니다(예: `aws_vpc_subnet`). 블루프린트의 입력은 추가 열로 지정합니다. |
| `inputs` | `run` `INSERT`, `plan` | 바인딩 입력을 담은 하나의 JSON 객체입니다. JSON 숫자는 정밀도가 유지되며, 문자열은 SQL이나 템플릿이 아닌 리터럴 값입니다. |
| `inputs_file` | `run` `INSERT`, `plan` | 같은 객체를 담은 파일의 경로입니다. `inputs`와 `inputs_file` 중 하나만 지정하세요. |
| `state` | 모든 문 | 선택 사항입니다. IaC 상태 루트 내부에 있는 상대 디렉터리 이름입니다. 기본값은 루트 자체입니다. |
| `region` 및 기타 모든 열 | `run`, `plan` | StackQL이 사용하지 않으며, 실행 범위(프로바이더 매개 변수)로 그대로 전달됩니다. `ledger`와 `recover`에서는 거부됩니다. |
| `run_id` | `run` | 선택 사항입니다. 생략하면 StackQL이 각 실행에 고유한 `<UTC timestamp>-<random>` ID를 부여합니다. 명시적으로 지정한 ID는 상태 디렉터리 내에서 고유해야 합니다. |
| `prune` | `run` `INSERT`, `plan` `SELECT` | 선택 사항이며, `0`(기본값) 또는 `1`입니다. `1`을 지정하면 컬렉션의 원장에 기록되어 있지만 사양에는 없는 리소스가 삭제됩니다. [생략된 리소스 정리](#pruning-omitted-resources)를 참조하세요. `v1.2.1028`부터 사용할 수 있습니다. |
| `change_set` | `plan` `INSERT` | 필수입니다. 미리 보기 행의 `change_set` 문자열입니다. |
| `keys` | `run` `DELETE` | 선택 사항입니다. 부분 제거에 사용할 리소스 키의 비어 있지 않은 JSON 배열입니다(예: `'["aws/ec2/subnet"]'`). |
| `resource_key` | `ledger`, `recover` | `ledger`에서는 선택적 필터이고, `recover`에서는 필수입니다. |
| `version`, `outcome`, `identity` | `recover` | [복구](#recovery)를 참조하세요. |

<br/>

`INSERT INTO stackql_preview.iac.run` 문에는 `blueprint`, `resources`, `resources_file` 중 정확히 하나가 필요합니다. `SELECT FROM stackql_preview.iac.plan` 문에는 `collection`과 `resources`가 필요합니다. `ledger`는 `collection`, `state`, `resource_key`만 허용합니다. `recover`는 `WHERE` 절에서 `collection`, `state`, `resource_key`, `version`을 허용하고, `SET` 절에서는 `outcome`과 `identity`만 허용합니다.

## 리소스 사양 {#resource-specification}

사양은 리소스의 JSON 목록이거나, `resources` 멤버가 그 목록인 객체입니다. 리소스 키는 고유해야 합니다. 각 리소스는 프로바이더, 리소스를 생성할 때 사용하는 `service.resource` 주소, 리소스의 ID를 담은 응답 필드, 그 ID로 리소스를 지정하는 요청 매개 변수를 명시하며, 원하는 속성과 다른 리소스에 대한 종속성도 함께 지정합니다. [omnisdk 예제](https://github.com/stackql-labs/omnisdk/tree/main/cicd/examples/aws-vpc-subnet)에서 가져온 다음 사양은 AWS VPC와 이 VPC에 종속된 서브넷을 선언합니다.

```json
{
  "resources": [
    {
      "key": "aws/ec2/vpc",
      "provider": "aws",
      "address": "ec2.vpcs",
      "identity": "line_items.VpcId",
      "addressed_by": "VpcId",
      "write_once": {
        "TagSpecification.1.ResourceType": "vpc",
        "TagSpecification.1.Tag.1.Key": "resource-key"
      },
      "desired": {
        "CidrBlock": "10.42.0.0/16",
        "TagSpecification.1.Tag.1.Value": {"from": "self", "attribute": "key"}
      }
    },
    {
      "key": "aws/ec2/subnet",
      "provider": "aws",
      "address": "ec2.subnets",
      "identity": "line_items.SubnetId",
      "addressed_by": "SubnetId",
      "write_once": {
        "TagSpecification.1.ResourceType": "subnet",
        "TagSpecification.1.Tag.1.Key": "resource-key",
        "TagSpecification.1.Tag.1.Value": {"from": "self", "attribute": "key"}
      },
      "desired": {"CidrBlock": "10.42.1.0/24"},
      "inbound": [{"from": "aws/ec2/vpc", "as": "VpcId"}]
    }
  ]
}
```

| 필드 | 의미 |
|--|--|
| `key` | 컬렉션 내에서 고유한 리소스 키입니다. |
| `provider`, `address` | 프로바이더, 그리고 리소스를 생성할 때 사용하는 `service.resource`입니다. |
| `identity` | 리소스의 ID를 담은 응답 필드입니다. |
| `addressed_by` | 읽기, 업데이트, 삭제 시 해당 ID를 받는 요청 매개 변수입니다. |
| `write_once` | 리소스를 생성할 때만 전송하는 요청 입력입니다. |
| `desired` | 수렴할 때마다 유지되는 속성입니다. 값은 `{"from": "self", "attribute": "key"}` 같은 형식이 지정된 바인딩, 입력, 환경 값 또는 다른 리소스의 속성일 수 있습니다. |
| `inbound` | 종속성입니다. `[{"from": "<key>", "as": "<parameter>"}]` 항목은 리소스 `<key>`의 ID를 `<parameter>`로 전달하며, 생성 및 제거 시 리소스의 순서를 결정합니다. |

<br/>

사용 중지된 `params` 및 `correlationParam` 필드는 거부됩니다. 전체 형식은 [omnisdk](https://github.com/stackql-labs/omnisdk)에서 정의합니다.

## 수렴 {#converge}

사양 파일, 컬렉션 이름, 실행 범위를 지정하여 `stackql_preview.iac.run`에 `INSERT` 문을 실행하면 컬렉션이 수렴됩니다.

```sql
INSERT INTO stackql_preview.iac.run (resources_file, collection, state, region)
VALUES ('/path/to/resources.json', 'my-collection', 'demo', 'ap-southeast-2')
RETURNING *;
```

결과 행에는 `key`(`<collection>/<resource_key>`), `status`, `identity` 열이 있습니다. 같은 문을 다시 실행하면 멱등성을 확인할 수 있습니다. ID가 바뀌지 않아야 하며 아무것도 중복되지 않아야 합니다. 변경이 필요하지 않았던 리소스도 `status = 'applied'`로 보고됩니다. 수렴할 때는 항상 최신 원하는 상태 문서를 사용하세요. 이전 문서를 다시 적용하는 것도 변경이며, 이전 문서에 선언되지 않은 필드의 제거를 요청할 수 있습니다.

### 블루프린트 {#blueprints}

블루프린트는 몇 가지 입력으로 사양을 렌더링합니다. `aws_vpc_subnet` 블루프린트는 VPC와 그 안의 서브넷으로 구성됩니다. `region`, `vpc_cidr`, `subnet_cidr`는 필수이며, `vpc_tags`와 `subnet_tags`는 JSON 객체입니다. CIDR 블록은 변경할 수 없으므로 CIDR 블록을 변경하려고 하면 리소스가 교체되지 않고 변경이 거부되며, 태그는 생성 시 적용되고 수렴되지 않습니다.

```sql
INSERT INTO stackql_preview.iac.run (blueprint, collection, region, vpc_cidr, subnet_cidr)
VALUES ('aws_vpc_subnet', 'my-vpc', 'ap-southeast-2', '10.42.0.0/16', '10.42.1.0/24')
RETURNING *;
```

누락된 입력이 있으면 아무것도 전송되기 전에 실패합니다(예: `omnisdk: vpc_cidr is required`).

## 미리 보기 및 적용 {#preview-and-apply}

인라인 사양을 지정하여 `stackql_preview.iac.plan`에 `SELECT` 문을 실행하면 아무것도 변경하지 않고 수렴을 미리 볼 수 있습니다.

```sql
SELECT resource_key, action, reason, depends_on, change_set
FROM stackql_preview.iac.plan
WHERE collection = 'my-collection' AND resources = '<inline JSON specification>';
```

`action` 열의 값은 `create`, `update`, `replace`, `no-op` 또는 `unknown`(예를 들어 아직 생성되지 않은 리소스에 종속된 리소스에 대해 보고됨)입니다. `depends_on` 열은 JSON 배열입니다. 모든 행에는 같은 `change_set` 값이 있으며, 같은 관계에 `INSERT` 문을 실행하여 이 값을 적용합니다.

```sql
INSERT INTO stackql_preview.iac.plan (collection, change_set)
VALUES ('my-collection', '<change_set>')
RETURNING status;
```

- 미리 보기와 같은 `collection`, `state`, 범위 열, 입력을 사용하세요.
- 적용할 때 컬렉션의 임대를 보유한 상태에서 계획을 다시 확인하며, 미리 보기 이후 상태가 변경되었으면 오래된 계획으로 간주되어 거부됩니다. 이 경우 다시 미리 보세요.
- 변경 세트는 SQL 문자열 리터럴 안의 JSON이므로, 그 안의 모든 `'` 문자와 모든 `\` 문자를 두 번씩 입력해야 합니다.

## 제거 {#destroy}

수렴할 때와 같은 컬렉션, 상태, 범위를 지정하여 `stackql_preview.iac.run`에서 `DELETE` 문을 실행하면 컬렉션이 제거되며, 종속 리소스가 먼저 제거됩니다.

```sql
DELETE FROM stackql_preview.iac.run
WHERE collection = 'my-collection' AND state = 'demo' AND region = 'ap-southeast-2'
RETURNING *;
```

결과 행에는 `key`, `status` 열과, 리소스가 제거되지 않은 경우 `reason` 열이 있습니다. `status = 'outstanding'`인 행은 리소스가 남아 있음을 의미하며, 이 경우 문은 `IaC operation did not complete successfully for key <key> (status outstanding); inspect the journal` 오류로 실패합니다.

`keys` 매개 변수를 추가하면 지정한 리소스만 제거됩니다. 선택 항목이 비어 있으면 오류이며, 유지되는 리소스가 종속된 리소스는 삭제되지 않습니다.

```sql
DELETE FROM stackql_preview.iac.run
WHERE collection = 'my-collection' AND state = 'demo' AND region = 'ap-southeast-2'
  AND keys = '["aws/ec2/subnet"]'
RETURNING *;
```

부분 제거 후 다시 수렴하기 전에, 삭제된 리소스의 선언을 사양에서 삭제하세요. [정리](#pruning-omitted-resources)를 사용하지 않으면 리소스를 생략해도 삭제되지 않으며, 해당 선언을 다시 적용하면 리소스가 다시 생성됩니다.

## 생략된 리소스 정리 {#pruning-omitted-resources}

`v1.2.1028`부터는 수렴할 때 사양에서 더 이상 선언하지 않는 리소스도 삭제할 수 있습니다. `prune = 1`을 지정하여 원하는 상태 전체를 전달하세요. 생략된 각 리소스의 ID는 원장에서 가져옵니다. StackQL은 유지되는 리소스를 먼저 수렴시킨 다음, 생략된 리소스를 종속 리소스부터 삭제합니다.

```sql
INSERT INTO stackql_preview.iac.run (resources_file, collection, state, region, prune)
VALUES ('/path/to/smaller-collection.json', 'my-collection', 'demo', 'ap-southeast-2', 1)
RETURNING *;
```

삭제 내용을 먼저 검토하려면 미리 보기에 `prune = 1` 조건을 추가하세요. 생략된 각 리소스는 `action = 'delete'` 및 `reason = 'Omitted from desired state'` 값과 함께 반환되며, 반환된 변경 세트에는 정리 내용이 포함됩니다. 따라서 `INSERT INTO stackql_preview.iac.plan` 문으로 이 변경 세트를 적용하면 미리 본 내용만 정확히 삭제됩니다.

```sql
SELECT resource_key, action, reason, change_set
FROM stackql_preview.iac.plan
WHERE collection = 'my-collection' AND resources = '<inline JSON specification>' AND prune = 1;
```

다음과 같은 경우에는 아무것도 변경하기 전에 정리가 거부됩니다.

- 사양이 비어 있는 경우: `omnisdk: pruning requires a nonempty desired state; use Destroy to remove the whole collection`. 컬렉션 전체를 제거하려면 [`DELETE FROM stackql_preview.iac.run`](#destroy) 문을 사용하세요.
- 중단된 실행 이후처럼 생략된 리소스의 확인된 ID가 원장에 없는 경우: `omnisdk: cannot prune <key> without a confirmed identity`. 먼저 [복구](#recovery)로 이 문제를 해결하세요.
- 유지되는 리소스가 생략된 리소스에 종속된 경우: `omnisdk: cannot prune <key>: retained resource <key> depends on it`.

`prune` 매개 변수에는 `0` 또는 `1`만 사용할 수 있으며, 다른 값은 `IaC prune must be 0 or 1` 오류로 실패합니다. 사양에 없는 리소스를 유지하려면 `prune` 매개 변수를 생략하세요.

## 원장 및 상태 위치 {#ledger-and-state-location}

상태 루트는 `<approot>/iac` 디렉터리이며, 애플리케이션 루트의 기본값은 StackQL 프로세스의 작업 디렉터리 아래에 있는 `.stackql` 디렉터리(또는 [`--approot`](/command-line-usage/global-flags) 플래그 값)입니다. `--preview` 플래그의 `iacStateRoot` 키로 이 위치를 재정의할 수 있습니다. 원장은 `<root>/ledger/<collection>/`에, 실행 저널은 `<root>/journal/`에 보관됩니다. `state = 'demo'`를 지정하면 각각 `<root>/demo/ledger/<collection>/` 및 `<root>/demo/journal/`로 이동합니다. `state` 값은 루트 내부의 상대 이름이어야 합니다. [액세스 관리](/command-line-usage/access-management)가 활성화된 경우 루트는 호출자의 `tenant` 속성 또는 보안 주체 ID에 따라 추가로 분할됩니다. 파일 경로(`resources_file`, `inputs_file`, `@file` 오버레이)는 StackQL 프로세스의 파일 시스템을 가리키며, MCP 서버나 PostgreSQL 와이어 프로토콜 서버의 경우 서버 호스트의 파일 시스템입니다.

다음 쿼리는 컬렉션에 있는 모든 리소스의 ID와 단계를 읽습니다.

```sql
SELECT resource_key, identity, phase, version
FROM stackql_preview.iac.ledger
WHERE collection = 'my-collection' AND state = 'demo';
```

원장 열은 `address`, `addressed_by`, `collection`, `depends_on`, `identity`, `key`, `phase`(`live` 또는 `pending`), `provider`, `resource_key`, `version`입니다. `pending` 행의 `identity` 값은 이전에 커밋된 ID이며, 보류 중인 작업이 실행되었다는 증거가 아닙니다.

배포의 모든 실행에서 `collection`, `state`, 범위 열, 상태 루트, [문서 오버레이](#provider-overlays)를 동일하게 유지하세요. 원장 위치가 달라지면 중복 리소스가 생성될 수 있습니다. 오류를 넘기기 위해 원장이나 저널을 삭제, 이동 또는 편집하지 말고, 오류를 우회하기 위해 새 컬렉션 이름으로 전환하지도 마세요. 먼저 반환된 행과 저널을 검사하세요.

## 복구 {#recovery}

중단되거나 실패한 작업은 원장 항목을 `pending` 상태로 남길 수 있습니다. 예를 들어 결과를 알 수 없는 생성이나 프로바이더가 완료하지 않은 삭제가 이에 해당합니다. 항목이 보류 중인 동안에는 제거가 `<key> has unresolved intent; recover its outcome before destroying this collection` 오류로 실패하고, 해당 키를 포함하는 미리 보기는 `<key> has unresolved intent; recover it before planning` 오류로 실패합니다. 아무것도 자동으로 재실행되지 않습니다.

1. 항목을 읽고 `version` 값을 확인합니다.

   ```sql
   SELECT resource_key, identity, phase, version
   FROM stackql_preview.iac.ledger
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet';
   ```

2. 프로바이더에서 실제 결과를 확인하고, 작업이 더 이상 진행 중이 아닌지 확인합니다. 존재 여부만이 아니라 완료 여부와 준비 상태까지 확인하세요. 태그는 증거가 되지 않습니다.

3. 1단계의 버전(배포에서 사용하는 경우 `state`도 함께)을 지정하여 결과를 기록합니다. `absent` 값은 해결되지 않은 최초 생성을 정리합니다.

   ```sql
   UPDATE stackql_preview.iac.recover SET outcome = 'absent'
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet' AND version = '1'
   RETURNING *;
   ```

   `applied` 값은 완료된 작업을 확인된 ID와 함께 기록합니다.

   ```sql
   UPDATE stackql_preview.iac.recover SET outcome = 'applied', identity = 'subnet-0123456789abcdef0'
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet' AND version = '3'
   RETURNING *;
   ```

4. 같은 컬렉션, 상태, 입력, 사양으로 원래의 수렴을 다시 실행합니다.

`absent` 값은 이전 ID와 종속 리소스가 없는 최초 생성 항목이 아니면 거부됩니다. `applied` 값에는 `identity`가 필요하며 이전 ID를 대체할 수 없습니다. 결과 행에는 `key`, `identity`, `status`(`recovered_absent` 또는 `recovered_applied`) 열이 있습니다. 오래된 버전은 거부되며(`ledger: version conflict: recovery observed 2, current 1`), 보류 중이 아닌 항목도 마찬가지로 거부됩니다(`<collection>/<key> is not pending`). 각 복구는 저널에 영구 어설션을 기록합니다.

## 프로바이더 오버레이 {#provider-overlays}

게시된 프로바이더에 없는 업데이트 경로처럼 프로바이더 문서를 변경해야 하는 배포에서는, 수렴하기 전에 [`SET "$.document_merge"`](/getting-started/provider-sessions#document-merge) 문으로 세션에 표시되는 프로바이더 문서에 오버레이를 적용할 수 있습니다.

```sql
SET "$.document_merge" = '@/absolute/path/merge.json';

INSERT INTO stackql_preview.iac.run (collection, region, resources_file, inputs_file)
VALUES ('my-collection', 'ap-southeast-2', '/path/to/resources.json', '/path/to/inputs.json')
RETURNING *;

UNSET "$.document_merge";
```

오버레이의 범위는 세션이므로, 셸을 다시 연 경우 배포를 계속하기 전에 `SET` 문을 다시 실행해야 합니다.

## MCP 서버를 통한 사용 {#through-the-mcp-server}

미리 보기 옵트인을 지정하여 [MCP 서버](/command-line-usage/mcp)를 시작합니다(예: `stackql mcp --mcp.server.type=stdio --preview '{"unstable":true}'`). [`run_select_query`](/mcp/run_select_query) 도구는 `plan` 및 `ledger`에 대한 `SELECT` 문, `SHOW` 문, `DESCRIBE` 문을 실행하고, [`run_mutation_query`](/mcp/run_mutation_query) 도구는 `INSERT`, `DELETE`, `UPDATE` 문을 실행합니다. 각 도구 호출은 새 세션이므로 `SET "$.document_merge" = ...;` 문과 이 문이 필요한 문을 같은 `sql` 배치에 넣으세요. 각 호출의 처리 방식은 서버 모드가 결정합니다.

| 문 | 클래스 | `read_only` | `safe`(기본값) | `delete_safe` | `full_access` |
|--|--|--|--|--|--|
| `plan` 또는 `ledger`에 대한 `SELECT`, `SHOW`, `DESCRIBE` | `select` | 허용 | 허용 | 허용 | 허용 |
| `run` 또는 `plan`에 대한 `INSERT INTO`, `recover`에 대한 `UPDATE` | `mutation_create` | 거부 | 승인 필요 | 허용 | 허용 |
| `run`에 대한 `DELETE FROM`; `prune` 열이 있는 `run`에 대한 `INSERT INTO`(`v1.2.1028`부터) | `mutation_delete` | 거부 | 승인 필요 | 승인 필요 | 허용 |
| `SET` 또는 `UNSET`을 포함하는 배치 | `unknown` | 거부 | 승인 필요 | 승인 필요 | 허용 |

<br/>

수렴과 제거는 서버의 `request_timeout`보다 오래 걸릴 수 있습니다. 서버에서 [태스크 확장](/command-line-usage/mcp#tasks)을 활성화하고 클라이언트가 이를 선언하면, `stackql_preview.iac.run`에 대한 단일 `INSERT` 또는 `DELETE` 문이나 `stackql_preview.iac.plan`에 대한 `INSERT` 문은 자체 시간 제한(기본값 30분)이 있는 태스크로 실행됩니다. `SET` 문도 포함하는 배치는 동기적으로 실행됩니다. 시간 제한을 초과한 수렴이나 제거는 이미 리소스를 변경했을 수 있으므로, 다시 시도하기 전에 원장을 읽으세요. [스킬 확장](/command-line-usage/mcp#skills)을 활성화하면 서버는 이 문들을 에이전트에 설명하는 `stackql-iac` 스킬도 제공합니다.

## 권한 {#permissions}

[액세스 관리](/command-line-usage/access-management)가 활성화된 경우, 리소스에 필요한 프로바이더 작업 및 자격 증명 권한 부여 외에도 수렴에는 `host/sql/insert` 및 `host/iac/run`, 제거에는 `host/sql/delete` 및 `host/iac/destroy`, 복구에는 `host/sql/update` 및 `host/iac/recover`에 대한 `execute` 권한이 필요합니다. `prune = 1`을 지정한 수렴과, 정리를 포함한 변경 세트를 적용하는 `plan`에 대한 `INSERT` 문에도 `host/iac/destroy`에 대한 `execute` 권한이 필요합니다.

## 문제 해결 {#troubleshooting}

- `'state' must name a directory inside the iac state root`: `..` 없이 상대 이름을 사용하세요.
- `ledger accepts collection, state and optional resource_key predicates`: 원장 읽기에서 `region` 및 기타 범위 열을 제거하세요.
- 제거 시 자격 증명 오류: `--auth` 구성은 수렴 또는 미리 보기에서 첫 번째 리소스의 프로바이더에 대해서만 전달됩니다. 제거와 두 번째 이후의 프로바이더는 프로바이더 문서 자체의 설정과 환경 변수에서 자격 증명을 확인합니다.
- 리소스가 보상 처리되었고 미완료 리소스가 없다고 보고하는 실패한 실행은 원장에 해당 키의 툼스톤을 남깁니다. 다시 수렴하기 전에 프로바이더에서 이전 리소스가 사라졌는지 확인하세요.
