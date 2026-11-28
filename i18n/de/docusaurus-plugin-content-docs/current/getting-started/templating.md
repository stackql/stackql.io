---
title: Infrastrukturvorlagen erstellen
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - Cloud-Inventar
description: "INSERT-Vorlagen für jede Ressource mit SHOW INSERT in StackQL erzeugen, vollständig oder nur mit erforderlichen Parametern, als Ausgangspunkt für Infrastrukturdefinitionen."
image: "/img/stackql-featured-image.png"
---
Siehe auch:  
[[` exec `]](/command-line-usage/exec) [[` INSERT `]](/language-spec/insert) [[` SHOW `]](/language-spec/show) [[ Variablen verwenden ]](/getting-started/variables)

Cloud-Ressourcen werden mit StackQL über `INSERT`-Anweisungen bereitgestellt.  `INSERT`-Vorlagen für verschiedene Cloud-Ressourcen erzeugen Sie mit dem Befehl `SHOW INSERT`.

### Eine `INSERT`-Vorlage mit dem Befehl `SHOW INSERT` erzeugen {#generating-an-insert-template-using-the-show-insert-command}

Ein Beispiel für das Erzeugen einer Vorlage sehen Sie hier:

```sql
SHOW INSERT INTO google.compute.addresses;
```
Dies kann über die `shell` oder mit einem `exec`-Befehl ausgeführt werden, wie hier gezeigt:

```shell
./stackql exec 'show insert into google.compute.addresses' --output text --hideheaders
```

*__Rückgabe:__*  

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

Die Ausgabe beginnt mit einem eingebetteten `jsonnet`-Datenblock, dessen Platzhalter `<< name >>` die zu liefernden Werte markieren, gefolgt von der `INSERT`-Anweisung, deren Verweise `{{ .name }}` diese Werte aus der Wurzel der Vorlagendaten lesen.  Releases bis `v1.0.888` schrieben die Verweise als `{{ .values.name }}`.

> Diese Vorlage kann dann zusammen mit einer `json`- oder `jsonnet`-Datendatei verwendet werden, um Werte zur Laufzeit zu liefern; weitere Informationen finden Sie unter [Variablen verwenden](/getting-started/variables).

### Eine `INSERT`-Vorlage nur mit erforderlichen Parametern erzeugen {#generating-an-insert-template-with-only-required-parameters}

Um eine StackQL-`INSERT`-Vorlage nur mit Pflichtattributen zu erzeugen, verwenden Sie den Abfragehinweis `/*+ REQUIRED */`, wie hier gezeigt:

```sql
SHOW INSERT /*+ REQUIRED */ INTO google.compute.instances;
```
Dies kann über die `shell` oder mit einem `exec`-Befehl ausgeführt werden, wie hier gezeigt:

```shell
./stackql exec 'show insert /*+ REQUIRED */ into google.compute.instances' --output text -H
```

*__Rückgabe:__*  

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
