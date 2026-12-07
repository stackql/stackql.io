---
title: Output Modes
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - cloud inventory
description: "StackQL output modes: table, json, jsonl, csv, text and otel, how to select them, and what each emits for shell, exec and server use."
image: "/img/stackql-featured-image.png"
---
See also:  
[[` exec `]](/command-line-usage/exec) [[` shell `]](/command-line-usage/shell)

Results returned from StackQL queries can be formatted in tabular (table) format, as well as json, jsonl (newline delimited JSON), csv, text or otel (OpenTelemetry log records) format.  JSON, JSONL and CSV formats can be used to interchange data with other programs; the `otel` format ships a result set to an OpenTelemetry backend as a timestamped snapshot.  The desired output format is configured using the `--output` StackQL flag.

### Results and diagnostics {#results-and-diagnostics}

Results go to standard output, or to the file named by [`--outfile`](/command-line-usage/global-flags).  Diagnostics (errors, provider messages and sign-in prompts) go to standard error, or to the destination named by `--errfile`, which takes `stderr`, `stdout`, `/dev/null` or a file path.  `/dev/null` discards on every platform, Windows included, for both flags.  `--errfile` and `/dev/null` are available in StackQL releases from `v1.2.1028`.

Discarding diagnostics leaves a clean stream for tools such as `jq`, for example when empty provider responses produce messages that are of no interest:

```shell
stackql exec --output jsonl --errfile=/dev/null \
"select name, location from google.storage.buckets where project = 'stackql-demo'" | jq .
```

With `--errfile=/dev/null` an error is not shown either, so check the exit status in scripts.  [`AUTH LOGIN`](/language-spec/auth) writes its sign-in URL to the diagnostic destination, so do not discard diagnostics in a session that signs in.

The `jsonl` and `otel` formats write and flush each row as soon as it is complete, and from `v1.2.1028` so do `json`, `csv` and `text`, so a consumer reading the output sees a row before the next page of results is fetched.  The `table` format waits for the whole result, to size its columns.

### `table` Output Format {#table-output-format}
Results can be formatted in a table format using the `table` value for the `--output` parameter as shown below (this is the default value for the StackQL interactive shell):

```shell
stackql exec "select id, name from google.compute.instances \
where project = 'stackql-demo' \
and zone = 'australia-southeast1-a'" \
--auth '{ "google": { "type": "service_account", "credentialsfilepath": "stackql-demo.json" } }' --output table

|---------------------|-----------------|
|         ID          |      NAME       |
|---------------------|-----------------|
| 1257085253691867467 | demo-instance-1 |
|---------------------|-----------------|
| 2586731219281477960 | demo-instance-2 |
|---------------------|-----------------|
| 5584456226809282885 | demo-instance-3 |
|---------------------|-----------------|
```

### `json` Output {#json-output}
Results can be returned in JSON format using the `json` value for the `--output` parameter as shown below, this output format is useful if the results of a query need to be passed to an external process or script:

```shell
stackql exec "select id, name from google.compute.instances \
where project = 'stackql-demo' \
and zone = 'australia-southeast1-a'" \
--auth '{ "google": { "type": "service_account", "credentialsfilepath": "stackql-demo.json" } }' --output json

[{"id":"5584456226809282885","name":"demo-instance-3"}
,{"id":"1257085253691867467","name":"demo-instance-1"}
,{"id":"2586731219281477960","name":"demo-instance-2"}]
```

The whole result is written as one JSON array, however many batches the rows arrive in.  From `v1.2.1028` each object is written and flushed as its row arrives, and the array is closed when the result ends.  If the result stream fails partway, the rows read so far are written as one valid array and the error goes to stderr.  Releases up to `v1.0.888` could print several concatenated arrays for a provider query returning more than 100 rows.


### `jsonl` Output {#jsonl-output}
Results can be returned in newline delimited JSON (JSON Lines) format using the `jsonl` value for the `--output` parameter as shown below (`ndjson` is accepted as an alias).  Each row is written as a single JSON object on its own line and rows are flushed as they are written, making this output format useful for streaming results to line-oriented tools or piping large result sets to other programs:

