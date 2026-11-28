---
title: 인프라 템플릿 생성
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 클라우드 인벤토리
description: "StackQL의 SHOW INSERT로 모든 리소스에 대해 전체 또는 필수 매개 변수만 포함한 INSERT 템플릿을 생성하여 인프라 정의의 시작점으로 사용합니다."
image: "/img/stackql-featured-image.png"
---
참고 항목:  
[[` exec `]](/command-line-usage/exec) [[` INSERT `]](/language-spec/insert) [[` SHOW `]](/language-spec/show) [[ 변수 사용 ]](/getting-started/variables)

StackQL에서는 `INSERT` 문을 사용하여 클라우드 리소스를 배포합니다. 다양한 클라우드 리소스의 `INSERT` 템플릿은 `SHOW INSERT` 명령을 사용하여 생성할 수 있습니다.

### `SHOW INSERT` 명령을 사용한 `INSERT` 템플릿 생성 {#generating-an-insert-template-using-the-show-insert-command}

다음은 템플릿을 생성하는 예입니다.

```sql
SHOW INSERT INTO google.compute.addresses;
```
이 명령은 다음과 같이 `shell`에서 실행하거나 `exec` 명령을 사용하여 실행할 수 있습니다.

```shell
./stackql exec 'show insert into google.compute.addresses' --output text --hideheaders
```

*__반환 결과:__*  

```sql
<<<jsonnet
{
   project: << project >>,
   region: << region >>,
   data__address:    << data__address >>,
   data__addressType:    << data__addressType >>,
   data__description:    << data__description >>,
   data__ipCollection:    << data__ipCollection >>,
   data__ipVersion:    << data__ipVersion >>,
   data__ipv6EndpointType:    << data__ipv6EndpointType >>,
   data__labelFingerprint:    << data__labelFingerprint >>,
   data__labels:    << data__labels >>,
   data__name:    << data__name >>,
   data__network:    << data__network >>,
   data__networkTier:    << data__networkTier >>,
   data__prefixLength:    << data__prefixLength >>,
   data__purpose:    << data__purpose >>,
   data__selfLink:    << data__selfLink >>,
   data__subnetwork:    << data__subnetwork >>,
   data__users:    [ << data__users[0] >> ]
}
>>>
INSERT INTO google.compute.addresses(
  project,
  region,
  data__address,
  data__addressType,
  data__description,
  data__ipCollection,
  data__ipVersion,
  data__ipv6EndpointType,
  data__labelFingerprint,
  data__labels,
  data__name,
  data__network,
  data__networkTier,
  data__prefixLength,
  data__purpose,
  data__selfLink,
  data__subnetwork,
  data__users
)
SELECT
  '{{ .project }}',
  '{{ .region }}',
  '{{ .data__address }}',
  '{{ .data__addressType }}',
  '{{ .data__description }}',
  '{{ .data__ipCollection }}',
  '{{ .data__ipVersion }}',
  '{{ .data__ipv6EndpointType }}',
  '{{ .data__labelFingerprint }}',
   {{ .data__labels }},
  '{{ .data__name }}',
  '{{ .data__network }}',
  '{{ .data__networkTier }}',
   {{ .data__prefixLength }},
  '{{ .data__purpose }}',
  '{{ .data__selfLink }}',
  '{{ .data__subnetwork }}',
  '[ "{{ .data__users[0] }}" ]'
;
```

출력은 인라인 `jsonnet` 데이터 블록으로 시작하며, 이 블록의 `<< name >>` 자리 표시자는 제공할 값을 나타냅니다. 그 뒤에 오는 `INSERT` 문의 `{{ .name }}` 참조는 템플릿 데이터의 루트에서 해당 값을 읽습니다. `v1.0.888`까지의 릴리스는 참조를 `{{ .values.name }}` 형식으로 작성했습니다.

> 그런 다음 이 템플릿을 `json` 또는 `jsonnet` 데이터 파일과 함께 사용하여 런타임에 값을 제공할 수 있습니다. 자세한 내용은 [변수 사용](/getting-started/variables)을 참조하세요.

### 필수 매개 변수만 포함한 `INSERT` 템플릿 생성 {#generating-an-insert-template-with-only-required-parameters}

필수 속성만 포함한 StackQL `INSERT` 템플릿을 생성하려면 다음과 같이 `/*+ REQUIRED */` 쿼리 힌트를 사용하세요.

```sql
SHOW INSERT /*+ REQUIRED */ INTO google.compute.instances;
```
이 명령은 다음과 같이 `shell`에서 실행하거나 `exec` 명령을 사용하여 실행할 수 있습니다.

```shell
./stackql exec 'show insert /*+ REQUIRED */ into google.compute.instances' --output text -H
```

*__반환 결과:__*  

```sql
<<<jsonnet
{
   project: << project >>,
   zone: << zone >>
}
>>>
INSERT INTO google.compute.instances(
  project,
  zone
)
SELECT
  '{{ .project }}',
  '{{ .zone }}'
;
```
