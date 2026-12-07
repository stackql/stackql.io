---
title: describe_method
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - mcp
  - describe_method
  - model context protocol
description: Ferramenta MCP que retorna o contrato de E/S tipado de um método de acesso do StackQL, com esquemas aninhados expandidos por profundidade ou caminho
image: "/img/stackql-featured-image.png"
---

Retorna o contrato de E/S tipado de um único método de acesso: as entradas, incluindo os campos do corpo da solicitação, e os campos de resposta de cada linha.  É aqui que um agente obtém os nomes das colunas: cada linha traz um `param_type` com o valor `input_required` (um predicado `WHERE` obrigatório e de correspondência exata), `input_optional` ou `output` (um campo que um `SELECT` ou um `RETURNING` pode referenciar).  Um recurso não tem uma lista única de campos, porque cada método retorna seu próprio formato; por isso, chame esta ferramenta para o método escolhido em [`list_methods`](/mcp/list_methods) antes da primeira consulta a ele.

A partir da `v1.1.959`, o resultado é raso por padrão: objetos e arrays aninhados são expandidos um nível, com contagens de filhos e marcadores de truncamento onde o esquema continua, e as descrições ficam de fora.  Use `depth` e `path` para aprofundar em um campo aninhado, e `descriptions` para incluir as descrições dos campos.  A descoberta lê documentos de provider verificados e não faz chamadas à API do provider.  Nas versões anteriores, a ferramenta sempre retornava o contrato completo e estendido.

Veja também:
[[ Visão geral do MCP ]](/command-line-usage/mcp) [[ `list_methods` ]](/mcp/list_methods) [[ `run_select_query` ]](/mcp/run_select_query)

* * *

## Entradas {#inputs}

| Argumento | Obrigatório | Descrição |
|--|--|--|
|`provider`|Sim|Nome do provider.|
|`service`|Sim|Serviço desse provider.|
|`resource`|Sim|Recurso em `provider.service`.|
|`method`|Sim|Nome do método conforme retornado por [`list_methods`](/mcp/list_methods).|
|`depth`|Não|Quantos níveis do esquema aninhado expandir.  Valor padrão: `1`; máximo: `32`.|
|`path`|Não|Um caminho com pontos até um campo aninhado a expandir em vez do contrato inteiro, por exemplo `data__networkInterfaces.accessConfigs`.  Os itens de arrays são percorridos implicitamente.|
|`descriptions`|Não|`true` inclui as descrições dos campos.  Valor padrão: `false`.|
|`param_type`|Não|Retorna somente os campos `input`, `output`, `input_required` ou `input_optional`.|
|`include_global`|Não|`true` inclui os controles de consulta opcionais que um documento de provider declara globalmente, e não por método.  Valor padrão: `false`.|
|`format`|Não|Renderização do texto: `markdown` ou `json`.  Quando omitido, usa a configuração de renderização do servidor.|

<br/>

Uma visualização é limitada a 4096 nós de esquema; uma maior falha com um erro que pede um `path` ou um `depth` mais restrito.  A mesma visualização está disponível em SQL por meio de [`DESCRIBE METHOD`](/language-spec/describe) e da relação `stackql_preview.metadata.method_fields`.

<br/>

:::info

Os identificadores não podem conter espaços em branco, pontos e vírgulas nem barras invertidas; uma entrada desse tipo é recusada antes que qualquer instrução seja montada.  A partir da `v1.2.1028`, o nome do provider também não pode conter aspas, crases, barras nem `..`, e é recusado com `forbidden characters in provider`.

:::

* * *

## Saída {#output}

| Renderizador | Formato |
|--|--|
| KV | Uma linha por campo de entrada e de saída: nome, tipo, `param_type` (`input_required`, `input_optional` ou `output`), `shape` (um subconjunto do JSON Schema com propriedades ou itens, enums, formatos, nomes de wire, contagens de filhos e marcadores de truncamento) e, com `descriptions`, a descrição |

* * *

## Controle {#gating}

Permitida em todos os modos do servidor.  Somente leitura.

* * *

## Exemplo {#example}

Experimente este prompt em qualquer cliente MCP que tenha o servidor MCP do StackQL registrado:

```
Show me everything I need to know to call the insert method  
on Google Compute networks -- required parameters,  
optional parameters, and the request body shape.
```

Veja um exemplo no Claude Desktop:

<video autoPlay loop muted playsInline style={{maxWidth: '600px', width: '100%', display: 'block', margin: '0 auto', border: 'none', outline: 'none'}}>
  <source src="/img/videos/claude_desktop_mcp_describe_method_web.webm" type="video/webm" />
  <source src="/img/videos/claude_desktop_mcp_describe_method_web.mp4" type="video/mp4" />
</video>
