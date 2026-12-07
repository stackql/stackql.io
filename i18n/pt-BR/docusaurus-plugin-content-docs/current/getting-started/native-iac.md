---
title: IaC nativa (versão prévia)
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infraestrutura como código
  - iac
  - estado desejado
  - convergir
  - versão prévia
description: "Convergir, visualizar previamente, aplicar, destruir e recuperar implantações na nuvem a partir de uma especificação de recursos de estado desejado com instruções SQL nas relações stackql_preview.iac, uma funcionalidade em versão prévia do StackQL."
image: "/img/stackql-featured-image.png"
---

Veja também:  
[[ Transações ]](/language-spec/transactions) [[ Sessões de provider e segredos ]](/getting-started/provider-sessions) [[` mcp `]](/command-line-usage/mcp) [[ Opções globais ]](/command-line-usage/global-flags)

O StackQL expõe um mecanismo de estado desejado como relações SQL em `stackql_preview.iac`.  Uma coleção nomeada de recursos, declarada em uma especificação de recursos JSON ou renderizada a partir de um blueprint integrado, converge com `INSERT`, é visualizada previamente com `SELECT`, destruída com `DELETE` e recuperada com `UPDATE`.  O StackQL registra quais recursos gerencia, com as suas identidades e dependências, em um livro-razão local, e as execuções posteriores na mesma coleção usam esse livro-razão para atualizar ou remover os mesmos recursos.  O livro-razão guarda a propriedade e o progresso, não uma cópia dos atributos dos recursos: o estado desejado é comparado com o estado real do provider em cada execução.

:::caution[Versão prévia]

A IaC nativa é uma funcionalidade em versão prévia: o comportamento, a sintaxe e a saída podem mudar entre versões sem aviso prévio, portanto não dependa dela em produção.  Os verbos SQL descritos aqui estão disponíveis a partir do StackQL `v1.1.975`.  As versões da `v1.0` à `v1.1.959` usavam `SELECT` em `stackql_preview.iac.run` e `stackql_preview.iac.destroy` em vez disso; nenhuma dessas formas é mais aceita.

:::

