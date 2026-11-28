---
title: 트랜잭션
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - 트랜잭션
  - begin
  - commit
  - rollback
  - 보상
description: "StackQL의 BEGIN, COMMIT, ROLLBACK: 롤백 시 생성될 리소스를 폐기하거나 삭제하도록 프로바이더 INSERT 문을 그룹화하며, 영구 저널, 복구, 세션별 구성을 지원합니다."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

프로바이더 문을 그룹화하여 함께 커밋하거나, 생성된 리소스를 삭제하여 롤백합니다. StackQL `v1.1.959` 이상에서 사용할 수 있습니다.

참고 항목:  
[[` INSERT `]](/language-spec/insert) [[` SET `]](/language-spec/set) [[ 네이티브 IaC(미리 보기) ]](/getting-started/native-iac) [[ 전역 플래그 ]](/command-line-usage/global-flags)

* * *

## 구문 {#syntax}

*beginStatement::=*

<RailroadDiagram
type="begin"
/>

*commitStatement::=*

<RailroadDiagram
type="commit"
/>

*rollbackStatement::=*

<RailroadDiagram
type="rollback"
/>

&nbsp;  
&nbsp;  

```sql
{ BEGIN | START TRANSACTION };
COMMIT;
ROLLBACK;
```

클라우드 API에는 자체 트랜잭션이 없으므로 StackQL은 트랜잭션을 보상 방식으로 구현합니다. 트랜잭션 내의 모든 프로바이더 변경 작업은 영구 저널에 기록되며, `ROLLBACK` 문은 프로바이더가 선언한 역작업(생성의 경우 삭제)을 호출하여 실행된 변경 작업을 되돌립니다. 이는 데이터베이스 격리가 아닙니다. 다른 클라이언트는 프로바이더가 각 변경 사항을 적용하는 즉시 이를 볼 수 있으며, SQL 백엔드에 대해서도 격리를 에뮬레이션하지 않습니다.

`v1.1.959`부터 모든 트랜잭션은 별도의 구성 없이 엔진의 `omnisdk` 트랜잭션 지원 기능으로 실행됩니다. 이전의 트랜잭션 코디네이터와 `--acid` 플래그는 이 릴리스에서 제거되었습니다.

## 동작 {#behaviour}

기본 `lazy`(지연) 모드에서는 트랜잭션 내의 변경 작업이 전송되지 않고 큐에 추가되며, `ROLLBACK` 문은 큐를 폐기합니다. 따라서 다음 문은 프로바이더에 아무것도 전송하지 않습니다.

```sql
BEGIN;
INSERT INTO google.compute.networks (project, data__name, data__autoCreateSubnetworks)
SELECT 'my-project', 'txn-network-01', false;
ROLLBACK;
```

```
transaction begun: Y2JI4I55B3LQLDIFFS2VUCYNT5
mutating statement queued
Rollback OK
```

