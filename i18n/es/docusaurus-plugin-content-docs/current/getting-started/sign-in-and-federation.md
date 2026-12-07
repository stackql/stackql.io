---
title: Inicio de sesión y federación
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - autenticación
  - oauth
  - aws iam identity center
  - sso
  - federación de identidades de carga de trabajo
  - github actions oidc
description: "Iniciar sesión en los providers de StackQL de forma interactiva con AUTH LOGIN (código de autorización de OAuth, AWS IAM Identity Center) o intercambiar tokens de identidad de CI y Kubernetes por credenciales de la nube con la federación de cargas de trabajo."
image: "/img/stackql-featured-image.png"
---

Consulte también:  
[[` AUTH `]](/language-spec/auth) [[ Usar un provider ]](/getting-started/using-a-provider) [[ Sesiones de provider ]](/getting-started/provider-sessions)

La mayoría de los providers se autentican a partir de variables de entorno o de un archivo de claves, como se describe en [Usar un provider](/getting-started/using-a-provider).  A partir de `v1.2.1025`, StackQL también admite dos formas de autenticación que no necesitan ningún secreto de larga duración en el equipo que lo ejecuta:

- **Inicio de sesión interactivo**, para una persona en un terminal: [`AUTH LOGIN`](/language-spec/auth) ejecuta un flujo de código de autorización de OAuth 2.0 para las API que conceden acceso a un usuario que ha iniciado sesión, o un inicio de sesión de dispositivo de AWS IAM Identity Center (SSO) sin la AWS CLI.
- **Federación de cargas de trabajo**, para trabajos de CI y pods de Kubernetes: el token de identidad que la plataforma emite para la carga de trabajo se intercambia por credenciales de la nube de corta duración cuando una solicitud las necesita.

Ambas se configuran en la entrada del provider del objeto JSON de [`--auth`](/command-line-usage/global-flags).

## Inicio de sesión con OAuth {#oauth-sign-in}

Use este flujo cuando una API concede acceso a un usuario que ha iniciado sesión.  Registre un cliente OAuth público en el servidor de autorización de la API, habilite la concesión de código de autorización con PKCE S256 y registre la dirección de devolución de llamada exacta `http://127.0.0.1:8765/callback`.  Solicite los scopes que necesita la API, incluido cualquier scope que el servidor de autorización exija antes de emitir un token de actualización.

1. Ponga los endpoints y el ID de cliente en el entorno:

   ```bash
   export STACKQL_OAUTH_AUTHORIZE_URL='https://issuer.example/authorize'
   export STACKQL_OAUTH_TOKEN_URL='https://issuer.example/token'
   export STACKQL_OAUTH_CLIENT_ID='your-client-id'
   ```

2. Inicie StackQL en el terminal en el que vaya a iniciar sesión, sustituyendo `myprovider` por el provider instalado y `read` por los scopes que necesita la API:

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

3. Ejecute `AUTH LOGIN`.  StackQL imprime la dirección que se debe abrir y espera hasta tres minutos la devolución de llamada:

   ```sql
   AUTH LOGIN myprovider INTERACTIVE;
   ```

   ```
   Open this URL to sign in: https://issuer.example/authorize?client_id=your-client-id&code_challenge=...&code_challenge_method=S256&redirect_uri=http%3A%2F%2F127.0.0.1%3A8765%2Fcallback&response_type=code&scope=read&state=...
   ```

   Ábrala en un navegador del mismo equipo e inicie sesión.  El navegador muestra `Callback received. Return to StackQL for the sign-in result.` cuando StackQL tiene el código de autorización.

4. Ejecute consultas contra el provider en la misma sesión.  StackQL actualiza el token de acceso antes de una consulta cuando lo necesita.

Una consulta usa un mismo token de acceso de principio a fin.  Si el token caduca durante una consulta y no se puede actualizar, vuelva a iniciar sesión y vuelva a ejecutar la consulta.  No hay ningún comando para forzar una actualización mientras el token es válido; para volver a iniciar sesión, ejecute `AUTH REVOKE myprovider;` y después `AUTH LOGIN myprovider INTERACTIVE;` (el servidor de autorización puede reutilizar la sesión del navegador).

| Campo | Descripción |
|--|--|
| `type` | `interactive`. |
| `authorization_url`, `authorization_url_env_var` | El endpoint de autorización, o el nombre de una variable de entorno que lo contiene.  Uno de los dos es obligatorio para este flujo. |
| `token_url`, `token_url_env_var` | El endpoint de token, o el nombre de una variable de entorno que lo contiene. |
| `client_id`, `client_id_env_var` | El ID de cliente, o el nombre de una variable de entorno que lo contiene. |
| `client_secret_env_var` | Para un cliente confidencial, el nombre de una variable de entorno que contiene su secreto. |
| `redirect_uri`, `redirect_uri_env_var` | La dirección de devolución de llamada; valor predeterminado: `http://127.0.0.1:8765/callback`.  Debe usar `http`, una dirección IP de bucle invertido (`127.0.0.1` o `::1`, no el nombre `localhost`), un puerto explícito y una ruta, y debe coincidir con la dirección registrada en el servidor de autorización.  Cualquier otra cosa falla con `OAuth redirect URI must be an HTTP loopback address with an explicit port and callback path`. |
| `scopes`, `scopes_env_var` | Los scopes que se solicitan, o el nombre de una variable de entorno que los contiene. |

