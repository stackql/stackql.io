---
title: Transações
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - transações
  - begin
  - commit
  - rollback
  - compensação
description: "BEGIN, COMMIT e ROLLBACK no StackQL: agrupar instruções INSERT de provider para que uma reversão descarte ou exclua os recursos que elas criariam, com diários duráveis, recuperação e configuração por sessão."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

Agrupa instruções de provider para que sejam confirmadas em conjunto ou revertidas pela exclusão dos recursos que criaram.  Disponível a partir do StackQL `v1.1.959`.

Veja também:  
[[` INSERT `]](/language-spec/insert) [[` SET `]](/language-spec/set) [[ IaC nativa (versão prévia) ]](/getting-started/native-iac) [[ Opções globais ]](/command-line-usage/global-flags)

* * *

## Sintaxe {#syntax}

*beginStatement::=*

<RailroadDiagram
type="begin"
/>

*commitStatement::=*

<RailroadDiagram
type="commit"
/>

*rollbackStatement::=*

<RailroadDiagram
type="rollback"
/>

&nbsp;  
&nbsp;  

```sql
{ BEGIN | START TRANSACTION };
COMMIT;
ROLLBACK;
```

As APIs na nuvem não têm transações próprias, então o StackQL implementa uma transação como compensação: cada mutação de provider na transação é registrada em um diário durável, e `ROLLBACK` desfaz as mutações executadas chamando a operação inversa que o provider declara (para uma criação, a exclusão).  Isso não é isolamento de banco de dados: outros clientes veem cada alteração assim que o provider a aplica, e nenhum isolamento é emulado para o backend SQL.

A partir da `v1.1.959`, toda transação é executada pelo suporte a transações do `omnisdk` do mecanismo, sem nenhuma configuração necessária.  Os coordenadores de transação anteriores e a opção `--acid` foram removidos nessa versão.

## Comportamento {#behaviour}

No modo diferido (`lazy`), o padrão, uma mutação dentro de uma transação é enfileirada em vez de enviada, e `ROLLBACK` descarta a fila, então as instruções a seguir não enviam nada ao provider:

```sql
BEGIN;
INSERT INTO google.compute.networks (project, data__name, data__autoCreateSubnetworks)
SELECT 'my-project', 'txn-network-01', false;
ROLLBACK;
```

```
transaction begun: Y2JI4I55B3LQLDIFFS2VUCYNT5
mutating statement queued
Rollback OK
```

