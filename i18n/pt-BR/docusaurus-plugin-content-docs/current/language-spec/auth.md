---
title: AUTH
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - auth login
  - auth revoke
  - oauth
  - aws iam identity center
  - sso
description: "AUTH no StackQL: fazer login em um provider na sessão atual com AUTH LOGIN ... INTERACTIVE e encerrar o login com AUTH REVOKE."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

Faz login em um provider na sessão atual ou encerra um login.  O login interativo está disponível a partir do StackQL `v1.2.1028`.

Veja também:  
[[ Login e federação ]](/getting-started/sign-in-and-federation) [[ Usar um provider ]](/getting-started/using-a-provider) [[` SET `]](/language-spec/set)

* * *

## Sintaxe {#syntax}

*authStatement::=*

<RailroadDiagram
type="auth"
/>

&nbsp;  
&nbsp;  

```sql
AUTH LOGIN <provider> [ INTERACTIVE ];
AUTH REVOKE <provider>;
```

__*provider*__  
O nome do provider como é usado nas consultas, por exemplo `aws`.  Obrigatório.

__*INTERACTIVE*__  
Inicia o fluxo de login que a entrada [`--auth`](/command-line-usage/global-flags) do provider configura, imprime o endereço a ser aberto (e, em um fluxo de dispositivo, o código a ser digitado) no fluxo de diagnóstico e espera o login terminar:

| Entrada `--auth` do provider | Fluxo |
|--|--|
| `"type": "interactive"` com uma URL de autorização | Código de autorização do OAuth 2.0 com PKCE, concluído por um retorno de chamada para um endereço de loopback na máquina local.  Consulte [Login com OAuth](/getting-started/sign-in-and-federation#oauth-sign-in). |
| `"type": "aws_identity_center"` | Autorização de dispositivo do AWS IAM Identity Center, concluída em qualquer navegador.  Consulte [AWS IAM Identity Center](/getting-started/sign-in-and-federation#aws-iam-identity-center). |

<br/>

`AUTH LOGIN <provider> INTERACTIVE` para um provider sem essa entrada falha com `auth: unknown type "interactive"`.  Sem `INTERACTIVE`, `AUTH LOGIN <provider>` ainda inicia o login de dispositivo para uma entrada `aws_identity_center`; para uma entrada OAuth ou para credenciais baseadas em chaves, ele não inicia nenhum login e apenas verifica se a credencial configurada do provider pode ser carregada.

`AUTH REVOKE <provider>` encerra um login OAuth mantido pela sessão e, no caso do AWS IAM Identity Center, exclui o login salvo, de modo que a próxima consulta precisa de um novo `AUTH LOGIN`.  As credenciais de variáveis de ambiente ou de arquivos de chave não são revogadas: para uma conta de serviço, a instrução falha com `service account credentials cannot be revoked through AUTH REVOKE`.

As duas instruções são executadas no shell interativo e em `stackql exec`.  O login pertence à sessão: um login OAuth dura até o fim do processo, e um login do AWS IAM Identity Center também é salvo na raiz da aplicação para processos posteriores.  Com o [gerenciamento de acesso](/command-line-usage/access-management) habilitado, `AUTH LOGIN` e `AUTH REVOKE` são recusados; em vez disso, provisione as credenciais dos providers pela configuração do host.

* * *

## Exemplos {#examples}

### Fazer login no AWS IAM Identity Center {#sign-in-to-aws-iam-identity-center}

O shell é iniciado com uma entrada `aws_identity_center` que indica um perfil da AWS que usa um `sso_session`.  `AUTH LOGIN` imprime um endereço e um código de verificação; depois da aprovação em um navegador, as consultas no mesmo shell são assinadas com as credenciais temporárias da role:

```bash
env -u AWS_ACCESS_KEY_ID -u AWS_SECRET_ACCESS_KEY -u AWS_SESSION_TOKEN \
  stackql shell --auth='{"aws":{"type":"aws_identity_center","aws_profile":"engineering"}}'
```

```sql
AUTH LOGIN aws INTERACTIVE;

SELECT vpc_id, cidr_block
FROM aws.ec2.vpcs
WHERE region = 'ap-southeast-2';
```

Uma consulta antes do login falha com `AWS IAM Identity Center sign-in required; run AUTH LOGIN aws INTERACTIVE with the selected SSO profile`.

### Encerrar um login {#end-a-sign-in}

Depois de `AUTH REVOKE`, o login salvo da AWS deixa de existir, então uma consulta posterior falha com o erro de login obrigatório até que `AUTH LOGIN` seja executado de novo:

```sql
AUTH REVOKE aws;
```