<br/>

La sesión mantiene el inicio de sesión en memoria, y este termina con el proceso.

## AWS IAM Identity Center {#aws-iam-identity-center}

StackQL ejecuta por sí mismo el inicio de sesión de dispositivo de IAM Identity Center y firma las solicitudes de AWS con las credenciales temporales del rol del conjunto de permisos asignado al usuario que ha iniciado sesión.  No se necesita la AWS CLI.  Necesita un conjunto de permisos que permita las consultas que quiere ejecutar en la cuenta de destino, por ejemplo `ec2:DescribeVpcs` para la consulta siguiente.

1. Configure un perfil con nombre en `~/.aws/config`, o en el archivo indicado por `AWS_CONFIG_FILE`, con la cuenta, el rol del conjunto de permisos, la URL del portal y la región de Identity Center que le facilite su administrador de AWS:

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

   El perfil debe hacer referencia a una sección `[sso-session ...]`.  Un perfil con `sso_start_url` en el propio perfil (la forma heredada) falla con `auth: AWS profile "engineering" uses legacy inline SSO; configure sso_session and a matching [sso-session ...] section`.

2. Inicie StackQL con el perfil indicado en `aws_profile` (sin él, `AWS_PROFILE` selecciona el perfil).  Quitar las variables de claves de AWS para este comando permite que el perfil proporcione las credenciales; use un perfil sin claves estáticas en el archivo de credenciales compartido y sin `credential_process`:

   ```bash
   env -u AWS_ACCESS_KEY_ID -u AWS_SECRET_ACCESS_KEY -u AWS_SESSION_TOKEN \
     stackql shell --auth='{"aws":{"type":"aws_identity_center","aws_profile":"engineering"}}'
   ```

3. Inicie sesión desde el mismo shell:

   ```sql
   AUTH LOGIN aws INTERACTIVE;
   ```

   ```
   Open this URL to sign in: https://device.sso.us-east-1.amazonaws.com/
   Enter code: ABCD-EFGH
   ```

   Abra la dirección, introduzca el código y apruebe la solicitud.  Añada `"open_browser": true` a la entrada `aws` para que StackQL abra también el navegador predeterminado; aun así imprime la dirección y el código, y si no se puede iniciar el navegador lo indica y deja la dirección para que la abra manualmente.

4. Consulte con las credenciales del rol.  La región de la consulta es independiente de `sso_region`:

   ```sql
   SELECT vpc_id, cidr_block
   FROM aws.ec2.vpcs
   WHERE region = 'ap-southeast-2';
   ```

Una consulta anterior al inicio de sesión falla con `AWS IAM Identity Center sign-in required; run AUTH LOGIN aws INTERACTIVE with the selected SSO profile`, sin poner en marcha ningún inicio de sesión.

StackQL guarda el inicio de sesión en el directorio `aws-sso` bajo la raíz de la aplicación ([`--approot`](/command-line-usage/global-flags); valor predeterminado: `.stackql` en el directorio de trabajo).  Un proceso posterior de StackQL con la misma raíz de la aplicación y la misma configuración de AWS reutiliza el inicio de sesión, y renueva las credenciales del rol y actualiza el token de Identity Center según sea necesario, hasta que el token ya no se puede actualizar.  Mantenga la raíz de la aplicación en un sistema de archivos local y privado.

Otro perfil que haga referencia a la misma `sso_session` se puede seleccionar en la misma sesión sin volver a iniciar sesión:

```sql
SET "$.auth.aws.aws_profile" = 'another-profile';
```

Un perfil que hace referencia a una `sso_session` distinta necesita su propio `AUTH LOGIN`.  `AUTH REVOKE aws;` elimina el inicio de sesión guardado; la siguiente consulta devuelve entonces el error que exige iniciar sesión, y el siguiente inicio de sesión puede reutilizar la sesión de AWS del navegador.

## Federación de cargas de trabajo {#workload-federation}

Un sistema de CI o un clúster de Kubernetes emite para la carga de trabajo un token de identidad de OpenID Connect.  Con un objeto `federation` en la entrada `--auth` del provider, StackQL obtiene ese token y lo intercambia por credenciales de corta duración de la nube de destino: un rol de AWS asumido, un token de acceso de Google Cloud o un token de acceso de Microsoft Entra.  No se necesita `type` en la entrada.  Configure la nube para que confíe en el emisor del token, con la confianza restringida al sujeto y a la audiencia de la carga de trabajo.

