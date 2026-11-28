---
title: attach_policy_document
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - mcp
  - attach_policy_document
  - uploads de arquivos
  - model context protocol
description: Ferramenta MCP que recebe um documento de política ou de conformidade inline e o expõe como um recurso MCP somente leitura, publicada quando a extensão de arquivos está habilitada
image: "/img/stackql-featured-image.png"
---

Recebe um documento de política ou de conformidade como texto, como uma política OPA/Rego, um conjunto de controles de conformidade ou outro documento de GRC, e o expõe como somente leitura no recurso MCP `stackql://policies/<id>`, para que um agente possa lê-lo de volta enquanto verifica a infraestrutura real em relação a ele.  O documento fica somente na memória do servidor.  Disponível a partir do StackQL `v1.1.975`.

A ferramenta só é publicada quando o servidor é executado com a [extensão de arquivos](/command-line-usage/mcp#file-uploads) habilitada (`server.extensions.files.enabled: true`).

Veja também:
[[ Visão geral do MCP ]](/command-line-usage/mcp) [[ Extensões MCP ]](/command-line-usage/mcp#mcp-extensions) [[ `run_select_query` ]](/mcp/run_select_query)

* * *

## Entradas {#inputs}

| Argumento | Obrigatório | Descrição |
|--|--|--|
|`document`|Sim|O arquivo como um `FileInput` do MCP com os bytes inline: `id`, `mimeType` e `size` são obrigatórios, `data` traz o conteúdo codificado em base64 (RFC 4648, alfabeto padrão, com preenchimento), e `name` e `digest` (`{"algorithm": "sha-256", "value": "<base64url, unpadded>"}`) são opcionais.|
|`label`|Não|Um nome para o documento.|

<br/>

Os arquivos aceitos são `.rego`, `.yaml`, `.yml`, `.json`, `.md`, `.txt` e `.csv`, com um tipo de mídia de texto (`text/*`, `application/json`, `application/yaml` ou `application/octet-stream` avaliado pelo conteúdo).  Um documento deve ser texto UTF-8 não vazio de no máximo `server.extensions.files.max_inline_bytes` (1 MiB por padrão, no máximo 2 MiB).  A ausência de `data`, um base64 inválido, um `size` que não corresponde aos bytes decodificados, um arquivo acima do limite, um hash incorreto, conteúdo binário ou um arquivo vazio retornam um erro de ferramenta, e nada é armazenado.

* * *

## Saída {#output}

| Renderizador | Formato |
|--|--|
| Texto + link de recurso | Um resumo de uma linha e um `resource_link` para `stackql://policies/<id>`, em que `<id>` é gerado pelo servidor |

<br/>

Leia o documento de volta com `resources/read` na URI retornada.  Os documentos armazenados não sobrevivem a uma reinicialização e, acima de 100 documentos, o mais antigo é descartado.

* * *

## Controle {#gating}

Permitida em todos os modos do servidor.  A ferramenta não toca em nenhum recurso na nuvem e grava somente na memória do servidor, por isso é classificada como uma leitura.  O registro de auditoria guarda o nome, o tipo de mídia, o tamanho e o hash do documento, nunca o conteúdo dele.
