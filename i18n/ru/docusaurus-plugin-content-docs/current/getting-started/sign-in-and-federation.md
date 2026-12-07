---
title: Вход и федерация
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - аутентификация
  - oauth
  - aws iam identity center
  - sso
  - федерация удостоверений рабочих нагрузок
  - github actions oidc
description: "Интерактивный вход в провайдеры StackQL через AUTH LOGIN (OAuth, AWS IAM Identity Center) или обмен токенов рабочих нагрузок CI и Kubernetes на облачные учетные данные."
image: "/img/stackql-featured-image.png"
---

См. также:  
[[` AUTH `]](/language-spec/auth) [[ Использование провайдера ]](/getting-started/using-a-provider) [[ Сеансы провайдеров ]](/getting-started/provider-sessions)

Большинство провайдеров выполняют аутентификацию с помощью переменных среды или файла ключа, как описано на странице [Использование провайдера](/getting-started/using-a-provider).  Начиная с `v1.2.1028` StackQL также поддерживает два способа аутентификации, которым не нужен долгосрочный секрет на машине, где он запущен:

- **Интерактивный вход** для человека за терминалом: [`AUTH LOGIN`](/language-spec/auth) выполняет поток кода авторизации OAuth 2.0 для API, которые предоставляют доступ пользователю, выполнившему вход, или вход по коду устройства в AWS IAM Identity Center (SSO) без AWS CLI.
- **Федерация удостоверений рабочих нагрузок** для заданий CI и подов Kubernetes: токен удостоверения, который платформа выдает рабочей нагрузке, обменивается на краткосрочные облачные учетные данные, когда они нужны запросу.

Оба способа настраиваются в записи провайдера в JSON-объекте [`--auth`](/command-line-usage/global-flags).

## Вход через OAuth {#oauth-sign-in}

Используйте этот поток, когда API предоставляет доступ пользователю, выполнившему вход.  Зарегистрируйте общедоступный клиент OAuth на сервере авторизации API, включите предоставление кода авторизации с PKCE S256 и зарегистрируйте точный адрес обратного вызова `http://127.0.0.1:8765/callback`.  Запросите области, которые нужны API, включая любую область, которую сервер авторизации требует перед выдачей токена обновления.

1. Задайте конечные точки и идентификатор клиента в переменных среды:

   ```bash
   export STACKQL_OAUTH_AUTHORIZE_URL='https://issuer.example/authorize'
   export STACKQL_OAUTH_TOKEN_URL='https://issuer.example/token'
   export STACKQL_OAUTH_CLIENT_ID='your-client-id'
   ```

2. Запустите StackQL в терминале, в котором вы будете выполнять вход, заменив `myprovider` установленным провайдером, а `read` - областями, которые нужны API:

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

3. Выполните `AUTH LOGIN`.  StackQL выводит адрес, который нужно открыть, и до трех минут ожидает обратного вызова:

   ```sql
   AUTH LOGIN myprovider INTERACTIVE;
   ```

   ```
   Open this URL to sign in: https://issuer.example/authorize?client_id=your-client-id&code_challenge=...&code_challenge_method=S256&redirect_uri=http%3A%2F%2F127.0.0.1%3A8765%2Fcallback&response_type=code&scope=read&state=...
   ```

   Откройте его в браузере на той же машине и выполните вход.  Когда StackQL получает код авторизации, браузер показывает `Callback received. Return to StackQL for the sign-in result.`

4. Выполняйте запросы к провайдеру в том же сеансе.  При необходимости StackQL обновляет токен доступа перед запросом.

Запрос от начала до конца использует один токен доступа.  Если срок действия токена истекает во время запроса и токен не удается обновить, войдите снова и повторите запрос.  Команды для принудительного обновления действующего токена нет; чтобы войти снова, выполните `AUTH REVOKE myprovider;`, а затем `AUTH LOGIN myprovider INTERACTIVE;` (сервер авторизации может повторно использовать сеанс браузера).

| Поле | Описание |
|--|--|
| `type` | `interactive`. |
| `authorization_url`, `authorization_url_env_var` | Конечная точка авторизации или имя переменной среды, которая ее содержит.  Для этого потока обязательно одно из двух полей. |
| `token_url`, `token_url_env_var` | Конечная точка токенов или имя переменной среды, которая ее содержит. |
| `client_id`, `client_id_env_var` | Идентификатор клиента или имя переменной среды, которая его содержит. |
| `client_secret_env_var` | Для конфиденциального клиента - имя переменной среды, которая содержит его секрет. |
| `redirect_uri`, `redirect_uri_env_var` | Адрес обратного вызова, по умолчанию `http://127.0.0.1:8765/callback`.  Он должен использовать `http`, IP-адрес loopback (`127.0.0.1` или `::1`, а не имя `localhost`), явно указанный порт и путь, а также совпадать с адресом, зарегистрированным на сервере авторизации.  Любой другой адрес приводит к ошибке `OAuth redirect URI must be an HTTP loopback address with an explicit port and callback path`. |
| `scopes`, `scopes_env_var` | Запрашиваемые области или имя переменной среды, которая их содержит. |