```shell
stackql exec "select id, name from google.compute.instances \
where project = 'stackql-demo' \
and zone = 'australia-southeast1-a'" \
--auth '{ "google": { "type": "service_account", "credentialsfilepath": "stackql-demo.json" } }' --output jsonl

{"id":"5584456226809282885","name":"demo-instance-3"}
{"id":"1257085253691867467","name":"demo-instance-1"}
{"id":"2586731219281477960","name":"demo-instance-2"}
```


### `csv` Output {#csv-output}
Results can be returned in CSV format using the `csv` value for the `--output` parameter as shown below, this output format is useful for parsing results in Excel or providing a data interface to another system:

```shell
stackql exec "select id, name from google.compute.instances \
where project = 'stackql-demo' \
and zone = 'australia-southeast1-a'" \
--auth '{ "google": { "type": "service_account", "credentialsfilepath": "stackql-demo.json" } }' --output csv

id,name
1257085253691867467,demo-instance-1
2586731219281477960,demo-instance-2
5584456226809282885,demo-instance-3
```

If the result stream fails partway, or a later chunk of rows cannot be decoded, the header and the rows already completed are still written before the error is reported.  From `v1.2.1028` this includes the rows of the same chunk that were decoded before the failing row, and the `table` and `text` formats behave the same way.

#### Csv Output Example (with alternative delimiter) {#csv-output-example-with-alternative-delimiter}
An alternate delimiter can be specified for the `csv` output format using the `-d` switch as shown below:

```shell
stackql exec "select id, name from google.compute.instances \
where project = 'stackql-demo' \
and zone = 'australia-southeast1-a'" \
--auth '{ "google": { "type": "service_account", "credentialsfilepath": "stackql-demo.json" } }' --output csv -d "|"

id|name
1257085253691867467|demo-instance-1
2586731219281477960|demo-instance-2
5584456226809282885|demo-instance-3
```

### `text` Output {#text-output}
Results can be returned as plain text using the `text` value for the `--output` parameter.  Each row is written as its values joined by commas, preceded by a header row unless `-H` (`--hideheaders`) is set.  Unlike `csv`, values are not quoted or escaped and the `-d` delimiter is ignored, so a value that contains a comma or a double quote is written as it is:

```shell
stackql exec "SELECT 'a,b' AS letters, 'say \"hi\"' AS greeting" --output text

letters,greeting
a,b,say "hi"
```

With `--output csv` the same query returns `"a,b","say ""hi"""` as its data row.

### `otel` Output {#otel-output}
Results can be emitted as OpenTelemetry log records using the `otel` value for the `--output` parameter.  Each row is written as one OTLP/JSON `LogsData` object on its own line, flushed as it is written like `jsonl`, followed by one completion record for the statement.  This output format turns a query into a cloud configuration snapshot as telemetry: run an inventory query on a schedule, ship the records to an OTLP-capable backend (ClickHouse, Datadog, or an OpenTelemetry Collector in front of anything else), and answer "what does the estate look like now", "what changed since the last run", and "who has had which entitlement, and since when" there.  Available in StackQL releases from `v0.11.660`.

```shell
stackql exec "select id, name from google.compute.instances \
where project = 'stackql-demo' \
and zone = 'australia-southeast1-a'" \
--auth '{ "google": { "type": "service_account", "credentialsfilepath": "stackql-demo.json" } }' --output otel -f instances.otlp.jsonl
```

One row record, pretty-printed (the file holds each record on one line):

