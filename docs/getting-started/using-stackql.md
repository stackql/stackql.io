---
title: Using StackQL
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - cloud inventory
description: "Using StackQL: run queries in the interactive shell, set it up with a .stackqlrc file, or run them non-interactively with exec, inline or from an IQL input file."
image: "/img/stackql-featured-image.png"
---
See also:  
[[` exec `]](/command-line-usage/exec) [[` shell `]](/command-line-usage/shell)

StackQL has several usage modes, these include: the StackQL interactive shell, the StackQL command line using StackQL statements, or executing one or more StackQL statements in an input file (IQL file).  Each of the modes is described in more detail below:

- Using the StackQL Interactive Shell ([`stackql shell`](/command-line-usage/shell))
- Using the StackQL Command Line Utility ([`stackql exec`](/command-line-usage/exec))
- Using an Input File (IQL File) ([`stackql exec -i`](/command-line-usage/exec))

### Using the StackQL Interactive Shell {#using-the-stackql-interactive-shell}
The StackQL Shell provides an interactive programming environment for engineers to deploy and interact with cloud resources, as well as enabling interactive analysis (using [`SELECT`](/language-spec/select) statements) of their cloud environment.  The shell is functionally similar to the MySQL shell or other REPL (Read Evaluate Print Loop) shells.  The shell accepts valid StackQL statements, and returns results to the user.  Statements can span multiple lines and are executed once a semicolon terminator is entered.

The StackQL shell can be invoked using the `shell` command as shown below (see [StackQL Provider Registry](/providers) for information about provider authentication):

```shell
# Launching the StackQL Interactive Shell
stackql shell --auth="${AUTH}"
```
Once in a shell authenticated to a cloud provider, you can begin running StackQL queries (`SELECT` queries or DDL - Infrastructure as Code - operations).

By default the StackQL shell will return tabular results, however `json`, `jsonl`, `csv`, `text` and `otel` output formats are available using the `--output` flag, see [Output Modes](/getting-started/output-modes).  

### The `.stackqlrc` Initialization File {#the-stackqlrc-initialization-file}

Defaults for StackQL command options, such as the output format, can be set using the `.stackqlrc` initialization file.  If this file exists in the current directory used by the StackQL executable it will be automatically loaded, or alternatively can be referenced using the `--configfile` flag as shown below:

```shell
# Specifying an Initialization (.stackqlrc) File
./stackql shell --configfile /tmp/.stackqlrc
```

The file holds flag names and values.  A file whose name ends in `.toml`, `.yaml`, `.yml` or `.json` is read as one flat mapping of flag names to scalar values (from `v1.1.959`); any other name, including the default `.stackqlrc`, is read as a Java properties file with one `name=value` per line.  A flag given on the command line overrides the file, a `configfile` entry in the file is ignored, and a file that cannot be parsed stops StackQL at startup.  For example, `stackql.yaml`:

```yaml
output: json
http.response.pageLimit: 50
```

used as:

```shell
./stackql exec --configfile stackql.yaml "SELECT 1 AS x"
```

More information about command options is available in [Global Flags](/command-line-usage/global-flags).

### Using the StackQL Command Line Utility {#using-the-stackql-command-line-utility}
StackQL commands can be executed non-interactively using the exec command of the StackQL executable.  More than one command can be executed in a batch provided each discrete command is terminated with a semicolon (`;`).  Command flags, such as the `--output` flag, can be specified at the command line or using the `.stackqlrc` initialization file discussed previously.  

The output from the StackQL executable is sent to stdout on the system being used, this output can be parsed within a BASH or PowerShell script.  

An example of a Windows PowerShell script including a StackQL command is shown here:  

```shell
$gcp_project = "stackql-demo"
$gcp_zone = "australia-southeast1-a"
$env:GOOGLE_CREDENTIALS = Get-Content -Raw "C:\tmp\stackql-demo.json"

Write-Output "Selecting instances in ${gcp_zone}..."

$query = "`"select id, name, machineType `
			from google.compute.instances `
			where project = '${gcp_project}' `
			and zone = '${gcp_zone}';`""
$flags = "--output json"
$cmd = "stackql.exe exec"

$select = $cmd, $query, $flags -join " "

(iex $select | ConvertFrom-Json) | Out-GridView -Title 'StackQL Query Results'
```
The above PowerShell command demonstrates selecting Compute Engine instances displaying the output using `Out-GridView`.  

### Using an Input File (IQL File) {#using-an-input-file-iql-file}
StackQL input files can be used to execute several commands terminated by semicolons.  This is another option for non-interactive or batch infrastructure programming.  An input file is specified with the  `-i` or `--infile` option as shown below:

```shell
# create an iql file
echo "select id, name from google.compute.instances \
where project = 'stackql-demo' \
and zone = 'australia-southeast1-a'" > listinstances.iql
# execute an iql file
./stackql exec -i listinstances.iql \
--auth '{ "google": { "type": "service_account", "credentialsfilepath": "/mnt/c/tmp/stackql-demo.json" } }' \
--output json | jq '.[] | .name'
```