<br/>

Сеанс хранит вход в памяти, и вход действует до завершения процесса.

## AWS IAM Identity Center {#aws-iam-identity-center}

StackQL сам выполняет вход по коду устройства в IAM Identity Center и подписывает запросы к AWS временными учетными данными роли набора разрешений, назначенной пользователю, выполнившему вход.  AWS CLI не нужен.  Вам нужен набор разрешений, который разрешает нужные вам запросы в целевой учетной записи, например `ec2:DescribeVpcs` для запроса ниже.

1. Настройте именованный профиль в `~/.aws/config` или в файле, указанном в `AWS_CONFIG_FILE`, задав учетную запись, роль набора разрешений, URL-адрес портала и регион Identity Center, полученные от администратора AWS:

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

   Профиль должен ссылаться на раздел `[sso-session ...]`.  Профиль, в котором `sso_start_url` указан в самом профиле (прежняя форма), приводит к ошибке `auth: AWS profile "engineering" uses legacy inline SSO; configure sso_session and a matching [sso-session ...] section`.

2. Запустите StackQL с профилем, указанным в `aws_profile` (без этого поля профиль выбирается переменной `AWS_PROFILE`).  Если для этой команды очистить переменные с ключами AWS, учетные данные предоставит профиль; используйте профиль без статических ключей в общем файле учетных данных и без `credential_process`:

   ```bash
   env -u AWS_ACCESS_KEY_ID -u AWS_SECRET_ACCESS_KEY -u AWS_SESSION_TOKEN \
     stackql shell --auth='{"aws":{"type":"aws_identity_center","aws_profile":"engineering"}}'
   ```

3. Выполните вход из той же оболочки:

   ```sql
   AUTH LOGIN aws INTERACTIVE;
   ```

   ```
   Open this URL to sign in: https://device.sso.us-east-1.amazonaws.com/
   Enter code: ABCD-EFGH
   ```

   Откройте адрес, введите код и подтвердите запрос.  Добавьте `"open_browser": true` в запись `aws`, чтобы StackQL также открыл браузер по умолчанию; адрес и код он все равно выводит, а если браузер не удается запустить, сообщает об этом и оставляет адрес для открытия вручную.

4. Выполняйте запросы с учетными данными роли.  Регион запроса не зависит от `sso_region`:

   ```sql
   SELECT vpc_id, cidr_block
   FROM aws.ec2.vpcs
   WHERE region = 'ap-southeast-2';
   ```

Запрос до входа завершается ошибкой `AWS IAM Identity Center sign-in required; run AUTH LOGIN aws INTERACTIVE with the selected SSO profile` и не запускает вход.

StackQL сохраняет вход в каталоге `aws-sso` в корневом каталоге приложения ([`--approot`](/command-line-usage/global-flags), по умолчанию `.stackql` в рабочем каталоге).  Последующий процесс StackQL с тем же корневым каталогом приложения и той же конфигурацией AWS повторно использует вход, при необходимости продлевая учетные данные роли и обновляя токен Identity Center, пока токен еще можно обновить.  Храните корневой каталог приложения в закрытой локальной файловой системе.

Другой профиль, который ссылается на тот же `sso_session`, можно выбрать в том же сеансе без повторного входа:

```sql
SET "$.auth.aws.aws_profile" = 'another-profile';
```

Для профиля, который ссылается на другой `sso_session`, нужен собственный `AUTH LOGIN`.  `AUTH REVOKE aws;` удаляет сохраненный вход; после этого следующий запрос возвращает ошибку о необходимости входа, а следующий вход может повторно использовать сеанс AWS в браузере.

## Федерация удостоверений рабочих нагрузок {#workload-federation}

Система CI или кластер Kubernetes выдает рабочей нагрузке токен удостоверения OpenID Connect.  Если в записи провайдера в `--auth` есть объект `federation`, StackQL получает этот токен и обменивает его на краткосрочные учетные данные целевого облака: принятую роль AWS, токен доступа Google Cloud или токен доступа Microsoft Entra.  Поле `type` в записи не нужно.  Настройте облако так, чтобы оно доверяло издателю токена с ограничением по субъекту и аудитории рабочей нагрузки.

