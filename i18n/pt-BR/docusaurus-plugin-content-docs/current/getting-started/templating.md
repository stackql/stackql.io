---
title: Criar templates de infraestrutura
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventário de nuvem
description: "Gerar templates INSERT para qualquer recurso com SHOW INSERT no StackQL, completos ou só com os parâmetros obrigatórios, como ponto de partida para definir infraestrutura."
image: "/img/stackql-featured-image.png"
---
Veja também:  
[[` exec `]](/command-line-usage/exec) [[` INSERT `]](/language-spec/insert) [[` SHOW `]](/language-spec/show) [[ Usar variáveis ]](/getting-started/variables)

Os recursos na nuvem são implantados com o StackQL por meio de instruções `INSERT`.  Os templates `INSERT` para diferentes recursos na nuvem podem ser gerados com o comando `SHOW INSERT`.

### Gerar um template `INSERT` com o comando `SHOW INSERT` {#generating-an-insert-template-using-the-show-insert-command}

Veja aqui um exemplo de geração de um template:

```sql
SHOW INSERT INTO google.compute.addresses;
```
Isso pode ser executado pelo `shell` ou com um comando `exec`, como mostrado aqui:

```shell
./stackql exec 'show insert into google.compute.addresses' --output text --hideheaders
```

*__Retorna:__*  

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

A saída começa com um bloco de dados `jsonnet` inline cujos placeholders `<< name >>` marcam os valores a serem fornecidos, seguido da instrução `INSERT`, cujas referências `{{ .name }}` leem esses valores a partir da raiz dos dados do template.  As versões até a `v1.0.888` escreviam as referências como `{{ .values.name }}`.

> Esse template pode então ser usado com um arquivo de dados `json` ou `jsonnet` para fornecer valores em tempo de execução; para obter mais informações, consulte [Usar variáveis](/getting-started/variables).

### Gerar um template `INSERT` somente com os parâmetros obrigatórios {#generating-an-insert-template-with-only-required-parameters}

Para gerar um template `INSERT` do StackQL somente com os atributos obrigatórios, use a dica de consulta `/*+ REQUIRED */`, como mostrado aqui:

```sql
SHOW INSERT /*+ REQUIRED */ INTO google.compute.instances;
```
Isso pode ser executado pelo `shell` ou com um comando `exec`, como mostrado aqui:

```shell
./stackql exec 'show insert /*+ REQUIRED */ into google.compute.instances' --output text -H
```

*__Retorna:__*  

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