A IaC nativa é separada do [stackql-deploy](https://stackql-deploy.io/), o framework de implantação do StackQL, que executa consultas comuns do StackQL a partir de um manifesto e não mantém estado próprio.

## Habilitar a IaC nativa {#enabling-native-iac}

As relações só existem quando o StackQL é iniciado com a ativação explícita da versão prévia.  Sem ela, uma instrução falha com `could not locate table`:

```bash
stackql shell --preview '{"unstable":true}'
```

A mesma opção funciona com `exec`, `srv` e `mcp`.  A chave `iacStateRoot` de `--preview` move o livro-razão do local padrão, dentro da raiz da aplicação (consulte [Livro-razão e local do estado](#ledger-and-state-location)):

```bash
stackql shell --preview '{"unstable":true,"iacStateRoot":"/srv/stackql/iac"}'
```

A convergência, a visualização prévia e a destruição também exigem credenciais para os providers da especificação, resolvidas como em qualquer outra consulta.

## Relações e verbos {#relations-and-verbs}

<div className="table-stack-mobile">

| Instrução | Efeito |
|--|--|
| `INSERT INTO stackql_preview.iac.run` | Faz uma coleção convergir para o estado desejado: cria, atualiza ou mantém inalterado cada recurso. |
| `DELETE FROM stackql_preview.iac.run` | Destrói os recursos da coleção, usando as identidades e as dependências do livro-razão.  Os dependentes são excluídos primeiro. |
| `SELECT ... FROM stackql_preview.iac.plan` | Visualiza previamente uma convergência: uma linha por recurso com a ação planejada e um conjunto de alterações.  Lê o livro-razão e o estado do provider; não envia mutações e não grava nada. |
| `INSERT INTO stackql_preview.iac.plan` | Aplica um conjunto de alterações retornado por uma visualização prévia. |
| `UPDATE stackql_preview.iac.recover` | Registra um resultado verificado pelo operador para um item pendente do livro-razão.  Somente o livro-razão local; nenhuma chamada ao provider. |
| `SELECT ... FROM stackql_preview.iac.ledger` | Lê as identidades e as fases dos recursos.  Sem bloqueios, diários nem chamadas ao provider. |
| `INSERT INTO stackql_preview.iac.run (blueprint, ...)` | Faz convergir um blueprint integrado, como `aws_vpc_subnet`. |

</div>

<br/>

Qualquer outro verbo é recusado com uma mensagem que indica a instrução a usar, por exemplo `SELECT` em `run`:

```sql
/*
SELECT * FROM stackql_preview.iac.run WHERE collection = 'demo';
-- FAILS with use INSERT INTO stackql_preview.iac.run to converge or DELETE FROM stackql_preview.iac.run to destroy
*/
```

### Descoberta {#discovery}

`SHOW` e `DESCRIBE` listam as relações e o que elas aceitam, não precisam de coleção e não fazem chamadas ao provider:

```sql
SHOW RESOURCES IN stackql_preview.iac;
```

```
|----------------|------------------------------------|
|      name      |                 id                 |
|----------------|------------------------------------|
| run            | stackql_preview.iac.run            |
|----------------|------------------------------------|
| recover        | stackql_preview.iac.recover        |
|----------------|------------------------------------|
| ledger         | stackql_preview.iac.ledger         |
|----------------|------------------------------------|
| plan           | stackql_preview.iac.plan           |
|----------------|------------------------------------|
| aws_vpc_subnet | stackql_preview.iac.aws_vpc_subnet |
|----------------|------------------------------------|
```

`SHOW METHODS` fornece os verbos e as entradas obrigatórias de uma relação:

```sql
SHOW METHODS IN stackql_preview.iac.run;
```

```
|------------|------------------------------------|---------|
| MethodName |           RequiredParams           | SQLVerb |
|------------|------------------------------------|---------|
| run        | collection, one of                 | INSERT  |
|            | blueprint/resources/resources_file |         |
|------------|------------------------------------|---------|
| destroy    | collection                         | DELETE  |
|------------|------------------------------------|---------|
```

`SHOW METHODS IN stackql_preview.iac.plan` lista `preview` (`SELECT`, que exige `collection` e `resources`) e `apply` (`INSERT`, que exige `collection` e `change_set`).  `DESCRIBE stackql_preview.iac.plan` lista as cinco colunas da visualização prévia, e `DESCRIBE EXTENDED stackql_preview.iac.aws_vpc_subnet` lista as entradas de um blueprint.  `DESCRIBE` em `run`, `ledger` ou `recover` responde que a relação recebe uma especificação em vez de colunas.

## Regras das instruções {#statement-rules}

- Sempre use o nome totalmente qualificado `stackql_preview.iac.<relation>`.
- Um `INSERT` precisa de uma lista de colunas e de exatamente uma linha `VALUES`.
- Todo valor é um literal de string ou numérico; expressões como `concat(...)` são recusadas.  O JSON vai em um literal de string SQL.  As [variáveis de sessão](/getting-started/session-variables) (`$name`) são resolvidas para literais antes e são aceitas.
- `WHERE` aceita somente predicados `column = literal` unidos por `AND`; `LIKE`, `>`, `OR` e `ORDER BY` são recusados.
- Com `RETURNING *`, uma instrução retorna as suas linhas de resultado.  Sem ele, uma convergência ou destruição ainda é executada até o fim, não retorna linhas e falha se algum recurso falhou ou ficou remanescente.
- Um recurso com falha, com erro ou remanescente faz a instrução falhar, e o `stackql exec` termina com o status `1`; as linhas de diagnóstico ainda são retornadas com `RETURNING *`.

## Parâmetros {#parameters}

| Parâmetro | Usado por | Regra |
|--|--|--|
| `collection` | todas as instruções | Obrigatório.  O prefixo de chave do livro-razão, o escopo da concessão e a forma como as execuções posteriores se referem aos mesmos recursos. |
| `resources` | `run` `INSERT`, `plan` `SELECT` | Uma [especificação de recursos](#resource-specification) JSON inline.  A única origem que uma visualização prévia aceita. |
| `resources_file` | `run` `INSERT` | Caminho para um arquivo de especificação JSON, lido pelo processo do StackQL. |
| `blueprint` | `run` `INSERT` | Um identificador de [blueprint](#blueprints), por exemplo `aws_vpc_subnet`; as entradas dele são colunas adicionais. |
| `inputs` | `run` `INSERT`, `plan` | Um objeto JSON de entradas das vinculações.  Os números JSON mantêm a precisão; as strings são valores literais, não SQL nem templates. |
| `inputs_file` | `run` `INSERT`, `plan` | Caminho para um arquivo que contém o mesmo objeto.  Forneça `inputs` ou `inputs_file`, não os dois. |
| `state` | todas as instruções | Nome de diretório opcional, relativo à raiz de estado da IaC e dentro dela.  Valor padrão: a própria raiz. |
| `region` e qualquer outra coluna | `run`, `plan` | Não são consumidas pelo StackQL: são repassadas como o escopo da execução (parâmetros do provider).  Rejeitadas por `ledger` e `recover`. |
| `run_id` | `run` | Opcional.  Quando ele é omitido, o StackQL marca cada execução com um ID único `<UTC timestamp>-<random>`; um ID explícito deve ser único no diretório de estado. |
| `prune` | `run` `INSERT`, `plan` `SELECT` | Opcional, `0` (padrão) ou `1`.  Com `1`, os recursos registrados no livro-razão da coleção, mas ausentes da especificação, são excluídos.  Consulte [Remover recursos omitidos](#pruning-omitted-resources).  A partir da `v1.2.1025`. |
| `change_set` | `plan` `INSERT` | Obrigatório.  A string `change_set` de uma linha da visualização prévia. |
| `keys` | `run` `DELETE` | Opcional.  Um array JSON não vazio de chaves de recursos para uma destruição parcial, por exemplo `'["aws/ec2/subnet"]'`. |
| `resource_key` | `ledger`, `recover` | Filtro opcional em `ledger`; obrigatório em `recover`. |
| `version`, `outcome`, `identity` | `recover` | Consulte [Recuperação](#recovery). |

<br/>

`INSERT INTO stackql_preview.iac.run` precisa de exatamente um entre `blueprint`, `resources` ou `resources_file`.  `SELECT FROM stackql_preview.iac.plan` exige `collection` e `resources`.  `ledger` aceita somente `collection`, `state` e `resource_key`.  `recover` aceita `collection`, `state`, `resource_key` e `version` em `WHERE`, e somente `outcome` e `identity` em `SET`.

## Especificação de recursos {#resource-specification}

Uma especificação é uma lista JSON de recursos, ou um objeto cujo membro `resources` é essa lista.  As chaves dos recursos devem ser únicas.  Cada recurso indica o seu provider, o endereço `service.resource` por meio do qual é criado, o campo da resposta que contém a sua identidade e o parâmetro da solicitação que o endereça por essa identidade, junto com as suas propriedades desejadas e as suas dependências de outros recursos.  A especificação a seguir, dos [exemplos do omnisdk](https://github.com/stackql-labs/omnisdk/tree/main/cicd/examples/aws-vpc-subnet), declara uma VPC da AWS e uma sub-rede que depende dela:

```json
{
  "resources": [
    {
      "key": "aws/ec2/vpc",
      "provider": "aws",
      "address": "ec2.vpcs",
      "identity": "line_items.VpcId",
      "addressed_by": "VpcId",
      "write_once": {
        "TagSpecification.1.ResourceType": "vpc",
        "TagSpecification.1.Tag.1.Key": "resource-key"
      },
      "desired": {
        "CidrBlock": "10.42.0.0/16",
        "TagSpecification.1.Tag.1.Value": {"from": "self", "attribute": "key"}
      }
    },
    {
      "key": "aws/ec2/subnet",
      "provider": "aws",
      "address": "ec2.subnets",
      "identity": "line_items.SubnetId",
      "addressed_by": "SubnetId",
      "write_once": {
        "TagSpecification.1.ResourceType": "subnet",
        "TagSpecification.1.Tag.1.Key": "resource-key",
        "TagSpecification.1.Tag.1.Value": {"from": "self", "attribute": "key"}
      },
      "desired": {"CidrBlock": "10.42.1.0/24"},
      "inbound": [{"from": "aws/ec2/vpc", "as": "VpcId"}]
    }
  ]
}
```

| Campo | Significado |
|--|--|
| `key` | Chave única do recurso dentro da coleção. |
| `provider`, `address` | O provider e o `service.resource` por meio do qual o recurso é criado. |
| `identity` | O campo da resposta que contém o ID do recurso. |
| `addressed_by` | O parâmetro da solicitação que recebe esse ID em leituras, atualizações e exclusões. |
| `write_once` | Entradas da solicitação enviadas somente quando o recurso é criado. |
| `desired` | Propriedades mantidas em toda convergência.  Um valor pode ser uma vinculação tipada, como `{"from": "self", "attribute": "key"}`, uma entrada, um valor do ambiente ou um atributo de outro recurso. |
| `inbound` | Dependências: `[{"from": "<key>", "as": "<parameter>"}]` passa a identidade do recurso `<key>` como `<parameter>` e ordena os recursos para a criação e a destruição. |

<br/>

Os campos descontinuados `params` e `correlationParam` são rejeitados.  O formato completo é definido pelo [omnisdk](https://github.com/stackql-labs/omnisdk).

## Convergência {#converge}

Um `INSERT` em `stackql_preview.iac.run` com um arquivo de especificação, o nome da coleção e o escopo de execução faz a coleção convergir:

```sql
INSERT INTO stackql_preview.iac.run (resources_file, collection, state, region)
VALUES ('/path/to/resources.json', 'my-collection', 'demo', 'ap-southeast-2')
RETURNING *;
```

As linhas de resultado têm `key` (`<collection>/<resource_key>`), `status` e `identity`.  Executar a mesma instrução de novo verifica a idempotência: as identidades não podem mudar e nada é duplicado.  `status = 'applied'` também é informado para um recurso que não precisou de alteração.  Faça a convergência sempre com o documento de estado desejado mais recente: reaplicar um documento mais antigo é uma alteração e pode solicitar a remoção de campos que o documento mais antigo não declara.

### Blueprints {#blueprints}

Um blueprint renderiza uma especificação a partir de poucas entradas.  `aws_vpc_subnet` é uma VPC e uma sub-rede dentro dela; `region`, `vpc_cidr` e `subnet_cidr` são obrigatórias, e `vpc_tags` e `subnet_tags` são objetos JSON.  Os blocos CIDR dele são imutáveis, então uma alteração neles é recusada em vez de substituir os recursos, e as tags são aplicadas na criação e não passam por convergência:

```sql
INSERT INTO stackql_preview.iac.run (blueprint, collection, region, vpc_cidr, subnet_cidr)
VALUES ('aws_vpc_subnet', 'my-vpc', 'ap-southeast-2', '10.42.0.0/16', '10.42.1.0/24')
RETURNING *;
```

Uma entrada ausente falha antes de qualquer envio, por exemplo `omnisdk: vpc_cidr is required`.

## Visualização prévia e aplicação {#preview-and-apply}

Um `SELECT` em `stackql_preview.iac.plan` com uma especificação inline visualiza previamente a convergência sem alterar nada:

```sql
SELECT resource_key, action, reason, depends_on, change_set
FROM stackql_preview.iac.plan
WHERE collection = 'my-collection' AND resources = '<inline JSON specification>';
```

`action` é `create`, `update`, `replace`, `no-op` ou `unknown` (informado, por exemplo, para um recurso que depende de outro ainda não criado).  `depends_on` é um array JSON.  Todas as linhas trazem o mesmo `change_set`, que um `INSERT` na mesma relação aplica:

```sql
INSERT INTO stackql_preview.iac.plan (collection, change_set)
VALUES ('my-collection', '<change_set>')
RETURNING status;
```

- Use os mesmos `collection`, `state`, colunas de escopo e entradas da visualização prévia.
- A aplicação verifica o plano de novo sob a concessão da coleção e é recusada como desatualizada se o estado mudou desde a visualização prévia; visualize previamente de novo.
- O conjunto de alterações é JSON dentro de um literal de string SQL, então cada `'` e cada `\` nele precisa ser duplicado.

## Destruição {#destroy}

Um `DELETE` em `stackql_preview.iac.run` com a mesma coleção, o mesmo estado e o mesmo escopo da convergência destrói a coleção, começando pelos dependentes:

```sql
DELETE FROM stackql_preview.iac.run
WHERE collection = 'my-collection' AND state = 'demo' AND region = 'ap-southeast-2'
RETURNING *;
```

As linhas de resultado têm `key`, `status` e, quando um recurso não foi destruído, `reason`.  Uma linha com `status = 'outstanding'` significa que o recurso permanece, e a instrução falha com `IaC operation did not complete successfully for key <key> (status outstanding); inspect the journal`.

Adicionar `keys` destrói somente os recursos indicados.  Uma seleção vazia é um erro, e um recurso do qual dependem recursos mantidos não é excluído:

```sql
DELETE FROM stackql_preview.iac.run
WHERE collection = 'my-collection' AND state = 'demo' AND region = 'ap-southeast-2'
  AND keys = '["aws/ec2/subnet"]'
RETURNING *;
```

Depois de uma destruição parcial, remova da especificação as declarações dos recursos excluídos antes de convergir de novo: sem a [remoção de recursos omitidos](#pruning-omitted-resources), omitir um recurso não o exclui, e reaplicar a declaração dele o recria.

## Remover recursos omitidos {#pruning-omitted-resources}

A partir da `v1.2.1025`, uma convergência também pode excluir o que a especificação não declara mais.  Passe o estado desejado completo com `prune = 1`.  O livro-razão fornece a identidade de cada recurso omitido; o StackQL faz convergir primeiro os recursos mantidos e depois exclui os omitidos, começando pelos dependentes:

```sql
INSERT INTO stackql_preview.iac.run (resources_file, collection, state, region, prune)
VALUES ('/path/to/smaller-collection.json', 'my-collection', 'demo', 'ap-southeast-2', 1)
RETURNING *;
```

Para revisar as exclusões antes, adicione `prune = 1` à visualização prévia.  Cada recurso omitido é retornado com `action = 'delete'` e `reason = 'Omitted from desired state'`, e o conjunto de alterações retornado inclui a remoção, de modo que aplicá-lo com `INSERT INTO stackql_preview.iac.plan` exclui exatamente o que foi visualizado previamente:

```sql
SELECT resource_key, action, reason, change_set
FROM stackql_preview.iac.plan
WHERE collection = 'my-collection' AND resources = '<inline JSON specification>' AND prune = 1;
```

A remoção é recusada, antes de qualquer alteração, nestes casos:

- A especificação está vazia: `omnisdk: pruning requires a nonempty desired state; use Destroy to remove the whole collection`.  Use [`DELETE FROM stackql_preview.iac.run`](#destroy) para remover uma coleção inteira.
- Um recurso omitido não tem identidade confirmada no livro-razão, por exemplo, depois de uma execução interrompida: `omnisdk: cannot prune <key> without a confirmed identity`.  Resolva isso antes com a [recuperação](#recovery).
- Um recurso mantido depende de um omitido: `omnisdk: cannot prune <key>: retained resource <key> depends on it`.

`prune` aceita somente `0` ou `1`; qualquer outro valor falha com `IaC prune must be 0 or 1`.  Omita `prune` para manter os recursos ausentes da especificação.

## Livro-razão e local do estado {#ledger-and-state-location}

A raiz de estado é `<approot>/iac`, onde a raiz da aplicação é, por padrão, `.stackql` no diretório de trabalho do processo do StackQL (ou o valor de [`--approot`](/command-line-usage/global-flags)); `iacStateRoot` em `--preview` a substitui.  O livro-razão fica em `<root>/ledger/<collection>/` e os diários de execução em `<root>/journal/`; com `state = 'demo'`, eles passam para `<root>/demo/ledger/<collection>/` e `<root>/demo/journal/`.  Um valor de `state` deve ser um nome relativo dentro da raiz.  Com o [gerenciamento de acesso](/command-line-usage/access-management) habilitado, a raiz é particionada também pelo atributo `tenant` ou pelo ID de principal do chamador.  Os caminhos de arquivo (`resources_file`, `inputs_file`, sobreposições `@file`) se referem ao sistema de arquivos do processo do StackQL, que, para um servidor MCP ou do protocolo de comunicação do PostgreSQL, é o host do servidor.

A consulta a seguir lê a identidade e a fase de cada recurso de uma coleção:

```sql
SELECT resource_key, identity, phase, version
FROM stackql_preview.iac.ledger
WHERE collection = 'my-collection' AND state = 'demo';
```

As colunas do livro-razão são `address`, `addressed_by`, `collection`, `depends_on`, `identity`, `key`, `phase` (`live` ou `pending`), `provider`, `resource_key` e `version`.  O `identity` de uma linha `pending` é a identidade confirmada anterior, não uma prova de que a operação pendente aconteceu.

Mantenha `collection`, `state`, as colunas de escopo, a raiz de estado e qualquer [sobreposição de documento](#provider-overlays) iguais em todas as execuções de uma implantação: um local diferente do livro-razão pode criar recursos duplicados.  Nunca exclua, mova nem edite o livro-razão ou os diários para contornar um erro, e nunca troque para um novo nome de coleção para evitar um; inspecione primeiro as linhas retornadas e o diário.

## Recuperação {#recovery}

Uma operação interrompida ou com falha pode deixar um item do livro-razão `pending`, por exemplo uma criação cujo resultado é desconhecido ou uma exclusão que o provider não concluiu.  Enquanto um item está pendente, uma destruição falha com `<key> has unresolved intent; recover its outcome before destroying this collection`, e uma visualização prévia que inclui a chave falha com `<key> has unresolved intent; recover it before planning`.  Nada é reexecutado automaticamente.

1. Leia o item e anote a `version` dele:

   ```sql
   SELECT resource_key, identity, phase, version
   FROM stackql_preview.iac.ledger
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet';
   ```

2. Determine o resultado real no provider e confirme que a operação não está mais em andamento.  Verifique a conclusão e a prontidão, não apenas a existência; as tags não são evidência.

3. Registre o resultado com a versão da etapa 1 (e `state`, se a implantação usar um).  `absent` limpa uma primeira criação não resolvida:

   ```sql
   UPDATE stackql_preview.iac.recover SET outcome = 'absent'
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet' AND version = '1'
   RETURNING *;
   ```

   `applied` registra uma operação concluída com a identidade verificada:

   ```sql
   UPDATE stackql_preview.iac.recover SET outcome = 'applied', identity = 'subnet-0123456789abcdef0'
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet' AND version = '3'
   RETURNING *;
   ```

4. Execute de novo a convergência original com a mesma coleção, o mesmo estado, as mesmas entradas e a mesma especificação.

`absent` é recusado, a menos que o item seja uma primeira criação sem identidade anterior e sem dependentes.  `applied` exige `identity` e não pode substituir uma identidade anterior.  As linhas de resultado têm `key`, `identity` e `status` (`recovered_absent` ou `recovered_applied`).  Uma versão desatualizada é recusada (`ledger: version conflict: recovery observed 2, current 1`), assim como um item que não está pendente (`<collection>/<key> is not pending`).  Cada recuperação grava uma asserção durável no diário.

## Sobreposições do provider {#provider-overlays}

Uma implantação que precisa de alterações nos documentos do provider, como uma rota de atualização que o provider publicado não tem, pode aplicar uma sobreposição à visão que a sessão tem dos documentos do provider com [`SET "$.document_merge"`](/getting-started/provider-sessions#document-merge) antes da convergência:

```sql
SET "$.document_merge" = '@/absolute/path/merge.json';

INSERT INTO stackql_preview.iac.run (collection, region, resources_file, inputs_file)
VALUES ('my-collection', 'ap-southeast-2', '/path/to/resources.json', '/path/to/inputs.json')
RETURNING *;

UNSET "$.document_merge";
```

A sobreposição tem escopo de sessão, então um shell reaberto precisa do `SET` de novo antes de continuar a implantação.

## Pelo servidor MCP {#through-the-mcp-server}

Inicie o [servidor MCP](/command-line-usage/mcp) com a ativação explícita da versão prévia, por exemplo `stackql mcp --mcp.server.type=stdio --preview '{"unstable":true}'`.  [`run_select_query`](/mcp/run_select_query) executa `SELECT` em `plan` e `ledger`, `SHOW` e `DESCRIBE`; [`run_mutation_query`](/mcp/run_mutation_query) executa as instruções `INSERT`, `DELETE` e `UPDATE`.  Cada chamada de ferramenta é uma sessão nova, então coloque um `SET "$.document_merge" = ...;` e a instrução que precisa dele no mesmo lote `sql`.  O modo do servidor decide cada chamada:

| Instrução | Classe | `read_only` | `safe` (padrão) | `delete_safe` | `full_access` |
|--|--|--|--|--|--|
| `SELECT` em `plan` ou `ledger`, `SHOW`, `DESCRIBE` | `select` | permite | permite | permite | permite |
| `INSERT INTO` `run` ou `plan`, `UPDATE` `recover` | `mutation_create` | recusa | requer aprovação | permite | permite |
| `DELETE FROM` `run`; `INSERT INTO` `run` com uma coluna `prune` (a partir da `v1.2.1025`) | `mutation_delete` | recusa | requer aprovação | requer aprovação | permite |
| Um lote que contém `SET` ou `UNSET` | `unknown` | recusa | requer aprovação | requer aprovação | permite |

<br/>

A convergência e a destruição podem levar mais tempo que o `request_timeout` do servidor.  Com a [extensão de tarefas](/command-line-usage/mcp#tasks) habilitada no servidor e declarada pelo cliente, um único `INSERT` ou `DELETE` em `stackql_preview.iac.run` ou um `INSERT` em `stackql_preview.iac.plan` é executado como uma tarefa com tempo limite próprio (valor padrão: 30 minutos); um lote que também contém `SET` é executado de forma síncrona.  Uma convergência ou destruição que excedeu o tempo limite pode já ter alterado recursos, então leia o livro-razão antes de tentar de novo.  Com a [extensão de skills](/command-line-usage/mcp#skills) habilitada, o servidor também fornece ao agente uma skill `stackql-iac` que descreve essas instruções.

## Permissões {#permissions}

Com o [gerenciamento de acesso](/command-line-usage/access-management) habilitado, uma convergência exige `execute` em `host/sql/insert` e `host/iac/run`, uma destruição, em `host/sql/delete` e `host/iac/destroy`, e uma recuperação, em `host/sql/update` e `host/iac/recover`, além das permissões de operações de provider e de credenciais de que os recursos precisam.  Uma convergência com `prune = 1` e um `INSERT` em `plan` que aplica um conjunto de alterações com remoção também exigem `execute` em `host/iac/destroy`.

## Solução de problemas {#troubleshooting}

- `'state' must name a directory inside the iac state root`: use um nome relativo sem `..`.
- `ledger accepts collection, state and optional resource_key predicates`: remova `region` e as demais colunas de escopo das leituras do livro-razão.
- Erros de credenciais na destruição: a configuração `--auth` é repassada somente para o provider do primeiro recurso em uma convergência ou visualização prévia.  Uma destruição, e os providers depois do primeiro, resolvem as credenciais a partir das configurações do próprio documento do provider e das variáveis de ambiente.
- Uma execução com falha que informa os seus recursos como compensados e nenhum remanescente deixa tombstones para essas chaves no livro-razão.  Verifique se os recursos antigos não existem mais no provider antes de convergir de novo.
