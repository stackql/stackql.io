---
title: Создание шаблонов инфраструктуры
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - инвентаризация облачных ресурсов
description: "Создание шаблонов INSERT для любого ресурса с помощью SHOW INSERT в StackQL, со всеми или только обязательными параметрами, как основы для определений инфраструктуры."
image: "/img/stackql-featured-image.png"
---
См. также:  
[[` exec `]](/command-line-usage/exec) [[` INSERT `]](/language-spec/insert) [[` SHOW `]](/language-spec/show) [[ Использование переменных ]](/getting-started/variables)

Облачные ресурсы развертываются с помощью StackQL инструкциями `INSERT`.  Шаблоны `INSERT` для разных облачных ресурсов можно сгенерировать командой `SHOW INSERT`.

### Генерация шаблона `INSERT` с помощью команды `SHOW INSERT` {#generating-an-insert-template-using-the-show-insert-command}

Здесь показан пример генерации шаблона:

```sql
SHOW INSERT INTO google.compute.addresses;
```
Эту инструкцию можно выполнить в `shell` или с помощью команды `exec`, как показано здесь:

```shell
./stackql exec 'show insert into google.compute.addresses' --output text --hideheaders
```

*__Возвращает:__*  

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

Вывод начинается со встроенного блока данных `jsonnet`, заполнители `<< name >>` в котором отмечают значения, которые нужно указать, а за ним следует инструкция `INSERT`, ссылки `{{ .name }}` в которой читают эти значения из корня данных шаблона.  Выпуски до `v1.0.888` включительно записывали ссылки в виде `{{ .values.name }}`.

> Затем этот шаблон можно использовать вместе с файлом данных `json` или `jsonnet`, чтобы передавать значения во время выполнения; подробнее см. [Использование переменных](/getting-started/variables).

### Генерация шаблона `INSERT` только с обязательными параметрами {#generating-an-insert-template-with-only-required-parameters}

Чтобы сгенерировать шаблон StackQL `INSERT` только с обязательными атрибутами, используйте подсказку запроса `/*+ REQUIRED */`, как показано здесь:

```sql
SHOW INSERT /*+ REQUIRED */ INTO google.compute.instances;
```
Эту инструкцию можно выполнить в `shell` или с помощью команды `exec`, как показано здесь:

```shell
./stackql exec 'show insert /*+ REQUIRED */ into google.compute.instances' --output text -H
```

*__Возвращает:__*  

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
