---
title: Login e federação
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - autenticação
  - oauth
  - aws iam identity center
  - sso
  - federação de identidade da carga de trabalho
  - github actions oidc
description: "Fazer login nos providers do StackQL com AUTH LOGIN (OAuth, AWS IAM Identity Center) ou trocar tokens de identidade de CI e do Kubernetes por credenciais com a federação de cargas de trabalho."
image: "/img/stackql-featured-image.png"
---

Veja também:  
[[` AUTH `]](/language-spec/auth) [[ Usar um provider ]](/getting-started/using-a-provider) [[ Sessões de provider ]](/getting-started/provider-sessions)

A maioria dos providers se autentica com variáveis de ambiente ou um arquivo de chave, conforme descrito em [Usar um provider](/getting-started/using-a-provider).  A partir da `v1.2.1025`, o StackQL também oferece suporte a duas formas de autenticação que não precisam de nenhum segredo de longa duração na máquina que o executa:

- **Login interativo**, para uma pessoa em um terminal: [`AUTH LOGIN`](/language-spec/auth) executa um fluxo de código de autorização do OAuth 2.0 para APIs que concedem acesso a um usuário conectado, ou um login de dispositivo do AWS IAM Identity Center (SSO) sem a AWS CLI.
- **Federação de cargas de trabalho**, para jobs de CI e pods do Kubernetes: o token de identidade que a plataforma emite para a carga de trabalho é trocado por credenciais de curta duração do provedor de nuvem quando uma solicitação precisa delas.

As duas formas são configuradas na entrada do provider no objeto JSON de [`--auth`](/command-line-usage/global-flags).

## Login com OAuth {#oauth-sign-in}

Use este fluxo quando uma API conceder acesso a um usuário conectado.  Registre um cliente OAuth público no servidor de autorização da API, habilite a concessão de código de autorização com PKCE S256 e registre o endereço de retorno de chamada exato `http://127.0.0.1:8765/callback`.  Solicite os escopos de que a API precisa, incluindo qualquer escopo que o servidor de autorização exija antes de emitir um token de atualização.

1. Coloque os endpoints e o ID do cliente no ambiente:

   ```bash
   export STACKQL_OAUTH_AUTHORIZE_URL='https://issuer.example/authorize'
   export STACKQL_OAUTH_TOKEN_URL='https://issuer.example/token'
   export STACKQL_OAUTH_CLIENT_ID='your-client-id'
   ```

2. Inicie o StackQL no terminal em que você fará login, substituindo `myprovider` pelo provider instalado e `read` pelos escopos de que a API precisa:

   ```bash
   stackql shell --auth='{
     "myprovider": {
       "type": "interactive",
       "authorization_url_env_var": "STACKQL_OAUTH_AUTHORIZE_URL",
       "token_url_env_var": "STACKQL_OAUTH_TOKEN_URL",
       "client_id_env_var": "STACKQL_OAUTH_CLIENT_ID",
       "redirect_uri": "http://127.0.0.1:8765/callback",
       "scopes": ["read"]
     }
   }'
   ```

3. Execute `AUTH LOGIN`.  O StackQL imprime o endereço a ser aberto e espera até três minutos pelo retorno de chamada:

   ```sql
   AUTH LOGIN myprovider INTERACTIVE;
   ```

   ```
   Open this URL to sign in: https://issuer.example/authorize?client_id=your-client-id&code_challenge=...&code_challenge_method=S256&redirect_uri=http%3A%2F%2F127.0.0.1%3A8765%2Fcallback&response_type=code&scope=read&state=...
   ```

   Abra-o em um navegador na mesma máquina e faça login.  O navegador mostra `Callback received. Return to StackQL for the sign-in result.` quando o StackQL recebe o código de autorização.

4. Execute consultas no provider na mesma sessão.  O StackQL atualiza o token de acesso antes de uma consulta quando necessário.

Uma consulta usa um único token de acesso do início ao fim.  Se o token expirar durante uma consulta e não puder ser atualizado, faça login novamente e execute a consulta de novo.  Não há comando para forçar uma atualização enquanto o token é válido; para fazer login novamente, execute `AUTH REVOKE myprovider;` e depois `AUTH LOGIN myprovider INTERACTIVE;` (o servidor de autorização pode reutilizar a sessão do navegador).