```json
{"resourceLogs":[{"resource":{"attributes":[
  {"key":"service.name","value":{"stringValue":"stackql"}},
  {"key":"service.version","value":{"stringValue":"0.11.660"}},
  {"key":"cloud.provider","value":{"stringValue":"gcp"}},
  {"key":"cloud.account.id","value":{"stringValue":"stackql-demo"}},
  {"key":"cloud.availability_zone","value":{"stringValue":"australia-southeast1-a"}}
]},"scopeLogs":[{"scope":{"name":"github.com/stackql/stackql/internal/stackql/output","version":"1.0.0"},
"logRecords":[{
  "timeUnixNano":"1788739200000000000","observedTimeUnixNano":"1788739203412000000",
  "severityNumber":9,"severityText":"INFO",
  "body":{"stringValue":"{\"id\":\"1257085253691867467\",\"name\":\"demo-instance-1\"}"},
  "attributes":[
    {"key":"id","value":{"stringValue":"1257085253691867467"}},
    {"key":"name","value":{"stringValue":"demo-instance-1"}},
    {"key":"stackql.snapshot.id","value":{"stringValue":"1e0d4a6c-4b0f-4b4e-9f7d-2a6c9a1f3b21"}},
    {"key":"stackql.query","value":{"stringValue":"select id, name from google.compute.instances where project = 'stackql-demo' and zone = 'australia-southeast1-a'"}},
    {"key":"stackql.query.hash","value":{"stringValue":"9c1d2e..."}},
    {"key":"stackql.provider","value":{"stringValue":"google"}},
    {"key":"stackql.service","value":{"stringValue":"compute"}},
    {"key":"stackql.resource","value":{"stringValue":"instances"}},
    {"key":"stackql.row.index","value":{"intValue":"0"}},
    {"key":"stackql.row.fingerprint","value":{"stringValue":"sha256:7f3a..."}}
  ],
  "traceId":"4bf92f3577b34da6a3ce929d0e0e4736","spanId":"a1b2c3d4e5f60718"
}],"schemaUrl":"https://opentelemetry.io/schemas/1.44.0"}],"schemaUrl":"https://opentelemetry.io/schemas/1.44.0"}]}
```

#### Snapshots {#snapshots}

One statement is one snapshot.  Every record of the statement carries the same `timeUnixNano` (the statement start time), the same `stackql.snapshot.id` and the same `spanId`, so as-of queries, diffs and latest-state queries work even though rows arrive across pages over several seconds; `observedTimeUnixNano` records when each record was actually written.  All statements of one invocation share a `traceId`, taken from a `TRACEPARENT` environment variable when one is set (the convention for CI pipelines) and generated otherwise.

The last record of a statement is the completion record: body `snapshot complete <provider.service.resource>`, with `stackql.snapshot.complete=true`, `stackql.rows_returned` and `stackql.duration_ms`.  It tells the backend the snapshot is whole, and a statement that returns no rows still emits it, so a resource that has disappeared shows up as drift rather than as silence.  A failed statement produces an `ERROR` record carrying `error.type` and `error.message` when StackQL runs with `--errorpresentation record`; by default errors go to stderr as for every other output format.

#### Record shape {#record-shape}

The body is the complete row as compact JSON, nested objects intact, and is the source of truth for the full document.  The attributes carry each column under its own name, typed where the value is a scalar (`stringValue`, `intValue`, `doubleValue`, `boolValue`); nested columns are carried as JSON strings, which is portable across backends whose default attribute schema is string-valued, and null columns are omitted.  The reserved `stackql.*` attributes are:

| Attribute | Record | Value |
|--|--|--|
|`stackql.snapshot.id`|all|UUID generated per statement execution|
|`stackql.query`|all|The submitted query text, verbatim|
|`stackql.query.hash`|all|SHA-256 of the query text; a cheaper series key than the SQL for a recurring job|
|`stackql.provider`, `stackql.service`, `stackql.resource`|all|The statement's primary table; omitted for joins and views that span tables|
|`stackql.row.index`|row|Zero-based position in the result set|
|`stackql.row.fingerprint`|row|`sha256:` of the canonical row JSON, so drift is one comparison per identity instead of a comparison over every attribute|
|`stackql.snapshot.complete`|completion|`true`|
|`stackql.rows_returned`|completion|Row count for the statement|
|`stackql.duration_ms`|completion|Wall-clock duration from statement start|

<br />

The emitted attribute set is a versioned interface: the instrumentation scope is `github.com/stackql/stackql/internal/stackql/output` at version `1.0.0`, and `schemaUrl` pins the stable conventions to `https://opentelemetry.io/schemas/1.44.0`.

No resource identity is inferred: the fingerprint is the value and the backend chooses the key (`id`, `arn`, `selfLink`, or a tuple of columns).  To track entitlements as entities, explode bindings to one row per principal and role in SQL; the telemetry follows the result grain.

#### Resource attributes {#resource-attributes}