- `BEGIN` 문은 `transaction begun: <id>` 메시지를 출력하고, 큐에 추가된 변경 작업은 `mutating statement queued` 메시지를, `COMMIT` 문은 `transaction committed` 메시지를, `ROLLBACK` 문은 `Rollback OK` 메시지를 출력합니다.
- 생성 작업만 커밋할 수 있습니다. 즉, `inverse` 선언에 삭제 메서드와 생성된 리소스를 식별하는 응답 필드가 지정된 프로바이더 메서드를 통한 `INSERT` 문만 커밋할 수 있습니다. `UPDATE`, `DELETE`, `REPLACE` 및 기타 변경 작업과 역작업이 선언되지 않은 메서드를 통한 `INSERT` 문은 프로바이더에 아무것도 전송되기 전에 실패합니다. 실패 시점은 `lazy` 모드에서는 `COMMIT` 시점이고, `eager`(즉시) 모드에서는 실행 시점입니다. 역작업 선언은 새로운 기능이며 게시된 대부분의 프로바이더 메서드에는 아직 선언이 없으므로, 트랜잭션에 의존하기 전에 해당 프로바이더를 확인하세요. 프로바이더 작성자는 [StackQL 프로바이더 개발](/developers/developing-stackql-providers#transaction-inverses)에 설명된 대로 역작업을 선언합니다.
- `lazy` 모드에서는 큐에 추가된 변경 작업이 `COMMIT` 시점에 전송됩니다. 읽기나 `RETURNING` 절이 있는 문은 큐에 추가된 변경 작업의 결과를 볼 수 있도록 먼저 해당 작업을 전송합니다. `eager` 모드에서는 각 변경 작업이 실행될 때 전송되며, `ROLLBACK` 문은 이미 생성된 리소스를 삭제합니다. 모드는 [`$.transaction`](#transaction-configuration) 또는 [`--session`](/command-line-usage/global-flags) 플래그의 `rollback_type` 키로 설정합니다(기본값인 `nop` 값은 `lazy` 모드를, `eager` 값은 `eager` 모드를 선택합니다).
- 트랜잭션 내에서는 처음 실패한 문에서 배치가 종료됩니다. 구문 오류나 로컬 DDL 문(`CREATE TABLE`, `CREATE VIEW`, `CREATE MATERIALIZED VIEW`)은 거부되며 트랜잭션을 중단시킵니다. 이후 `ROLLBACK` 문을 실행할 때까지 `COMMIT` 문은 거부됩니다. 트랜잭션 밖에서는 로컬 DDL이 이전과 같이 동작합니다.
- `SET`, `UNSET` 및 프로바이더 읽기나 생성이 아닌 기타 문은 트랜잭션 내에서 `statement cannot execute inside a provider transaction` 오류와 함께 거부됩니다. 세션은 `BEGIN` 문 전에 구성하세요.
- 중첩 트랜잭션은 거부되며, 열린 트랜잭션 없이 실행한 `COMMIT` 또는 `ROLLBACK` 문은 `no active provider transaction` 오류로 실패합니다.
- 트랜잭션 내의 문이 실패하면 `stackql exec` 명령은 상태 `1`로 종료됩니다.
- 읽기 커서는 `COMMIT` 또는 `ROLLBACK` 문 전에 모두 소비해야 합니다. 트랜잭션을 암시적으로 여는 PostgreSQL 클라이언트(SQLAlchemy, psycopg)에서 로컬 DDL을 실행하려면 `AUTOCOMMIT` 연결이 필요합니다.

저널과 트랜잭션 레코드는 `<approot>/iac` 아래에 [네이티브 IaC](/getting-started/native-iac#ledger-and-state-location) 상태와 함께 보관됩니다. 트랜잭션 레코드는 `ledger/<collection>/.transactions/`에, 저널은 `journal/txn-<id>.jsonl`에 보관됩니다.

## 트랜잭션 상태 {#transaction-status}

`stackql_preview.txn.status` 관계는 열린 트랜잭션의 `id`, `status`, `version`, `pending` 변경 작업(JSON 배열)을 반환하며, 조건자를 받지 않습니다.

```sql
BEGIN;
SELECT * FROM stackql_preview.txn.status;
ROLLBACK;
```

```
transaction begun: SHFQN2KCDNFPWNN6XXWPC22KX4
|----------------------------|--------|---------|---------|
|             id             | status | version | pending |
|----------------------------|--------|---------|---------|
| SHFQN2KCDNFPWNN6XXWPC22KX4 | active |       4 | null    |
|----------------------------|--------|---------|---------|
Rollback OK
```

## 트랜잭션 구성 {#transaction-configuration}

기본적으로 트랜잭션은 IaC 상태 루트의 `sql` 컬렉션을 사용합니다. `SET "$.transaction"` 문은 세션의 다음 트랜잭션에 대한 구성을 대체합니다. 값은 완전한 JSON 객체여야 하고 `collection` 키가 필요하며, 트랜잭션이 열려 있는 동안에는 변경할 수 없습니다.

```sql
SET "$.transaction" = '{"collection": "demo", "mode": "lazy"}';
BEGIN;
SELECT * FROM stackql_preview.txn.status;
COMMIT;
```

| 키 | 설명 |
|--|--|
| `collection` | 필수입니다. 트랜잭션이 리소스를 기록하는 원장 컬렉션입니다. |
| `state` | 네이티브 IaC와 마찬가지로 IaC 상태 루트 아래에 있는 선택적 디렉터리입니다. |
| `mode` | `lazy` 또는 `eager`이며, `rollback_type`보다 우선합니다. |
| `keys`, `targets` | 명시적 리소스 주소 지정입니다. `targets`는 관계를 해당 리소스 키, ID 필드, 주소 지정 매개 변수에 매핑합니다(예: `{"aws.ec2.vpcs": {"key": "vpc", "identity": "VpcId", "addressed_by": "VpcId"}}`). 생성된 리소스의 ID를 프로바이더가 선언한 역작업에서 도출할 수 없는 경우에만 필요합니다. |
| `lease_seconds` | 컬렉션에 대해 보유하는 임대입니다. 기본값은 `300`입니다. |
| `timeout_seconds` | 최대 실행 수명입니다. 기본값은 `900`입니다. |
| `resume_id` | 재개할 이전 트랜잭션의 ID입니다. [복구](#recovery)를 참조하세요. |

<br/>

`UNSET "$.transaction"` 문은 기본값을 복원합니다. 프로바이더 별칭(`$.providers`)은 트랜잭션 내에서 사용할 수 없습니다.

## 복구 {#recovery}

트랜잭션이 열린 상태로 프로세스가 종료되면 트랜잭션이 저널에 남으며, 해당 임대는 `lease_seconds` 후에 만료됩니다. 트랜잭션을 마치려면 다시 연결하고, `resume_id`와 함께 같은 컬렉션과 상태를 설정한 다음 `BEGIN` 문을 실행합니다. 다른 작업보다 먼저 상태를 읽은 다음 `COMMIT` 또는 `ROLLBACK` 문을 실행하세요.

```sql
SET "$.transaction" = '{"collection": "demo", "resume_id": "SHFQN2KCDNFPWNN6XXWPC22KX4"}';
BEGIN;
SELECT * FROM stackql_preview.txn.status;
ROLLBACK;
```

먼저 이전 프로세스를 중지하거나 격리하세요. 임대로는 이미 진행 중인 프로바이더 요청을 차단할 수 없습니다. 닫힌 트랜잭션 ID는 재개할 수 없습니다.

변경 작업의 결과가 불확실하면 프로바이더의 상태를 확인한 다음 `stackql_preview.txn.recover` 관계로 기록합니다. 이때 상태에서 가져온 트랜잭션 `version`과, `key`, `outcome`(`applied` 또는 `absent`), 관찰된 리소스 `version`, 적용된 생성의 경우 확인된 `identity`로 구성된 `resources` JSON 배열, 그리고 `continue`를 전달합니다. 이 값이 `'true'`이면 문이 완료되었음을 증명하고, `'false'`이면 이후 롤백을 위해 문을 중단합니다. 복구는 프로바이더 요청을 보내지 않습니다.

```sql
SELECT * FROM stackql_preview.txn.recover
WHERE version = '7'
  AND resources = '[{"key": "item", "outcome": "applied", "version": "2", "identity": "id-0123"}]'
  AND continue = 'false';
ROLLBACK;
```

## 권한 {#permissions}

[액세스 관리](/command-line-usage/access-management)가 활성화된 경우 `BEGIN`, `COMMIT`, `ROLLBACK` 문에는 각각 `host/sql/begin`, `host/sql/commit`, `host/sql/rollback`에 대한 `execute` 권한이 필요하며, 트랜잭션 내의 모든 작업에 소유권 및 권한 검사가 적용됩니다. 액세스 관리를 사용하지 않으면 열린 트랜잭션은 해당 세션에 바인딩되지만, 영구 트랜잭션 ID가 사용자의 소유권을 설정하지는 않습니다.