| Campo | Descrição |
|--|--|
| `type` | `interactive`. |
| `authorization_url`, `authorization_url_env_var` | O endpoint de autorização ou o nome de uma variável de ambiente que o contém.  Um dos dois é obrigatório para este fluxo. |
| `token_url`, `token_url_env_var` | O endpoint de token ou o nome de uma variável de ambiente que o contém. |
| `client_id`, `client_id_env_var` | O ID do cliente ou o nome de uma variável de ambiente que o contém. |
| `client_secret_env_var` | Para um cliente confidencial, o nome de uma variável de ambiente que contém o segredo dele. |
| `redirect_uri`, `redirect_uri_env_var` | O endereço de retorno de chamada; valor padrão: `http://127.0.0.1:8765/callback`.  Ele deve usar `http`, um endereço IP de loopback (`127.0.0.1` ou `::1`, não o nome `localhost`), uma porta explícita e um caminho, e deve corresponder ao endereço registrado no servidor de autorização.  Qualquer outro valor falha com `OAuth redirect URI must be an HTTP loopback address with an explicit port and callback path`. |
| `scopes`, `scopes_env_var` | Os escopos a solicitar ou o nome de uma variável de ambiente que os contém. |

<br/>

O login fica na memória da sessão e termina com o processo.

## AWS IAM Identity Center {#aws-iam-identity-center}

O próprio StackQL executa o login de dispositivo do IAM Identity Center e assina as solicitações da AWS com as credenciais temporárias da role do conjunto de permissões atribuída ao usuário conectado.  A AWS CLI não é necessária.  Você precisa de um conjunto de permissões que permita, na conta de destino, as consultas que deseja executar, por exemplo `ec2:DescribeVpcs` para a consulta abaixo.

1. Configure um perfil nomeado em `~/.aws/config`, ou no arquivo indicado por `AWS_CONFIG_FILE`, com a conta, a role do conjunto de permissões, a URL do portal e a região do Identity Center fornecidas pelo administrador da AWS:

   ```ini
   [profile engineering]
   sso_session = company
   sso_account_id = 123456789012
   sso_role_name = ReadOnlyAccess
   [sso-session company]
   sso_start_url = https://example.awsapps.com/start
   sso_region = us-east-1
   sso_registration_scopes = sso:account:access
   ```

   O perfil deve fazer referência a uma seção `[sso-session ...]`.  Um perfil com `sso_start_url` no próprio perfil (a forma legada) falha com `auth: AWS profile "engineering" uses legacy inline SSO; configure sso_session and a matching [sso-session ...] section`.

2. Inicie o StackQL com o perfil indicado em `aws_profile` (sem ele, `AWS_PROFILE` seleciona o perfil).  Limpar as variáveis de chave da AWS para este comando permite que o perfil forneça as credenciais; use um perfil sem chaves estáticas no arquivo de credenciais compartilhado e sem `credential_process`:

   ```bash
   env -u AWS_ACCESS_KEY_ID -u AWS_SECRET_ACCESS_KEY -u AWS_SESSION_TOKEN \
     stackql shell --auth='{"aws":{"type":"aws_identity_center","aws_profile":"engineering"}}'
   ```

3. Faça login no mesmo shell:

   ```sql
   AUTH LOGIN aws INTERACTIVE;
   ```

   ```
   Open this URL to sign in: https://device.sso.us-east-1.amazonaws.com/
   Enter code: ABCD-EFGH
   ```

   Abra o endereço, digite o código e aprove a solicitação.  Adicione `"open_browser": true` à entrada `aws` para que o StackQL também abra o navegador padrão; ele continua imprimindo o endereço e o código e, se o navegador não puder ser iniciado, informa isso e deixa o endereço para ser aberto manualmente.

4. Faça consultas com as credenciais da role.  A região da consulta é independente de `sso_region`:

   ```sql
   SELECT vpc_id, cidr_block
   FROM aws.ec2.vpcs
   WHERE region = 'ap-southeast-2';
   ```

Uma consulta antes do login falha com `AWS IAM Identity Center sign-in required; run AUTH LOGIN aws INTERACTIVE with the selected SSO profile`, sem iniciar um login.

