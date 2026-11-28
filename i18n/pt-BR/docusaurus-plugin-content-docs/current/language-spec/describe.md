---
title: DESCRIBE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventário de nuvem
description: "DESCRIBE no StackQL: listar os campos de um recurso, ou os parâmetros e o tipo de retorno de um método específico, antes de consultá-lo ou modificá-lo."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';
import Tabs from '@theme/Tabs';
import TabItem from '@theme/TabItem';

Descreve um recurso ou um método específico de um recurso.

Veja também:
[[ Hierarquia de recursos do StackQL ]](/getting-started/resource-hierarchy)

* * *

## Sintaxe {#syntax}

*describeStatement::=*

<RailroadDiagram
type="describe"
/>

&nbsp;
&nbsp;

```sql
DESCRIBE [ METHOD ] [ EXTENDED ] <multipartIdentifier> ;
DESC [ EXTENDED ] <multipartIdentifier> ;
```

`DESC` é aceito como alias de `DESCRIBE` ao descrever um recurso; `DESCRIBE METHOD` exige a palavra-chave completa.

## Resposta {#response}

<Tabs
  defaultValue="describe-resource"
  values={[
    { label: 'DESCRIBE', value: 'describe-resource', },
    { label: 'DESCRIBE METHOD', value: 'describe-method', },
  ]
}>
<TabItem value="describe-resource">

| Coluna | Descrição |
| --- | --- |
| `name` | Nome do campo |
| `type` | Tipo de dados (`string`, `integer`, `boolean`, `number`, `object`, `array`) |
| `description` | Descrição do campo (se `EXTENDED` for informado) |

</TabItem>
<TabItem value="describe-method">

| Coluna | Descrição |
| --- | --- |
| `name` | Nome do campo |
| `type` | Tipo de dados (`string`, `integer`, `boolean`, `number`, `object`, `array`) |
| `param_type` | `input_required`, `input_optional` ou `output` |
| `shape` | Um objeto JSON que descreve o campo: `type` e, onde se aplicarem, `format`, `enum`, `wire_name` (o nome que a própria API dá ao campo), `child_count`, `properties`, `required` e `items`.  Objetos e arrays aninhados são expandidos em um nível; um nó cujo esquema continua traz `truncated: true`.  Com `EXTENDED`, também `description` |
| `description` | Descrição do campo (se `EXTENDED` for informado) |

</TabItem>
</Tabs>

* * *

## Exemplos {#examples}

### Instrução `DESCRIBE` básica {#basic-describe-statement}
Execute uma instrução `DESCRIBE` básica para listar os campos de um recurso a partir de uma sessão autenticada.

```sql
-- Show the available fields in a Compute Engine resource
DESCRIBE google.compute.instances;
```

### Instrução `DESCRIBE` estendida {#extended-describe-statement}
Execute uma instrução `DESCRIBE` estendida para listar os campos de um recurso e suas descrições a partir de uma sessão autenticada.

```sql
-- Show the available fields in a Compute Engine resource
DESCRIBE EXTENDED google.compute.instances;
```

### Alias `DESC` {#desc-alias}
`DESC` é a forma abreviada de `DESCRIBE` para um recurso, com ou sem `EXTENDED`. Ele é tratado como uma instrução somente leitura em todos os lugares em que `DESCRIBE` é, incluindo a ferramenta `run_select_query` do servidor MCP nos modos `read_only` e `safe`.

```sql
-- Same result as DESCRIBE EXTENDED google.compute.instances
DESC EXTENDED google.compute.instances;
```

### Instrução `DESCRIBE METHOD` básica {#basic-describe-method-statement}
Inspecione um único método de um recurso. O resultado inclui os parâmetros de entrada e os campos da resposta, com o primeiro nível da estrutura aninhada representado na coluna `shape`.  A partir da `v1.1.959`, `DESCRIBE METHOD` retorna essa representação tipada e rasa e lê somente os documentos de provider verificados, sem chamadas à API do provider; `EXTENDED` adiciona as descrições.

```sql
-- Show the inputs and outputs for the buckets.get method
DESCRIBE METHOD google.storage.buckets.get;
```

### Instrução `DESCRIBE METHOD` estendida {#extended-describe-method-statement}
Execute uma instrução `DESCRIBE METHOD` estendida para incluir as descrições de cada campo junto com o formato.

```sql
-- Show inputs, outputs, and descriptions for the buckets.insert method
DESCRIBE METHOD EXTENDED google.storage.buckets.insert;
```

### Descobrir o payload de um `INSERT` {#discovering-an-insert-payload}
`DESCRIBE METHOD` é a forma canônica de descobrir quais campos um `INSERT` (ou qualquer método de mutação) aceita. Os campos do corpo da solicitação aparecem como entradas `data__` com os seus tipos declarados, e a coluna `shape` mostra o primeiro nível de cada campo aninhado.

```sql
-- See what google.compute.instances.insert accepts
DESCRIBE METHOD EXTENDED google.compute.instances.insert;
```

### Detalhar um campo aninhado {#drilling-into-a-nested-field}
A relação `stackql_preview.metadata.method_fields` retorna a mesma representação com controle sobre a expansão e não precisa da opção `--preview`.  Ela aceita `SELECT *` e exige os predicados `provider`, `service`, `resource` e `method`.  Os predicados opcionais são `path` (um caminho com pontos até o campo a ser expandido, em que os itens de arrays são percorridos implicitamente), `depth` (níveis a serem expandidos, valor padrão `1`, máximo `32`), `descriptions` (`'true'` para incluir as descrições), `param_type` (`input`, `output`, `input_required` ou `input_optional`) e `include_global` (`'true'` para incluir os parâmetros de consulta opcionais que o documento de provider declara globalmente).  Uma representação é limitada a 4096 nós de esquema.  A ferramenta MCP [`describe_method`](/mcp/describe_method) aceita as mesmas opções.

A consulta a seguir expande as configurações de acesso das interfaces de rede de uma instância em dois níveis de profundidade, com descrições, mostrando somente as entradas da solicitação:

```sql
SELECT * FROM stackql_preview.metadata.method_fields
WHERE provider = 'google' AND service = 'compute'
  AND resource = 'instances' AND method = 'insert'
  AND path = 'data__networkInterfaces.accessConfigs'
  AND depth = 2 AND descriptions = 'true' AND param_type = 'input';
```