- `BEGIN` exibe `transaction begun: <id>`, uma mutação enfileirada exibe `mutating statement queued`, `COMMIT` exibe `transaction committed` e `ROLLBACK` exibe `Rollback OK`.
- Somente criações podem ser confirmadas: um `INSERT` por um método de provider cuja declaração `inverse` indica o método de exclusão e o campo da resposta que identifica o recurso criado.  `UPDATE`, `DELETE`, `REPLACE` e outras mutações, e um `INSERT` por um método sem operação inversa declarada, falham antes de qualquer envio ao provider, no `COMMIT` no modo diferido (`lazy`) ou na execução no modo imediato (`eager`).  As declarações de operações inversas são novas, e a maioria dos métodos de provider publicados ainda não tem uma, então verifique o provider antes de depender de uma transação para ele.  Os autores de providers as declaram conforme descrito em [Desenvolver providers do StackQL](/developers/developing-stackql-providers#transaction-inverses).
- No modo diferido (`lazy`), as mutações enfileiradas são enviadas no `COMMIT`.  Uma leitura, ou uma instrução com `RETURNING`, envia antes as mutações enfileiradas para ver o efeito delas.  No modo imediato (`eager`), cada mutação é enviada quando é executada, e `ROLLBACK` exclui os recursos já criados.  O modo é definido por [`$.transaction`](#transaction-configuration) ou por `rollback_type` na opção [`--session`](/command-line-usage/global-flags) (`nop`, o padrão, seleciona `lazy`; `eager` seleciona `eager`).
- Dentro de uma transação, a primeira instrução que falha encerra o lote.  Um erro de sintaxe ou uma instrução DDL local (`CREATE TABLE`, `CREATE VIEW`, `CREATE MATERIALIZED VIEW`) é rejeitado e aborta a transação; o `COMMIT` passa a ser recusado até o `ROLLBACK`.  Fora de uma transação, a DDL local se comporta como antes.
- `SET`, `UNSET` e outras instruções que não são leituras nem criações de provider são recusadas dentro de uma transação com `statement cannot execute inside a provider transaction`.  Configure a sessão antes do `BEGIN`.
- Transações aninhadas são rejeitadas, e `COMMIT` ou `ROLLBACK` sem uma transação aberta falha com `no active provider transaction`.
- O `stackql exec` termina com o status `1` quando uma instrução em uma transação falha.
- Os cursores de leitura devem ser consumidos antes do `COMMIT` ou do `ROLLBACK`.  Os clientes PostgreSQL que abrem transações implicitamente (SQLAlchemy, psycopg) precisam de uma conexão `AUTOCOMMIT` para executar DDL local.

O diário e os registros de transação ficam junto com o estado da [IaC nativa](/getting-started/native-iac#ledger-and-state-location) em `<approot>/iac`: os registros de transação em `ledger/<collection>/.transactions/` e os diários em `journal/txn-<id>.jsonl`.

## Status da transação {#transaction-status}

`stackql_preview.txn.status` retorna o `id`, o `status`, a `version` e as mutações `pending` (um array JSON) da transação aberta e não aceita predicados:

```sql
BEGIN;
SELECT * FROM stackql_preview.txn.status;
ROLLBACK;
```

```
transaction begun: SHFQN2KCDNFPWNN6XXWPC22KX4
|----------------------------|--------|---------|---------|
|             id             | status | version | pending |
|----------------------------|--------|---------|---------|
| SHFQN2KCDNFPWNN6XXWPC22KX4 | active |       4 | null    |
|----------------------------|--------|---------|---------|
Rollback OK
```

## Configuração da transação {#transaction-configuration}

Por padrão, uma transação usa a coleção `sql` na raiz de estado da IaC.  `SET "$.transaction"` substitui a configuração da próxima transação da sessão; ela precisa ser um objeto JSON completo, exige `collection` e não pode mudar enquanto uma transação está aberta:

```sql
SET "$.transaction" = '{"collection": "demo", "mode": "lazy"}';
BEGIN;
SELECT * FROM stackql_preview.txn.status;
COMMIT;
```

| Chave | Descrição |
|--|--|
| `collection` | Obrigatório.  Coleção do livro-razão em que a transação registra os seus recursos. |
| `state` | Diretório opcional na raiz de estado da IaC, como na IaC nativa. |
| `mode` | `lazy` ou `eager`, substituindo `rollback_type`. |
| `keys`, `targets` | Endereçamento explícito de recursos.  `targets` mapeia uma relação para a sua chave de recurso, o seu campo de identidade e o seu parâmetro de endereçamento, por exemplo `{"aws.ec2.vpcs": {"key": "vpc", "identity": "VpcId", "addressed_by": "VpcId"}}`.  Necessário somente quando a identidade de uma criação não pode ser derivada da operação inversa declarada pelo provider. |
| `lease_seconds` | Concessão mantida sobre a coleção.  Valor padrão: `300`. |
| `timeout_seconds` | Tempo de vida máximo da execução.  Valor padrão: `900`. |
| `resume_id` | ID de uma transação anterior a retomar; consulte [Recuperação](#recovery). |

<br/>

`UNSET "$.transaction"` restaura os valores padrão.  Os aliases de provider (`$.providers`) não podem ser usados dentro de uma transação.

## Recuperação {#recovery}

Um processo que termina com uma transação aberta a deixa no diário, e a concessão dela expira depois de `lease_seconds`.  Para concluí-la, reconecte, defina a mesma coleção e o mesmo estado com `resume_id` e execute `BEGIN`; leia o status antes de qualquer outra coisa e, em seguida, execute `COMMIT` ou `ROLLBACK`:

```sql
SET "$.transaction" = '{"collection": "demo", "resume_id": "SHFQN2KCDNFPWNN6XXWPC22KX4"}';
BEGIN;
SELECT * FROM stackql_preview.txn.status;
ROLLBACK;
```

Pare ou isole primeiro o processo anterior: uma concessão não consegue barrar solicitações ao provider que já estão em andamento.  Não é possível retomar o ID de uma transação encerrada.

Quando o resultado de uma mutação é incerto, verifique o estado do provider e registre-o com `stackql_preview.txn.recover`, passando a `version` da transação obtida no status, um array JSON `resources` com `key`, `outcome` (`applied` ou `absent`), a `version` observada do recurso e, para uma criação aplicada, a `identity` verificada, e `continue`: `'true'` atesta que a instrução foi concluída, e `'false'` a aborta para uma reversão posterior.  A recuperação não envia nenhuma solicitação ao provider:

```sql
SELECT * FROM stackql_preview.txn.recover
WHERE version = '7'
  AND resources = '[{"key": "item", "outcome": "applied", "version": "2", "identity": "id-0123"}]'
  AND continue = 'false';
ROLLBACK;
```

## Permissões {#permissions}

Com o [gerenciamento de acesso](/command-line-usage/access-management) habilitado, `BEGIN`, `COMMIT` e `ROLLBACK` exigem `execute` em `host/sql/begin`, `host/sql/commit` e `host/sql/rollback`, e as verificações de propriedade e de permissão se aplicam a todas as operações da transação.  Sem ele, uma transação aberta fica vinculada à sua sessão, mas um ID de transação durável não estabelece a propriedade por um usuário.