| Campo | Se usa con | Descripción |
|--|--|--|
| `source` | todas las entradas | De dónde procede el token de identidad: `github`, `gitlab`, `bitbucket`, `kubernetes` o `keycloak`. |
| `target` | todas las entradas | `aws`, `gcp` o `entra`.  `aws` solo funciona con los providers que firman las solicitudes con AWS SigV4, y esos providers solo aceptan `aws`. |
| `audience` | `github` | Obligatorio.  La audiencia que se solicita a GitHub, por ejemplo `sts.amazonaws.com`. |
| `token_env_var` | `gitlab`, `bitbucket` | La variable de entorno que contiene el token.  Obligatorio para `gitlab`; para `bitbucket`, el valor predeterminado es `BITBUCKET_STEP_OIDC_TOKEN`. |
| `token_file`, `token_file_env_var` | `kubernetes` | El archivo de token proyectado, o el nombre de una variable de entorno que contiene su ruta.  El archivo se lee cada vez que se necesita un nuevo intercambio. |
| `issuer_token_url`, `issuer_client_id_env_var`, `issuer_client_secret_env_var`, `issuer_scope` | `keycloak` | El endpoint de token y las credenciales de cliente (por nombre de variable de entorno) para una concesión de credenciales de cliente en el emisor. |
| `role_arn`, `role_arn_env_var`, `region`, `session_name` | `target` `aws` | El rol que se asume (o la variable que contiene su ARN), la región de AWS STS y el nombre de la sesión del rol (valor predeterminado: `omnisdk`). |
| `google_audience`, `google_service_account` | `target` `gcp` | El nombre de recurso completo del proveedor del grupo de identidades para cargas de trabajo (obligatorio) y, opcionalmente, una cuenta de servicio cuya identidad se suplanta. |
| `exchange_url` | cualquier `target` | Sustituye el endpoint de intercambio de tokens predeterminado. |

<br/>

Para `target` `entra`, la entrada del provider también necesita el `client_id` o el `client_id_env_var` del registro de aplicación, y `tenant` o `tenant_env_var` salvo que se establezca `exchange_url`.  El scope solicitado es de forma predeterminada `https://www.googleapis.com/auth/cloud-platform` para `gcp` y `https://management.azure.com/.default` para `entra`; `scopes` en la entrada del provider lo sustituye.

### GitHub Actions {#github-actions}

Conceda al trabajo `id-token: write` y configure la nube para que confíe en `https://token.actions.githubusercontent.com` con el sujeto restringido a su repositorio y a su rama o entorno de despliegue.  StackQL solicita el token al ejecutor.  Este trabajo enumera los buckets de S3 con un rol de AWS asumido:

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

Fuera de un ejecutor, o sin `id-token: write`, la consulta falla antes de que se envíe ninguna solicitud a la nube.

### GitLab CI {#gitlab-ci}

GitLab escribe el token en la variable indicada en `id_tokens`, con la audiencia que espera la nube.  Para Microsoft Entra es `api://AzureADTokenExchange`, y el registro de aplicación necesita una credencial federada para el proyecto:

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

Establezca `oidc: true` en el paso, registre el emisor y la audiencia del espacio de trabajo en AWS IAM y permita que el sujeto del paso asuma el rol.  Bitbucket pone el token en `BITBUCKET_STEP_OIDC_TOKEN`, que es el valor predeterminado para este origen:

```json
{"aws": {"federation": {"source": "bitbucket", "target": "aws", "role_arn_env_var": "STACKQL_AWS_ROLE_ARN", "region": "us-east-1"}}}
```

### Kubernetes {#kubernetes}

Ejecute StackQL en un pod con una cuenta de servicio dedicada y monte un token de cuenta de servicio proyectado.  La política de confianza del rol de AWS debe aceptar el emisor del clúster, la audiencia `sts.amazonaws.com` y el sujeto `system:serviceaccount:<namespace>:<service-account>`.  El token se proyecta con esa audiencia:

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

Monte el volumen en `/var/run/federation` en el contenedor de StackQL y apunte el origen al archivo:

```json
{"aws": {"federation": {"source": "kubernetes", "token_file": "/var/run/federation/token", "target": "aws", "role_arn_env_var": "STACKQL_AWS_ROLE_ARN", "region": "us-east-1"}}}
```

### Keycloak {#keycloak}

Un emisor como Keycloak puede proporcionar el token mediante una concesión de credenciales de cliente.  En el realm, cree un cliente de OpenID Connect con la autenticación de cliente y los roles de cuenta de servicio habilitados, y añada un mapper de audiencia para que su token de acceso lleve la audiencia en la que confía la nube.  Para Google Cloud, cree un proveedor de grupos de identidades para cargas de trabajo de OIDC para el realm y conceda al principal asignado acceso a los recursos que lee.  Con el ID y el secreto de cliente en `KEYCLOAK_CLIENT_ID` y `KEYCLOAK_CLIENT_SECRET`:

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

Una consulta como `SELECT name FROM google.storage.buckets WHERE project = 'my-project';` se ejecuta entonces con el token intercambiado.  Añada `google_service_account` para suplantar la identidad de una cuenta de servicio en lugar de usar directamente el principal federado.