| Поле | Где используется | Описание |
|--|--|--|
| `source` | во всех записях | Откуда берется токен удостоверения: `github`, `gitlab`, `bitbucket`, `kubernetes` или `keycloak`. |
| `target` | во всех записях | `aws`, `gcp` или `entra`.  `aws` работает только для провайдеров, которые подписывают запросы с помощью AWS SigV4, а такие провайдеры принимают только `aws`. |
| `audience` | `github` | Обязательное.  Аудитория, запрашиваемая у GitHub, например `sts.amazonaws.com`. |
| `token_env_var` | `gitlab`, `bitbucket` | Переменная среды, которая содержит токен.  Обязательное для `gitlab`; для `bitbucket` по умолчанию используется `BITBUCKET_STEP_OIDC_TOKEN`. |
| `token_file`, `token_file_env_var` | `kubernetes` | Файл проецируемого токена или имя переменной среды, которая содержит путь к нему.  Файл читается каждый раз, когда нужен новый обмен. |
| `issuer_token_url`, `issuer_client_id_env_var`, `issuer_client_secret_env_var`, `issuer_scope` | `keycloak` | Конечная точка токенов и учетные данные клиента (через имена переменных среды) для предоставления учетных данных клиента у издателя. |
| `role_arn`, `role_arn_env_var`, `region`, `session_name` | `target` `aws` | Принимаемая роль (или переменная, содержащая ее ARN), регион AWS STS и имя сеанса роли (по умолчанию `omnisdk`). |
| `google_audience`, `google_service_account` | `target` `gcp` | Полное имя ресурса поставщика пула удостоверений рабочей нагрузки (обязательно) и, при необходимости, сервисный аккаунт для олицетворения. |
| `exchange_url` | любой `target` | Заменяет конечную точку обмена токенов по умолчанию. |

<br/>

Для `target` `entra` в записи провайдера также нужны `client_id` или `client_id_env_var` регистрации приложения, а если не задан `exchange_url`, то и `tenant` или `tenant_env_var`.  Запрашиваемая область по умолчанию - `https://www.googleapis.com/auth/cloud-platform` для `gcp` и `https://management.azure.com/.default` для `entra`; поле `scopes` в записи провайдера заменяет ее.

### GitHub Actions {#github-actions}

Предоставьте заданию разрешение `id-token: write` и настройте облако так, чтобы оно доверяло `https://token.actions.githubusercontent.com` с ограничением субъекта вашим репозиторием и веткой или средой развертывания.  StackQL запрашивает токен у средства выполнения.  Следующее задание выводит список бакетов S3 с помощью принятой роли AWS:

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

Вне средства выполнения или без `id-token: write` запрос завершается ошибкой до отправки какого-либо запроса к API облака.

### GitLab CI {#gitlab-ci}

GitLab записывает токен в переменную, имя которой указано в `id_tokens`, с аудиторией, которую ожидает облако.  Для Microsoft Entra это `api://AzureADTokenExchange`, а регистрации приложения нужны федеративные учетные данные для проекта:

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

Задайте `oidc: true` для шага, зарегистрируйте издателя и аудиторию рабочей области в AWS IAM и разрешите субъекту шага принимать роль.  Bitbucket помещает токен в переменную `BITBUCKET_STEP_OIDC_TOKEN`, которая используется по умолчанию для этого источника:

```json
{"aws": {"federation": {"source": "bitbucket", "target": "aws", "role_arn_env_var": "STACKQL_AWS_ROLE_ARN", "region": "us-east-1"}}}
```

### Kubernetes {#kubernetes}

Запустите StackQL в поде с выделенным сервисным аккаунтом и смонтируйте проецируемый токен сервисного аккаунта.  Политика доверия роли AWS должна принимать издателя кластера, аудиторию `sts.amazonaws.com` и субъект `system:serviceaccount:<namespace>:<service-account>`.  Токен проецируется с этой аудиторией:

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

Смонтируйте том в `/var/run/federation` в контейнере StackQL и укажите этот файл в качестве источника:

```json
{"aws": {"federation": {"source": "kubernetes", "token_file": "/var/run/federation/token", "target": "aws", "role_arn_env_var": "STACKQL_AWS_ROLE_ARN", "region": "us-east-1"}}}
```

### Keycloak {#keycloak}

Издатель, например Keycloak, может выдать токен с помощью предоставления учетных данных клиента.  В realm создайте клиент OpenID Connect с включенными аутентификацией клиента и ролями сервисного аккаунта и добавьте сопоставитель аудитории, чтобы его токен доступа содержал аудиторию, которой доверяет облако.  Для Google Cloud создайте для realm поставщик пула удостоверений рабочей нагрузки OIDC и предоставьте сопоставленному субъекту доступ к ресурсам, которые он читает.  Если идентификатор клиента и секрет заданы в `KEYCLOAK_CLIENT_ID` и `KEYCLOAK_CLIENT_SECRET`:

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

Затем запрос, например `SELECT name FROM google.storage.buckets WHERE project = 'my-project';`, выполняется с полученным в обмен токеном.  Добавьте `google_service_account`, чтобы олицетворять сервисный аккаунт, а не использовать федеративный субъект напрямую.
