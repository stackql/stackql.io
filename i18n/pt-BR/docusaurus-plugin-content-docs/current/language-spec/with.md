---
title: WITH (CTEs)
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventário de nuvem
description: "WITH no StackQL: definir expressões de tabela comuns (CTEs), conjuntos de resultados nomeados temporários restritos à instrução SELECT que os segue."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

Define uma expressão de tabela comum (CTE) para uso na instrução `SELECT` que a segue. As CTEs funcionam como conjuntos de resultados nomeados temporários que existem apenas durante a consulta.

Veja também:
[[` SELECT `]](/language-spec/select)

* * *

## Sintaxe {#syntax}

*withClause::=*

<RailroadDiagram
type="withClause"
/>

*cteDefinition::=*

<RailroadDiagram
type="cteDefinition"
/>

&nbsp;
&nbsp;

```sql
WITH [RECURSIVE] cte_name [(column_name, ...)] AS (
    select_statement
)
[, cte_name [(column_name, ...)] AS (
    select_statement
)]
SELECT ... FROM cte_name ...;
```

## Argumentos {#arguments}

__*RECURSIVE*__  
Palavra-chave opcional que permite que uma CTE faça referência a si mesma, para consultas que percorrem dados hierárquicos, como árvores de pastas ou unidades organizacionais.  Disponível a partir do StackQL `v1.2.1025`; consulte [CTEs recursivas](#recursive-ctes).

__*cte_name*__  
O nome atribuído à CTE. Esse nome pode ser referenciado na consulta principal como se fosse uma tabela.

__*column_name*__  
Opcional. Nomes das colunas do conjunto de resultados da CTE. Se não forem especificados, os nomes das colunas são derivados da instrução SELECT.

__*select_statement*__  
A consulta que define o conjunto de resultados da CTE.

## Valor(es) retornado(s) {#return-values}

As CTEs não retornam valores diretamente. Elas definem conjuntos de resultados temporários que podem ser referenciados na consulta principal.

* * *

## Exemplos {#examples}

### CTE básica para organizar consultas complexas {#basic-cte-for-organizing-complex-queries}

Uma CTE pode simplificar consultas complexas ao dividi-las em componentes lógicos e nomeados.

```sql
-- Calculate moving average of commit activity
WITH weekly_totals AS (
    SELECT
        week,
        SUM(json_each.value) as commits_this_week
    FROM github.repos.stats_commit_activity, JSON_EACH(days)
    WHERE owner = 'stackql'
      AND repo = 'stackql'
    GROUP BY week
)
SELECT
    week,
    commits_this_week,
    ROUND(AVG(commits_this_week) OVER (ORDER BY week ROWS BETWEEN 3 PRECEDING AND CURRENT ROW), 1) as four_week_moving_avg,
    SUM(commits_this_week) OVER (ORDER BY week) as cumulative_commits
FROM weekly_totals
ORDER BY week;
```

### Combinar dados de várias fontes com `UNION ALL` {#combining-data-from-multiple-sources-with-union-all}

As CTEs são úteis para combinar dados de várias fontes antes de realizar uma análise.

```sql
-- Rank total contributions across multiple repos
WITH all_contributors AS (
    SELECT login, contributions, html_url
    FROM github.repos.contributors
    WHERE owner = 'stackql' AND repo = 'stackql'
    UNION ALL
    SELECT login, contributions, html_url
    FROM github.repos.contributors
    WHERE owner = 'stackql' AND repo = 'stackql-deploy'
    UNION ALL
    SELECT login, contributions, html_url
    FROM github.repos.contributors
    WHERE owner = 'stackql' AND repo = 'stackql-provider-registry'
)
SELECT
    DENSE_RANK() OVER (ORDER BY SUM(contributions) DESC) as rank,
    login,
    SUM(contributions) as total_contributions,
    MAX(html_url) as html_url
FROM all_contributors
GROUP BY login
ORDER BY total_contributions DESC;
```

### Usar CTEs com funções de janela para classificação {#using-ctes-with-window-functions-for-ranking}

```sql
-- Rank contributors within each repo using CTE and window functions
WITH repo_contributors AS (
    SELECT
        repo,
        login,
        contributions,
        RANK() OVER (PARTITION BY repo ORDER BY contributions DESC) as rank_in_repo,
        SUM(contributions) OVER (PARTITION BY repo) as repo_total_contributions
    FROM (
        SELECT 'stackql' as repo, login, contributions
        FROM github.repos.contributors
        WHERE owner = 'stackql' AND repo = 'stackql'
        UNION ALL
        SELECT 'stackql-provider-registry' as repo, login, contributions
        FROM github.repos.contributors
        WHERE owner = 'stackql' AND repo = 'stackql-provider-registry'
    ) t
)
SELECT
    repo,
    login,
    contributions,
    rank_in_repo
FROM repo_contributors
ORDER BY repo, rank_in_repo;
```

### Várias CTEs em uma única consulta {#multiple-ctes-in-a-single-query}

Você pode definir várias CTEs separadas por vírgulas.

```sql
-- Analyze issues and releases together
WITH open_issues AS (
    SELECT number, title, created_at
    FROM github.issues.issues
    WHERE owner = 'stackql'
      AND repo = 'stackql'
      AND state = 'open'
),
recent_releases AS (
    SELECT tag_name, published_at
    FROM github.repos.releases
    WHERE owner = 'stackql'
      AND repo = 'stackql'
    ORDER BY published_at DESC
    LIMIT 5
)
SELECT
    'Open Issues' as category,
    COUNT(*) as count
FROM open_issues
UNION ALL
SELECT
    'Recent Releases' as category,
    COUNT(*) as count
FROM recent_releases;
```

## CTEs recursivas {#recursive-ctes}

Uma CTE recursiva faz referência a si mesma, de modo que uma única instrução pode percorrer uma hierarquia cuja profundidade não é conhecida de antemão.  O termo recursivo pode fazer join de um recurso de provider por uma coluna das linhas encontradas até o momento: cada iteração envia solicitações para as linhas que a iteração anterior produziu, até que uma iteração não produza nenhuma linha nova.  As CTEs recursivas estão disponíveis a partir do StackQL `v1.2.1025`; as versões anteriores recusavam `WITH RECURSIVE`.

```sql
WITH RECURSIVE cte_name (columns) AS (
    -- anchor: the starting rows, must not reference cte_name
    SELECT ...
    UNION [ALL]
    -- recursive term: references cte_name exactly once
    SELECT ... FROM cte_name JOIN ... WHERE ...
)
SELECT ... FROM cte_name;
```

### Regras {#recursive-cte-rules}

- Uma CTE recursiva é composta por um `SELECT` âncora, seguido de `UNION` ou `UNION ALL` e de um `SELECT` recursivo.  `ORDER BY` e `LIMIT` pertencem à consulta principal, não à definição da CTE.
- A âncora não pode fazer referência à CTE, e o termo recursivo deve fazer referência a ela exatamente uma vez.
- `UNION` remove as linhas duplicadas entre as iterações, de modo que o percurso de dados que contêm um ciclo termina quando nenhuma linha nova aparece.  `UNION ALL` mantém todas as linhas, inclusive as duplicadas.
- A lista de colunas após o nome da CTE é opcional.  Quando presente, ela deve ter o mesmo número de colunas que a âncora.
- `RECURSIVE` se aplica a toda a lista `WITH`.  Várias CTEs recursivas e CTEs não recursivas podem ser definidas juntas, e uma definição pode ler as CTEs definidas antes dela.  Não há suporte para duas CTEs que fazem referência uma à outra (recursão mútua), e um termo recursivo não pode ter o seu próprio `WITH`.

### Gerar uma série {#generating-a-series}

A âncora produz `1` e o termo recursivo soma um à linha anterior até que a condição `WHERE` o interrompa.  A consulta não precisa de nenhum provider e é uma forma rápida de verificar a sintaxe:

```sql
WITH RECURSIVE nums(n) AS (
  SELECT 1 AS n
  UNION ALL
  SELECT n + 1 AS n FROM nums WHERE n < 4
)
SELECT n FROM nums;
```

O resultado são as quatro linhas `1`, `2`, `3` e `4`.

### Percorrer uma hierarquia de recursos do Google Cloud {#walking-a-google-cloud-resource-hierarchy}

As pastas do Google Cloud podem ser aninhadas em até dez níveis abaixo de uma organização.  A âncora inicia o percurso com a organização, e o termo recursivo lista as pastas cujo `parent` é um contêiner encontrado na iteração anterior.  `depth` conta os níveis:

```sql
SET org_id = '123456789012';

WITH RECURSIVE containers(parent_name, depth) AS (
  SELECT 'organizations/' || $org_id AS parent_name, 0 AS depth
  UNION ALL
  SELECT f.name, c.depth + 1
  FROM containers AS c
  JOIN google.cloudresourcemanager.folders AS f ON f.parent = c.parent_name
)
SELECT parent_name, depth FROM containers;
```

Cada linha é um contêiner que pode conter projetos:

```
|----------------------------|-------|
|        parent_name         | depth |
|----------------------------|-------|
| organizations/123456789012 |     0 |
|----------------------------|-------|
| folders/111111111111       |     1 |
|----------------------------|-------|
| folders/222222222222       |     1 |
|----------------------------|-------|
| folders/333333333333       |     2 |
|----------------------------|-------|
```

Uma CTE posterior e a consulta principal podem fazer join de outros recursos com os contêineres.  Esta consulta lista todos os buckets do Cloud Storage de todos os projetos da organização, em qualquer profundidade de pasta.  As solicitações de buckets de um projeto começam assim que o projeto é encontrado, enquanto o percurso das pastas continua (consulte [Streaming e materialização](#streaming-and-materialization)):

```sql
SET org_id = '123456789012';

WITH RECURSIVE containers(parent_name) AS (
  SELECT 'organizations/' || $org_id AS parent_name
  UNION
  SELECT f.name
  FROM containers AS c
  JOIN google.cloudresourcemanager.folders AS f ON f.parent = c.parent_name
), project_inventory AS (
  SELECT c.parent_name, p.projectId
  FROM containers AS c
  JOIN google.cloudresourcemanager.projects AS p ON p.parent = c.parent_name
)
SELECT p.parent_name, p.projectId, b.name AS bucket_name, b.location AS bucket_location
FROM project_inventory AS p
JOIN google.storage.buckets AS b ON b.project = p.projectId;
```

Substitua o ID da organização pelo seu, ou inicie a âncora com `'folders/<folder id>'` para inventariar uma única subárvore de pastas.  A credencial precisa de permissão para listar pastas, projetos e buckets nesse escopo.

Para um contêiner sem subpastas, ou um projeto sem buckets, a API retorna uma resposta sem a lista esperada, e o StackQL grava uma mensagem como `error processing response: unknown key folders` no fluxo de diagnóstico.  As linhas estão completas e o status de saída é `0`.  Para manter essas mensagens fora de um pipeline, envie os diagnósticos para outro destino com [`--errfile`](/command-line-usage/global-flags), por exemplo:

```bash
stackql exec --output jsonl --errfile=/dev/null -i bucket-inventory.iql | jq .
```

### Percorrer o AWS Organizations {#walking-aws-organizations}

A API do AWS Organizations lista as unidades organizacionais (UOs) e as contas imediatamente abaixo de um único pai por vez.  Aqui, a âncora lê a raiz da organização, para que nenhum ID fique fixado no código, e o termo recursivo lista as UOs abaixo de cada UO encontrada até o momento.  Em seguida, a consulta principal lista as contas da raiz e de todas as UOs:

```sql
WITH RECURSIVE org_units(ou_id, ou_name, depth) AS (
  SELECT id AS ou_id, name AS ou_name, 0 AS depth
  FROM aws.organizations.roots
  WHERE region = 'us-east-1'
  UNION ALL
  SELECT u.id, u.name, o.depth + 1
  FROM org_units AS o
  JOIN aws.organizations.organizational_units_for_parents AS u
    ON u.parent_id = o.ou_id
  WHERE u.region = 'us-east-1'
)
SELECT o.depth, o.ou_name, a.id AS account_id, a.name AS account_name, a.state
FROM org_units AS o
JOIN aws.organizations.accounts_for_parents AS a ON a.parent_id = o.ou_id
WHERE a.region = 'us-east-1'
ORDER BY o.depth, o.ou_name, a.name;
```

Execute-a com as credenciais da conta de gerenciamento da organização ou de um administrador delegado.  A credencial é escolhida pelo nome do provider da relação, não pelas linhas: um ID de conta encontrado durante o percurso não troca as credenciais.  Para percorrer duas organizações em uma única instrução, vincule cada uma a um [alias de provider](/getting-started/provider-sessions#provider-aliases) com as suas próprias credenciais e dê a cada alias a sua própria CTE recursiva na mesma lista `WITH`.

### Limites {#recursive-cte-limits}

Uma CTE recursiva pode executar o seu termo recursivo no máximo 1.024 vezes e pode produzir no máximo 100.000 linhas, contando as duplicadas que `UNION` remove depois.  Uma consulta que precise de mais falha com `omnisdk: recursive iteration limit 1024 exceeded` ou `omnisdk: recursive row limit 100000 exceeded`.

`LIMIT` na consulta principal não interrompe a recursão.  Sem uma condição que encerre o termo recursivo, a consulta comentada abaixo retorna as suas cinco linhas e depois falha quando a recursão atinge o limite de iterações:

```sql
/*
WITH RECURSIVE nums(n) AS (
  SELECT 1 AS n
  UNION ALL
  SELECT n + 1 AS n FROM nums
)
SELECT n FROM nums LIMIT 5;
-- FAILS with omnisdk: recursive iteration limit 1024 exceeded
*/
```

Dê a todo termo recursivo uma condição que o encerre: um `WHERE` em um contador, ou um join que não encontre mais filhos, como nos percursos de hierarquia acima.

### Streaming e materialização {#streaming-and-materialization}

Por padrão, a consulta principal lê as linhas da CTE recursiva enquanto a recursão ainda está em execução, com uma linha de leitura antecipada em cada estágio.  As solicitações que dependem dessas linhas, como a listagem de buckets acima, começam antes de o percurso terminar, e `--output jsonl` grava as primeiras linhas do resultado mais cedo.  A chave `recursiveRowsAhead` de [`--preview`](/command-line-usage/global-flags) altera a leitura antecipada, por exemplo `--preview '{"recursiveRowsAhead": 4}'`.

Uma CTE recursiva lida mais de uma vez, por exemplo, em um join consigo mesma na consulta principal ou lida por duas CTEs posteriores, é materializada automaticamente: a recursão termina antes que essas leituras comecem.

A [variável de sessão](/getting-started/session-variables) `recursive_materialize` faz com que toda consulta recursiva espere a sua recursão terminar com sucesso antes que a consulta principal comece.  Com streaming, uma recursão que falha no meio do caminho já passou linhas para a saída; com `recursive_materialize` definida, uma recursão com falha não retorna nenhuma linha, apenas o erro:

```sql
SET recursive_materialize = true;

WITH RECURSIVE nums(n) AS (
  SELECT 1 AS n
  UNION ALL
  SELECT n + 1 AS n FROM nums WHERE n < 4
)
SELECT n FROM nums;

SELECT $recursive_materialize AS enabled;
UNSET recursive_materialize;
```

A variável aceita somente `true` ou `false`, é lida como `false` quando não foi definida e volta a `false` com `UNSET`.

### Pelo servidor MCP {#recursive-ctes-through-the-mcp-server}

O [servidor MCP](/command-line-usage/mcp) classifica uma instrução `WITH RECURSIVE` como `unknown`, porque o efeito de cada iteração não pode ser determinado antes de ela ser executada.  `read_only` a recusa, `safe` e `delete_safe` pedem aprovação e `full_access` a executa.

## Práticas recomendadas {#best-practices}

1. **Use CTEs para facilitar a leitura**: divida consultas complexas em componentes lógicos e nomeados.
2. **Combine com funções de janela**: as CTEs funcionam bem com funções de janela para análises avançadas.
3. **Encadeie várias CTEs**: faça referência a CTEs anteriores nas posteriores para construir uma lógica complexa passo a passo.
4. **Considere o desempenho**: embora as CTEs melhorem a legibilidade, CTEs muito grandes podem afetar o desempenho. Teste com os volumes de dados reais.
5. **Encerre toda recursão**: dê a cada termo recursivo uma condição ou um join que acabe não retornando nenhuma linha, e prefira `UNION` quando os dados puderem conter ciclos.

Para obter mais informações sobre CTEs não recursivas, consulte [https://sqlite.org/lang_with.html](https://sqlite.org/lang_with.html).