The resource carries `service.name` (`stackql`, or the value of `OTEL_SERVICE_NAME`) and `service.version`, the OpenTelemetry cloud conventions where they can be derived from a single-table `SELECT` (`cloud.provider` from the provider; `cloud.account.id` from a `project` or `subscriptionId` equality in the `WHERE` clause; `cloud.region` from `region`; `cloud.availability_zone` from `zone`), and every pair in the standard `OTEL_RESOURCE_ATTRIBUTES` environment variable, so a pipeline step can stamp `deployment.environment`, a job name or account tags with no additional flags:

```shell
TRACEPARENT=00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01 \
OTEL_RESOURCE_ATTRIBUTES=deployment.environment=prod,stackql.job=gce-inventory \
stackql exec "select id, name from google.compute.instances \
where project = 'stackql-demo' and zone = 'australia-southeast1-a'" \
--auth '{ "google": { "type": "service_account", "credentialsfilepath": "stackql-demo.json" } }' --output otel -f instances.otlp.jsonl
```

#### Shipping the records {#shipping-the-records}

The file is one `LogsData` per line, the shape the OpenTelemetry Collector's `otlp_json_file` receiver ingests with no transform processor:

```yaml
receivers:
  otlp_json_file:
    include: [/var/lib/stackql/inventory/*.otlp.jsonl]
exporters:
  otlphttp:
    endpoint: https://otlp.example.com
service:
  pipelines:
    logs:
      receivers: [otlp_json_file]
      exporters: [otlphttp]
```

Each line is also a complete OTLP/JSON `LogsData` that an OTLP/HTTP `POST /v1/logs` endpoint accepts as a request body.  The built-in push exporter sends the same encoding but batches the records, as described below.

#### Pushing to an OTLP endpoint {#pushing-to-an-otlp-endpoint}

The records can be pushed straight to an OTLP/HTTP logs endpoint, as well as being written to the file or stdout, by configuring an exporter in the `--otel.config` flag, a JSON or YAML string like the other configuration flags (available in StackQL releases from `v0.12.732`):

```shell
stackql exec "select id, name from google.compute.instances \
where project = 'stackql-demo' and zone = 'australia-southeast1-a'" \
--auth '{ "google": { "type": "service_account", "credentialsfilepath": "stackql-demo.json" } }' --output otel -f instances.otlp.jsonl \
--otel.config '{ "exporter": { "endpoint": "http://clickstack.example:4318/v1/logs", "headers": { "authorization": "'"$CLICKSTACK_INGESTION_KEY"'" } } }'
```

| Key | Purpose |
|--|--|
|`exporter.endpoint`|Full URL of the logs endpoint, for example `http://localhost:4318/v1/logs`; required to enable the exporter|
|`exporter.headers`|Request headers sent with every export, typically an ingestion token or API key|
|`exporter.timeout_ms`|Request timeout in milliseconds, default `10000`|
|`exporter.batch_size`|Records per request, default `512`|

<br />

Each statement is one batch: its row records and completion record are sent as a single OTLP/JSON `LogsData` (one resource and scope envelope, one entry in `logRecords` per record), and a large result set is split into requests of at most `batch_size` records as the rows stream, with the final request following the completion record.  `429` and `5xx` responses and connection failures are retried up to four attempts with a doubling backoff from 500ms, honouring a delay-seconds `Retry-After` header (capped at 30 seconds) when the server sends one; other errors are not retried.  The file or stream is written regardless, so a failed push leaves a local copy and an error line on stderr.  The exporter speaks OTLP/JSON over HTTP; an endpoint that only accepts protobuf needs a Collector in front of it.

No `OTEL_EXPORTER_OTLP_*` environment variables are read; every exporter setting comes from `--otel.config`.  A malformed `--otel.config` value, or an `exporter` object without an `endpoint`, fails startup.

This targets ClickStack's OTLP intake (`http://<host>:4318/v1/logs`, header `authorization: <ingestion API key>`), the OTLP receiver of a Datadog Agent or the Datadog OTLP intake (`dd-api-key: <key>`), and any OpenTelemetry Collector `otlp` receiver.  See [OTel Backend Recipes](/getting-started/otel-recipes) for the inventory, drift and entitlement queries on the receiving side.
