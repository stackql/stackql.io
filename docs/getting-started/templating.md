---
title: Creating Infrastructure Templates
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - cloud inventory
description: "Generate INSERT templates for any resource with SHOW INSERT in StackQL, full or required parameters only, as the starting point for infrastructure definitions."
image: "/img/stackql-featured-image.png"
---
See also:  
[[` exec `]](/command-line-usage/exec) [[` INSERT `]](/language-spec/insert) [[` SHOW `]](/language-spec/show) [[ Using Variables ]](/getting-started/variables)

Cloud resources are deployed with StackQL using `INSERT` statements.  `INSERT` templates for different cloud resources can be generated using the `SHOW INSERT` command.

### Generating an `INSERT` template using the `SHOW INSERT` command {#generating-an-insert-template-using-the-show-insert-command}

An example of generating a template is shown here:

```sql
SHOW INSERT INTO google.compute.addresses;
```
This can be run through the `shell` or using an `exec` command as shown here:

```shell
./stackql exec 'show insert into google.compute.addresses' --output text --hideheaders
```

*__Returns :__*  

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

The output starts with an inline `jsonnet` data block whose `<< name >>` placeholders mark the values to supply, followed by the `INSERT` statement, whose `{{ .name }}` references read those values from the root of the template data.  Releases up to `v1.0.888` wrote the references as `{{ .values.name }}`.

> This template can then be used along with a `json` or `jsonnet` data file to supply values at run time; for more information see [Using Variables](/getting-started/variables).

### Generating an `INSERT` template with only required parameters {#generating-an-insert-template-with-only-required-parameters}

To generate a StackQL `INSERT` template with only mandatory attributes use the `/*+ REQUIRED */` query hint as shown here:

```sql
SHOW INSERT /*+ REQUIRED */ INTO google.compute.instances;
```
This can be run through the `shell` or using an `exec` command as shown here:

```shell
./stackql exec 'show insert /*+ REQUIRED */ into google.compute.instances' --output text -H
```

*__Returns :__*  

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
