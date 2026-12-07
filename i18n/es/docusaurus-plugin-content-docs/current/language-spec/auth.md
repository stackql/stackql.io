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
description: "AUTH en StackQL: iniciar sesión en un provider para la sesión actual con AUTH LOGIN ... INTERACTIVE y finalizar el inicio de sesión con AUTH REVOKE."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

Inicia sesión en un provider para la sesión actual o finaliza un inicio de sesión.  El inicio de sesión interactivo está disponible a partir de StackQL `v1.2.1025`.

Consulte también:  
[[ Inicio de sesión y federación ]](/getting-started/sign-in-and-federation) [[ Usar un provider ]](/getting-started/using-a-provider) [[` SET `]](/language-spec/set)

* * *

## Sintaxis {#syntax}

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
El nombre del provider tal como se usa en las consultas, por ejemplo `aws`.  Obligatorio.

__*INTERACTIVE*__  
Inicia el flujo de inicio de sesión que configura la entrada del provider en [`--auth`](/command-line-usage/global-flags), imprime en el flujo de diagnóstico la dirección que se debe abrir (y, en un flujo de dispositivo, el código que se debe introducir) y espera a que termine el inicio de sesión:

| Entrada de `--auth` del provider | Flujo |
|--|--|
| `"type": "interactive"` con una URL de autorización | Código de autorización de OAuth 2.0 con PKCE, completado mediante una devolución de llamada a una dirección de bucle invertido del equipo local.  Consulte [Inicio de sesión con OAuth](/getting-started/sign-in-and-federation#oauth-sign-in). |
| `"type": "aws_identity_center"` | Autorización de dispositivos de AWS IAM Identity Center, completada en cualquier navegador.  Consulte [AWS IAM Identity Center](/getting-started/sign-in-and-federation#aws-iam-identity-center). |

<br/>

`AUTH LOGIN <provider> INTERACTIVE` para un provider sin una entrada de ese tipo falla con `auth: unknown type "interactive"`.  Sin `INTERACTIVE`, `AUTH LOGIN <provider>` sigue poniendo en marcha el inicio de sesión de dispositivo para una entrada `aws_identity_center`; para una entrada de OAuth o para credenciales basadas en claves no pone en marcha ningún inicio de sesión y solo comprueba que se puede cargar la credencial configurada del provider.

`AUTH REVOKE <provider>` finaliza un inicio de sesión de OAuth mantenido por la sesión y, en AWS IAM Identity Center, elimina el inicio de sesión guardado, de modo que la siguiente consulta necesita un nuevo `AUTH LOGIN`.  Las credenciales procedentes de variables de entorno o de archivos de claves no se revocan: para una cuenta de servicio, la instrucción falla con `service account credentials cannot be revoked through AUTH REVOKE`.

Ambas instrucciones se ejecutan en el shell interactivo y en `stackql exec`.  El inicio de sesión pertenece a la sesión: un inicio de sesión de OAuth dura hasta que termina el proceso, y un inicio de sesión de AWS IAM Identity Center también se guarda bajo la raíz de la aplicación para procesos posteriores.  Con la [gestión de accesos](/command-line-usage/access-management) habilitada, `AUTH LOGIN` y `AUTH REVOKE` se rechazan; en su lugar, aprovisione las credenciales del provider mediante la configuración del host.

* * *

## Ejemplos {#examples}

### Iniciar sesión en AWS IAM Identity Center {#sign-in-to-aws-iam-identity-center}

El shell se inicia con una entrada `aws_identity_center` que nombra un perfil de AWS que usa `sso_session`.  `AUTH LOGIN` imprime una dirección y un código de verificación; tras la aprobación en un navegador, las consultas del mismo shell se firman con las credenciales temporales del rol:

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

Una consulta anterior al inicio de sesión falla con `AWS IAM Identity Center sign-in required; run AUTH LOGIN aws INTERACTIVE with the selected SSO profile`.

### Finalizar un inicio de sesión {#end-a-sign-in}

Después de `AUTH REVOKE`, el inicio de sesión de AWS guardado ya no existe, así que una consulta posterior falla con el error que exige iniciar sesión hasta que se vuelve a ejecutar `AUTH LOGIN`:

```sql
AUTH REVOKE aws;
```