O StackQL salva o login no diretório `aws-sso`, dentro da raiz da aplicação ([`--approot`](/command-line-usage/global-flags), valor padrão: `.stackql` no diretório de trabalho).  Um processo posterior do StackQL com a mesma raiz da aplicação e a mesma configuração da AWS reutiliza o login, renovando as credenciais da role e atualizando o token do Identity Center conforme necessário, até que o token não possa mais ser atualizado.  Mantenha a raiz da aplicação em um sistema de arquivos local e privado.

Outro perfil que faz referência ao mesmo `sso_session` pode ser selecionado na mesma sessão sem fazer login novamente:

```sql
SET "$.auth.aws.aws_profile" = 'another-profile';
```

Um perfil que faz referência a outro `sso_session` precisa do seu próprio `AUTH LOGIN`.  `AUTH REVOKE aws;` exclui o login salvo; a próxima consulta retorna então o erro de login obrigatório, e o próximo login pode reutilizar a sessão da AWS no navegador.

## Federação de cargas de trabalho {#workload-federation}

Um sistema de CI ou um cluster do Kubernetes emite para a carga de trabalho um token de identidade do OpenID Connect.  Com um objeto `federation` na entrada `--auth` do provider, o StackQL obtém esse token e o troca por credenciais de curta duração da nuvem de destino: uma role da AWS assumida, um token de acesso do Google Cloud ou um token de acesso do Microsoft Entra.  A entrada não precisa de `type`.  Configure o provedor de nuvem para confiar no emissor do token, com restrição ao subject e ao público da carga de trabalho.

| Campo | Usado com | Descrição |
|--|--|--|
| `source` | todas as entradas | De onde vem o token de identidade: `github`, `gitlab`, `bitbucket`, `kubernetes` ou `keycloak`. |
| `target` | todas as entradas | `aws`, `gcp` ou `entra`.  `aws` funciona somente com providers que assinam as solicitações com o AWS SigV4, e esses providers aceitam somente `aws`. |
| `audience` | `github` | Obrigatório.  O público a solicitar ao GitHub, por exemplo `sts.amazonaws.com`. |
| `token_env_var` | `gitlab`, `bitbucket` | A variável de ambiente que contém o token.  Obrigatório para `gitlab`; para `bitbucket`, o valor padrão é `BITBUCKET_STEP_OIDC_TOKEN`. |
| `token_file`, `token_file_env_var` | `kubernetes` | O arquivo de token projetado ou o nome de uma variável de ambiente que contém o caminho dele.  O arquivo é lido sempre que uma nova troca é necessária. |
| `issuer_token_url`, `issuer_client_id_env_var`, `issuer_client_secret_env_var`, `issuer_scope` | `keycloak` | O endpoint de token e as credenciais do cliente (pelo nome da variável de ambiente) para uma concessão de credenciais do cliente no emissor. |
| `role_arn`, `role_arn_env_var`, `region`, `session_name` | `target` `aws` | A role a assumir (ou a variável que contém o ARN dela), a região do AWS STS e o nome da sessão da role (valor padrão: `omnisdk`). |
| `google_audience`, `google_service_account` | `target` `gcp` | O nome completo do recurso do provedor de pool de identidades da carga de trabalho (obrigatório) e, opcionalmente, uma conta de serviço a representar. |
| `exchange_url` | qualquer `target` | Substitui o endpoint padrão de troca de token. |

<br/>

Para `target` `entra`, a entrada do provider também precisa do `client_id` ou do `client_id_env_var` do registro de aplicativo, e de `tenant` ou `tenant_env_var`, a menos que `exchange_url` esteja definido.  O escopo solicitado tem como valor padrão `https://www.googleapis.com/auth/cloud-platform` para `gcp` e `https://management.azure.com/.default` para `entra`; `scopes` na entrada do provider o substitui.

### GitHub Actions {#github-actions}

Conceda `id-token: write` ao job e configure o provedor de nuvem para confiar em `https://token.actions.githubusercontent.com`, com o subject restrito ao seu repositório e à branch ou ao ambiente de implantação.  O StackQL solicita o token ao executor.  Este job lista os buckets do S3 com uma role da AWS assumida:

```yaml
jobs:
  inventory:
    runs-on: ubuntu-latest
    permissions:
      id-token: write
      contents: read
    env:
      STACKQL_AWS_ROLE_ARN: arn:aws:iam::123456789012:role/stackql-read-only
    steps:
      - uses: stackql/setup-stackql@v2
      - run: |
          stackql exec --output csv --auth='{"aws":{"federation":{
            "source": "github",
            "audience": "sts.amazonaws.com",
            "target": "aws",
            "role_arn_env_var": "STACKQL_AWS_ROLE_ARN",
            "region": "us-east-1"
          }}}' "SELECT name FROM aws.s3.buckets WHERE region = 'us-east-1'"
```

Fora de um executor, ou sem `id-token: write`, a consulta falha antes que qualquer solicitação seja enviada ao provedor de nuvem.

### GitLab CI {#gitlab-ci}

O GitLab grava o token na variável indicada em `id_tokens`, com o público que o provedor de nuvem espera.  Para o Microsoft Entra, esse público é `api://AzureADTokenExchange`, e o registro de aplicativo precisa de uma credencial federada para o projeto:

```yaml
inventory:
  id_tokens:
    AZURE_FEDERATION_TOKEN:
      aud: api://AzureADTokenExchange
  script:
    - >
      stackql exec --output csv --auth='{"azure":{
        "client_id_env_var": "AZURE_CLIENT_ID",
        "tenant_env_var": "AZURE_TENANT_ID",
        "federation": {"source": "gitlab", "target": "entra", "token_env_var": "AZURE_FEDERATION_TOKEN"}
      }}' "SELECT name, location FROM azure.resource.resource_groups WHERE subscription_id = '00000000-0000-0000-0000-000000000000'"
```

### Bitbucket Pipelines {#bitbucket-pipelines}

Defina `oidc: true` na etapa, registre o emissor e o público do espaço de trabalho no AWS IAM e permita que o subject da etapa assuma a role.  O Bitbucket coloca o token em `BITBUCKET_STEP_OIDC_TOKEN`, que é o valor padrão para essa origem:

```json
{"aws": {"federation": {"source": "bitbucket", "target": "aws", "role_arn_env_var": "STACKQL_AWS_ROLE_ARN", "region": "us-east-1"}}}
```

### Kubernetes {#kubernetes}

Execute o StackQL em um pod com uma conta de serviço dedicada e monte um token de conta de serviço projetado.  A política de confiança da role da AWS deve aceitar o emissor do cluster, o público `sts.amazonaws.com` e o subject `system:serviceaccount:<namespace>:<service-account>`.  O token é projetado com esse público:

```yaml
volumes:
  - name: federation
    projected:
      sources:
        - serviceAccountToken:
            audience: sts.amazonaws.com
            expirationSeconds: 3600
            path: token
```

Monte o volume em `/var/run/federation` no contêiner do StackQL e aponte a origem para o arquivo:

```json
{"aws": {"federation": {"source": "kubernetes", "token_file": "/var/run/federation/token", "target": "aws", "role_arn_env_var": "STACKQL_AWS_ROLE_ARN", "region": "us-east-1"}}}
```

### Keycloak {#keycloak}

Um emissor como o Keycloak pode fornecer o token por meio de uma concessão de credenciais do cliente.  No realm, crie um cliente OpenID Connect com a autenticação de cliente e as roles de conta de serviço habilitadas, e adicione um mapeador de público para que o token de acesso dele contenha o público em que o provedor de nuvem confia.  Para o Google Cloud, crie um provedor de pool de identidades da carga de trabalho OIDC para o realm e conceda ao principal mapeado acesso aos recursos que ele lê.  Com o ID e o segredo do cliente em `KEYCLOAK_CLIENT_ID` e `KEYCLOAK_CLIENT_SECRET`:

```json
{
  "google": {
    "federation": {
      "source": "keycloak",
      "target": "gcp",
      "issuer_token_url": "https://keycloak.example/realms/demo/protocol/openid-connect/token",
      "issuer_client_id_env_var": "KEYCLOAK_CLIENT_ID",
      "issuer_client_secret_env_var": "KEYCLOAK_CLIENT_SECRET",
      "google_audience": "//iam.googleapis.com/projects/123456789/locations/global/workloadIdentityPools/demo/providers/keycloak"
    }
  }
}
```

Uma consulta como `SELECT name FROM google.storage.buckets WHERE project = 'my-project';` é então executada com o token trocado.  Adicione `google_service_account` para representar uma conta de serviço em vez de usar diretamente o principal federado.
