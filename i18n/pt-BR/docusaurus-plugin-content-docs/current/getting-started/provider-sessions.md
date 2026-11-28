---
title: Sessões de provider e segredos
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - sessões de provider
  - várias contas
  - credenciais
  - segredos
  - keychain
description: "Sessões de provider no StackQL: vincular aliases com credenciais, tenancy e valores padrão próprios, substituir campos de credenciais e guardar segredos na memória ou no SO."
image: "/img/stackql-featured-image.png"
---

Veja também:  
[[` SET `]](/language-spec/set) [[` UNSET `]](/language-spec/unset) [[ Variáveis de sessão ]](/getting-started/session-variables) [[ Opções globais ]](/command-line-usage/global-flags)

Uma sessão pode vincular um provider a um alias com credenciais, rótulo de tenancy, valores padrão de parâmetros e limites de concorrência de solicitações próprios, de modo que várias contas ou tenants do mesmo provider podem ser consultados em uma sessão, e em uma instrução.  Os campos de credenciais também podem ser substituídos para a sessão, e os segredos podem ficar na memória da sessão ou, com uma ativação explícita do operador, no repositório de segredos do sistema operacional.  A partir da `v1.1.959`, uma sessão também pode definir valores padrão de tuning e de parâmetros para um provider canônico e sobrepor patches aos documentos de provider.  Tudo isso é configurado com [`SET`](/language-spec/set) e [`UNSET`](/language-spec/unset); aliases, substituições de credenciais e segredos de sessão estão disponíveis a partir do StackQL `v1.0`.  A configuração da próxima [transação](/language-spec/transactions#transaction-configuration) da sessão, `$.transaction`, é definida da mesma forma.

Tudo o que é descrito aqui tem como escopo a sessão atual.  Conexões independentes a um servidor `stackql srv` não compartilham vinculações nem segredos, e cada solicitação MCP é uma sessão própria; por isso, ao usar o servidor MCP, configure e consulte em um único lote de instruções.  O servidor MCP classifica esse lote como `unknown`; portanto, ele [requer aprovação](/command-line-usage/mcp#statement-classification), a menos que o servidor seja executado no modo `full_access`, e é recusado no modo `read_only`.

## Aliases de provider {#provider-aliases}

`SET "$.providers.<alias>"` vincula um alias a um provider.  O valor é um documento JSON contido em uma string:

| Chave | Obrigatório | Descrição |
|--|--|--|
| `provider` | Sim | O provider canônico para o qual o alias é resolvido, por exemplo `aws`. |
| `tenancy` | Sim | Um rótulo de agrupamento, como o nome de uma conta ou de um tenant.  O StackQL não o verifica junto ao provider. |
| `auth` | Um entre `auth` e `auth_secret` | Um documento de autenticação no formato de alias, que difere da entrada do provider no objeto [`--auth`](/command-line-usage/global-flags): para a AWS, as chaves são `access_key_id_env_var` e `secret_access_key_env_var`, não `keyIDenvvar` e `credentialsenvvar`, e uma chave que o formato de alias não reconhece gera o erro `invalid session configuration field or type`.  O alias não usa as credenciais do provider canônico. |
| `auth_secret` | Um entre `auth` e `auth_secret` | O nome de um [segredo de sessão](#session-secrets) que contém o documento de autenticação. |
| `params` | Não | Valores padrão para os parâmetros declarados do provider, incluindo os parâmetros de servidor declarados.  Um predicado na consulta substitui um valor padrão. |
| `tuning` | Não | Limites `max_concurrent` e `max_per_host` para as solicitações do alias e, a partir da `v1.1.959`, `page_limit`, `proxy_port`, `retry_tries` e `retry_rate` (consulte [Valores padrão do provider](#provider-defaults)).  Aliases que compartilham provider e tenancy compartilham esses controles e precisam declarar o mesmo tuning. |
<br/>
O exemplo a seguir vincula duas contas da AWS a aliases separados, cada um lendo as suas chaves de variáveis de ambiente com nomes diferentes, e consulta as duas em uma instrução:

```sql
SET "$.providers.production" = '{
  "provider": "aws",
  "tenancy": "production-account",
  "auth": {
    "type": "aws_signing_v4",
    "access_key_id_env_var": "PRODUCTION_AWS_ACCESS_KEY_ID",
    "secret_access_key_env_var": "PRODUCTION_AWS_SECRET_ACCESS_KEY"
  },
  "params": {"region": "ap-southeast-2"},
  "tuning": {"max_concurrent": 4, "max_per_host": 4}
}';

SET "$.providers.development" = '{
  "provider": "aws",
  "tenancy": "development-account",
  "auth": {
    "type": "aws_signing_v4",
    "access_key_id_env_var": "DEVELOPMENT_AWS_ACCESS_KEY_ID",
    "secret_access_key_env_var": "DEVELOPMENT_AWS_SECRET_ACCESS_KEY"
  },
  "params": {"region": "ap-southeast-2"},
  "tuning": {"max_concurrent": 2}
}';

SELECT name, 'production' AS account FROM production.s3.buckets
UNION ALL
SELECT name, 'development' AS account FROM development.s3.buckets;
```

As referências a variáveis de ambiente são resolvidas a partir do ambiente do processo do StackQL; não existe um ambiente local da sessão.  Credenciais temporárias da AWS também precisam do campo de token de sessão ou da referência à variável de ambiente correspondente.

Um alias se comporta como o seu provider em instruções de metadados e de dados: `SHOW`, `DESCRIBE`, `SELECT`, `INSERT`, `UPDATE`, `DELETE` e `EXEC` aceitam o alias no lugar do nome do provider.  Os aliases não se estendem às relações nativas integradas nem às relações de IaC em versão prévia.  Ramos de `UNION ALL` que usam aliases diferentes são executados em sequência.

Cada consulta tira um snapshot independente das credenciais do alias.  Alterar uma vinculação afeta as consultas posteriores, não uma que já esteja em execução.  `UNSET "$.providers.<alias>"` remove a vinculação.

## Substituir campos de credenciais {#overriding-credential-fields}

`SET "$.auth.<provider>.<field>"` altera um campo do contexto de autenticação de um provider para a sessão; os nomes dos campos são as chaves da entrada do provider em `--auth`:

```sql
SET "$.auth.github.password_var" = 'GITHUB_TOKEN_READONLY';
SELECT name FROM github.repos.repos WHERE org = 'stackql';
UNSET "$.auth.github.password_var";
```

`SET "$.auth.<provider>"` substitui todo o documento de autenticação do provider para a sessão, no formato de `--auth`, por exemplo para passar a usar uma [role assumida da AWS](/ai/how-tos/authenticate-stackql-to-aws#assume-a-role):

```sql
SET "$.auth.aws" = '{"type": "aws_assume_role", "keyIDenvvar": "AWS_ACCESS_KEY_ID", "credentialsenvvar": "AWS_SECRET_ACCESS_KEY", "aws_role_arn": "arn:aws:iam::123456789012:role/StackQLReadOnly"}';
```

Assim como nos aliases, a alteração se aplica às consultas iniciadas depois do `SET`.  Consultas a um provider cuja autenticação foi removida, ou cujo alias não tem um `auth` utilizável, falham antes de qualquer solicitação ser enviada.

## Valores padrão do provider {#provider-defaults}

A partir da `v1.1.959`, `SET "$.tuning_by_provider.<provider>"` e `SET "$.params_by_provider.<provider>"` definem valores padrão de tuning das solicitações e de parâmetros para um provider canônico pelo resto da sessão, sem vincular um alias:

```sql
SET "$.tuning_by_provider.google" = '{"page_limit": 3}';
SET "$.params_by_provider.google" = '{"maxResults": "200"}';
```

| Chave de tuning | Descrição |
|--|--|
| `page_limit` | Número máximo de páginas lidas por recurso.  `0` herda o valor e um valor negativo remove o limite. |
| `max_concurrent`, `max_per_host` | Limites de concorrência de solicitações. |
| `retry_tries`, `retry_rate` | Tentativas e taxa de novas tentativas HTTP, com o mesmo significado das configurações globais de novas tentativas do mecanismo. |
| `proxy_port` | Substitui a porta do proxy que o transporte HTTP seleciona para uma solicitação.  `0` herda o valor e `-1` restaura a porta do próprio transporte.  O transporte continua decidindo quais solicitações usam um proxy, incluindo as exclusões de `NO_PROXY`; `--http.proxy.port` continua configurando o transporte do registro. |

<br/>

Um limite de páginas é resolvido a partir do `tuning.page_limit` de um alias, depois do tuning do provider canônico e depois de [`--http.response.pageLimit`](/command-line-usage/global-flags).  Para leituras que declaram um parâmetro de consulta `maxResults`, o valor vem do próprio predicado da consulta, depois do `params.maxResults` de um alias, depois dos parâmetros do provider canônico e depois de `--http.response.maxResults`.  Cada `SET` substitui o objeto desse provider; `UNSET` em qualquer um dos caminhos restaura os valores padrão herdados.  Novas sessões de cliente de um servidor `stackql srv` herdam esses valores padrão da configuração do servidor, e as alterações posteriores ficam restritas à sessão.

## Mesclagem de documentos {#document-merge}

`SET "$.document_merge"` sobrepõe patches aos documentos de provider na sessão atual, de modo que as descrições de documentos, as consultas orientadas por documentos e as execuções de [IaC nativa](/getting-started/native-iac) posteriores usem a view com os patches aplicados, enquanto a cópia do registro permanece inalterada.  O valor é um objeto JSON com um array `patches`, no qual cada patch indica um serviço orientado por documentos e o fragmento a ser mesclado nele, ou `@` seguido do caminho absoluto de um arquivo JSON no host do StackQL:

```sql
SET "$.document_merge" = '{"patches":[{"service":"stackql_unstable_google.compute","merge":{"components":{"x-stackQL-resources":{"networks":{"methods":{"list":{"response":{"objectKey":"$.items"}}}}}}}}]}';
-- or read the same configuration from a file on the StackQL host
SET "$.document_merge" = '@/absolute/path/merge.json';
UNSET "$.document_merge";
```

- Disponível a partir do StackQL `v1.1.959`.
- Cada `SET` substitui todo o conjunto de patches em relação aos documentos base; portanto, inclua todos os fragmentos de que você precisa, na ordem.  Um `SET` com falha mantém a view anterior, um array `patches` vazio é recusado e `UNSET` restaura a base.
- A view mesclada é criada em `<approot>/cache/document-views`, a menos que um objeto `doc_cache` ao lado de `patches` indique outro diretório (`{"patches": [...], "doc_cache": {"dir": "/path/to/cache"}}`); `"fresh": true` é recusado, então use um novo diretório de cache.  Mantenha o cache disponível enquanto houver leitores usando-o.
- A criação da view cria links simbólicos para os documentos base.  No Windows, isso exige um processo com permissão para criar links simbólicos (Modo de Desenvolvedor ou uma sessão com privilégios elevados); caso contrário, o `SET` falha com `A required privilege is not held by the client`.
- O JSON inline segue o escape de strings SQL; use a forma `@file` para patches que incorporam programas ou muitas aspas.  Os caminhos de arquivo se referem ao sistema de arquivos do processo do StackQL, não ao de um cliente SQL remoto.

## Segredos de sessão {#session-secrets}

Por padrão, toda sessão tem um repositório de segredos somente em memória, sem necessidade de configuração.  `SET "$.secrets.<name>"` armazena uma string literal, normalmente um documento de autenticação JSON, e um alias de provider faz referência a ela com `auth_secret`:

```sql
SET "$.secrets.production" = '{"type":"aws_signing_v4","access_key_id_env_var":"PRODUCTION_AWS_ACCESS_KEY_ID","secret_access_key_env_var":"PRODUCTION_AWS_SECRET_ACCESS_KEY"}';
SET "$.providers.production" = '{"provider":"aws","tenancy":"production-account","auth_secret":"production","params":{"region":"ap-southeast-2"}}';

SELECT name FROM production.s3.buckets;

UNSET "$.secrets.production";
```

Fazer a rotação de um segredo afeta as consultas posteriores; excluí-lo faz os usos posteriores falharem.  Uma nova sessão recebe um repositório novo e vazio, e encerrar a sessão o libera.  `UNSET "$.secret_store"` descarta a vinculação atual do repositório e recomeça com a memória da sessão vazia.

O uso normal de credenciais e as instruções `SET` que armazenam variáveis ou configuração não gravam segredos no backend SQL.  Colocar dados sensíveis em uma variável ou tabela comum é responsabilidade do chamador.

## Repositórios de segredos persistentes do sistema operacional {#persistent-os-secret-stores}

O armazenamento persistente vem desabilitado por padrão e só pode ser habilitado pelo operador, ao iniciar o StackQL com `--allow-persistent-secrets`; o SQL não pode concedê-lo.  Com a opção definida, uma sessão seleciona um repositório do sistema operacional com:

```sql
SET "$.secret_store" = '{"backend": "os", "namespace": "stackql/provider-auth"}';
```

O repositório é o macOS Keychain, o Linux Secret Service (`secret-tool` com um serviço de sessão em funcionamento) ou o Windows Credential Manager.  Somente o backend `os` é aceito: repositórios em arquivo simples, caminhos de arquivo e qualquer fallback implícito para arquivo são rejeitados mesmo com a opção definida, e um mecanismo do sistema operacional indisponível gera uma falha em vez de recorrer a um arquivo.

Os valores gravados em um repositório do sistema operacional sobrevivem à sessão SQL e são excluídos explicitamente com `UNSET "$.secrets.<name>"`.  Redefinir a vinculação do repositório não exclui os valores já persistidos.  O acesso ao repositório é determinado pela identidade do processo do StackQL no sistema operacional; um namespace não é um controle de acesso por usuário, então não trate essa ativação explícita como um repositório de segredos multiusuário.

## Valores de segredos no SQL {#secret-values-in-sql}

Os valores de segredos nunca são desreferenciados no SQL, a menos que o operador inicie o StackQL com `--allow-secret-dereference`.  Com essa opção, referências como `"$secrets.production"`, `"$secrets.production.credentials"`, `"$auth.github.password"` e `"$providers.production.auth.credentials"` são resolvidas em expressões:

```sql
SELECT upper("$secrets.production.credentials") AS credential;

/*
-- the same statement in a session started without --allow-secret-dereference
SELECT upper("$secrets.production.credentials") AS credential;
-- FAILS with secret variable dereferencing is disabled
*/
```

Em uma sessão iniciada sem a opção, a mesma instrução é recusada antes de qualquer avaliação, como mostra a cópia comentada.  A opção é um reconhecimento de que valores desreferenciados explicitamente podem entrar na preparação (staging) do SQL, nos resultados, nos logs e nos artefatos de consulta persistidos.  A autenticação normal dos providers não precisa dela.

## Permissões {#permissions}

Com o [gerenciamento de acesso](/command-line-usage/access-management) habilitado, ler variáveis e segredos exige `session/variables:read`, e `SET` ou `UNSET` exige `session/config:write`.  Um alias resolvido é autorizado como o seu provider canônico antes da execução.  Propriedade e concessões por variável e por segredo não estão implementadas.
