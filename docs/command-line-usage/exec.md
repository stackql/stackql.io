---
title: exec
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - cloud inventory
description: "The stackql exec command runs one StackQL statement or a script of statements, with flags for output format, authentication and the provider registry."
image: "/img/stackql-featured-image.png"
---

Command used to run a StackQL query, either as a statement or as a batch of statements from a StackQL script (IQL File).  

* * * 

### Syntax {#syntax}

`stackql exec [query] [flags]`

* * *

### Arguments {#arguments}

| Argument | Description | Example |
|--|--|--|
|`query`|StackQL query to be performed<br/>or command to be executed | `"SELECT * FROM google.compute.instances`<br/>`WHERE project = 'myproject' AND zone = 'us-east1-b'"`<br/>_Note that the query must be enclosed in single or double quotes_ |    


### Flags {#flags}

| Flag | Description |
|--|--|
|<span class="nowrap">`-o`</span><br/><span class="nowrap">`--output`</span>|Output mode, valid values include: `table` (default), `json`, `jsonl` (newline delimited JSON, `ndjson` is accepted as an alias), `csv`, `text` and `otel` (OpenTelemetry log records, see [Output Modes](/getting-started/output-modes#otel-output)), example: `--output jsonl` |
|<span class="nowrap">`-i`</span><br/><span class="nowrap">`--infile`</span>|Run query from the specified file if required, if specified any query provided as an argument will be ignored, example: `--infile myquery.iql` |
|<span class="nowrap">`-q`</span><br/><span class="nowrap">`--iqldata`</span>|Source data for the command using a `json` or `jsonnet` file, example: `--iqldata vars.jsonnet`|
|<span class="nowrap">`--dryrun`</span>|Dry run flag; preprocessor only will run and output will be returned |
|<span class="nowrap">`--var`</span>|External variables (can be environment vars or secrets) sourced by jsonnet files specified using the `--iqldata` flag, example `--var region=${AWS_REGION}`|
|<span class="nowrap">`-f`</span><br/><span class="nowrap">`--outfile`</span>|File to output results to if required (default behavior is to output results to the console only), example `--outfile myoutput.csv`|
|<span class="nowrap">`-h`</span><br/><span class="nowrap">`--help`</span>|Print help information|
|<span class="nowrap">`-v`</span><br/><span class="nowrap">`--verbose`</span>|Run queries in verbose mode with additional output sent to stdout, if the `-f` option is selected this additional logging information will be written to the output file along with the query results|
<br/>
<br/>
> see [Global Flags](/command-line-usage/global-flags) for additional options


* * *

### Examples {#examples}

Output query results to the console in table format:
```shell
stackql exec "SHOW services IN google"
```

Output query results to the console in json format:
```shell
stackql exec "SHOW services IN google" -o json
```

Output query results to a file in json format:
```shell
stackql exec "SHOW services IN google" -o json -f services.json
```

Execute query from an input file (IQL File) outputting the results to a file in json format:
```shell
stackql exec -i getservices.iql -o json -f services.json
```

* * *

### Exit status {#exit-status}

`exec` exits with status `0` once the input has been processed; errors from individual statements are written to the console, so scripts should inspect the output.  From `v1.0` it exits with status `1` when a [`SET`](/language-spec/set) or [`UNSET`](/language-spec/unset) configuration statement fails, when a [native IaC](/getting-started/native-iac) statement reports a failed or outstanding resource, or, with [access management](/command-line-usage/access-management) enabled, when any statement fails or is refused.  From `v1.1.959` it also exits with status `1` when a statement inside a [transaction](/language-spec/transactions) fails, and when the [`--configfile`](/command-line-usage/global-flags) file cannot be parsed.
