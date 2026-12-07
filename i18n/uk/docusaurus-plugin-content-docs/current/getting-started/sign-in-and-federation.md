---
title: Вхід і федерація
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - автентифікація
  - oauth
  - aws iam identity center
  - sso
  - федерація ідентичностей робочих навантажень
  - github actions oidc
description: "Інтерактивний вхід для провайдерів StackQL через AUTH LOGIN (OAuth, AWS IAM Identity Center) і обмін токенів ідентичності CI та Kubernetes на хмарні облікові дані."
image: "/img/stackql-featured-image.png"
---

Див. також:  
[[` AUTH `]](/language-spec/auth) [[ Використання провайдера ]](/getting-started/using-a-provider) [[ Сеанси провайдерів ]](/getting-started/provider-sessions)

Більшість провайдерів виконують автентифікацію за допомогою змінних середовища або файлу ключа, як описано на сторінці [Використання провайдера](/getting-started/using-a-provider).  Починаючи з `v1.2.1028`, StackQL також підтримує два способи автентифікації, яким не потрібен довготривалий секрет на машині, де він працює:

- **Інтерактивний вхід** для людини за терміналом: [`AUTH LOGIN`](/language-spec/auth) запускає потік коду авторизації OAuth 2.0 для API, що надають доступ користувачеві, який увійшов у систему, або вхід із пристрою в AWS IAM Identity Center (SSO) без AWS CLI.
- **Федерація робочих навантажень** для завдань CI і подів Kubernetes: токен ідентичності, який платформа видає робочому навантаженню, обмінюється на короткочасні хмарні облікові дані, коли вони потрібні для запиту.

Обидва способи налаштовуються в записі провайдера в об'єкті JSON [`--auth`](/command-line-usage/global-flags).

## Вхід через OAuth {#oauth-sign-in}

Використовуйте цей потік, коли API надає доступ користувачеві, який увійшов у систему.  Зареєструйте загальнодоступний клієнт OAuth на сервері авторизації API, увімкніть надання коду авторизації з PKCE S256 і зареєструйте точну адресу зворотного виклику `http://127.0.0.1:8765/callback`.  Запитуйте області, потрібні API, зокрема будь-яку область, якої сервер авторизації вимагає, перш ніж видати токен оновлення.

1. Додайте кінцеві точки й ідентифікатор клієнта до середовища:

   ```bash
   export STACKQL_OAUTH_AUTHORIZE_URL='https://issuer.example/authorize'
   export STACKQL_OAUTH_TOKEN_URL='https://issuer.example/token'
   export STACKQL_OAUTH_CLIENT_ID='your-client-id'
   ```

2. Запустіть StackQL у терміналі, у якому виконуватимете вхід, замінивши `myprovider` встановленим провайдером, а `read` - областями, потрібними API:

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

3. Виконайте `AUTH LOGIN`.  StackQL виводить адресу, яку потрібно відкрити, і до трьох хвилин чекає на зворотний виклик:

   ```sql
   AUTH LOGIN myprovider INTERACTIVE;
   ```

   ```
   Open this URL to sign in: https://issuer.example/authorize?client_id=your-client-id&code_challenge=...&code_challenge_method=S256&redirect_uri=http%3A%2F%2F127.0.0.1%3A8765%2Fcallback&response_type=code&scope=read&state=...
   ```

   Відкрийте її в браузері на тій самій машині й увійдіть.  Коли StackQL отримає код авторизації, браузер покаже `Callback received. Return to StackQL for the sign-in result.`

4. Виконуйте запити до провайдера в тому самому сеансі.  StackQL оновлює токен доступу перед запитом, коли це потрібно.

Запит використовує один токен доступу від початку до кінця.  Якщо термін дії токена закінчується під час запиту й оновити його неможливо, увійдіть знову й повторно виконайте запит.  Команди для примусового оновлення дійсного токена немає; щоб увійти знову, виконайте `AUTH REVOKE myprovider;`, а потім `AUTH LOGIN myprovider INTERACTIVE;` (сервер авторизації може повторно використати сеанс браузера).

| Поле | Опис |
|--|--|
| `type` | `interactive`. |
| `authorization_url`, `authorization_url_env_var` | Кінцева точка авторизації або ім'я змінної середовища, що її містить.  Для цього потоку потрібне одне з двох полів. |
| `token_url`, `token_url_env_var` | Кінцева точка токена або ім'я змінної середовища, що її містить. |
| `client_id`, `client_id_env_var` | Ідентифікатор клієнта або ім'я змінної середовища, що його містить. |
| `client_secret_env_var` | Для конфіденційного клієнта - ім'я змінної середовища, що містить його секрет. |
| `redirect_uri`, `redirect_uri_env_var` | Адреса зворотного виклику, за замовчуванням `http://127.0.0.1:8765/callback`.  Вона має використовувати `http`, адресу IP loopback (`127.0.0.1` або `::1`, а не ім'я `localhost`), явно вказаний порт і шлях, а також збігатися з адресою, зареєстрованою на сервері авторизації.  Будь-яке інше значення спричиняє помилку `OAuth redirect URI must be an HTTP loopback address with an explicit port and callback path`. |
| `scopes`, `scopes_env_var` | Області для запиту або ім'я змінної середовища, що їх містить. |

<br/>

Сеанс зберігає вхід у пам'яті, і вхід завершується разом із процесом.

## AWS IAM Identity Center {#aws-iam-identity-center}

StackQL сам виконує вхід із пристрою в IAM Identity Center і підписує запити до AWS тимчасовими обліковими даними ролі набору дозволів, призначеної користувачеві, який увійшов у систему.  AWS CLI не потрібен.  Вам потрібен набір дозволів, що дозволяє запити, які ви хочете виконувати в цільовому обліковому записі, наприклад `ec2:DescribeVpcs` для наведеного нижче запиту.

1. Налаштуйте іменований профіль у `~/.aws/config` або у файлі, указаному в `AWS_CONFIG_FILE`, з обліковим записом, роллю набору дозволів, URL порталу й регіоном Identity Center, які надасть ваш адміністратор AWS:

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

   Профіль має посилатися на розділ `[sso-session ...]`.  Профіль, що містить `sso_start_url` безпосередньо (попередня форма), спричиняє помилку `auth: AWS profile "engineering" uses legacy inline SSO; configure sso_session and a matching [sso-session ...] section`.

2. Запустіть StackQL із профілем, указаним в `aws_profile` (без нього профіль вибирає `AWS_PROFILE`).  Якщо для цієї команди очистити змінні ключів AWS, облікові дані надасть профіль; використовуйте профіль без статичних ключів у спільному файлі облікових даних і без `credential_process`:

   ```bash
   env -u AWS_ACCESS_KEY_ID -u AWS_SECRET_ACCESS_KEY -u AWS_SESSION_TOKEN \
     stackql shell --auth='{"aws":{"type":"aws_identity_center","aws_profile":"engineering"}}'
   ```

3. Увійдіть із тієї самої оболонки:

   ```sql
   AUTH LOGIN aws INTERACTIVE;
   ```

   ```
   Open this URL to sign in: https://device.sso.us-east-1.amazonaws.com/
   Enter code: ABCD-EFGH
   ```

   Відкрийте адресу, введіть код і схваліть запит.  Додайте `"open_browser": true` до запису `aws`, щоб StackQL також відкрив браузер за замовчуванням; він усе одно виводить адресу й код, а якщо браузер не вдається запустити, повідомляє про це й залишає адресу, щоб ви відкрили її вручну.

4. Виконуйте запити з обліковими даними ролі.  Регіон запиту не залежить від `sso_region`:

   ```sql
   SELECT vpc_id, cidr_block
   FROM aws.ec2.vpcs
   WHERE region = 'ap-southeast-2';
   ```

Запит, виконаний до входу, завершується помилкою `AWS IAM Identity Center sign-in required; run AUTH LOGIN aws INTERACTIVE with the selected SSO profile`, і вхід не починається.

StackQL зберігає вхід у каталозі `aws-sso` у кореневому каталозі застосунку ([`--approot`](/command-line-usage/global-flags), за замовчуванням `.stackql` у робочому каталозі).  Наступний процес StackQL з тим самим кореневим каталогом застосунку й тією самою конфігурацією AWS повторно використовує вхід, поновлюючи облікові дані ролі й оновлюючи токен Identity Center за потреби, доки токен ще можна оновити.  Зберігайте кореневий каталог застосунку в приватній локальній файловій системі.

Інший профіль, що посилається на той самий `sso_session`, можна вибрати в тому самому сеансі без повторного входу:

```sql
SET "$.auth.aws.aws_profile" = 'another-profile';
```

Профіль, що посилається на інший `sso_session`, потребує власного `AUTH LOGIN`.  `AUTH REVOKE aws;` видаляє збережений вхід; після цього наступний запит повертає помилку про обов'язковий вхід, а наступний вхід може повторно використати сеанс AWS у браузері.

## Федерація робочих навантажень {#workload-federation}

Система CI або кластер Kubernetes видає робочому навантаженню токен ідентичності OpenID Connect.  Якщо запис провайдера в `--auth` містить об'єкт `federation`, StackQL отримує цей токен і обмінює його на короткочасні облікові дані цільової хмари: прийняту роль AWS, токен доступу Google Cloud або токен доступу Microsoft Entra.  Поле `type` у записі не потрібне.  Налаштуйте хмару так, щоб вона довіряла видавцю токена з обмеженням до суб'єкта й аудиторії робочого навантаження.

| Поле | Використовується з | Опис |
|--|--|--|
| `source` | усіма записами | Звідки надходить токен ідентичності: `github`, `gitlab`, `bitbucket`, `kubernetes` або `keycloak`. |
| `target` | усіма записами | `aws`, `gcp` або `entra`.  `aws` працює лише для провайдерів, що підписують запити за допомогою AWS SigV4, і такі провайдери приймають лише `aws`. |
| `audience` | `github` | Обов'язкове.  Аудиторія, яку потрібно запитати в GitHub, наприклад `sts.amazonaws.com`. |
| `token_env_var` | `gitlab`, `bitbucket` | Змінна середовища, що містить токен.  Обов'язкове для `gitlab`; для `bitbucket` за замовчуванням `BITBUCKET_STEP_OIDC_TOKEN`. |
| `token_file`, `token_file_env_var` | `kubernetes` | Проєцьований файл токена або ім'я змінної середовища, що містить шлях до нього.  Файл читається щоразу, коли потрібен новий обмін. |
| `issuer_token_url`, `issuer_client_id_env_var`, `issuer_client_secret_env_var`, `issuer_scope` | `keycloak` | Кінцева точка токена й облікові дані клієнта (за іменами змінних середовища) для надання облікових даних клієнта у видавця. |
| `role_arn`, `role_arn_env_var`, `region`, `session_name` | `target` `aws` | Роль, яку потрібно прийняти (або змінна, що містить її ARN), регіон AWS STS та ім'я сеансу ролі (за замовчуванням `omnisdk`). |
| `google_audience`, `google_service_account` | `target` `gcp` | Повне ім'я ресурсу постачальника пулу ідентичностей робочих навантажень (обов'язкове) і, за потреби, обліковий запис служби, від імені якого потрібно діяти. |
| `exchange_url` | будь-яким `target` | Замінює кінцеву точку обміну токенів за замовчуванням. |

<br/>

Для `target` `entra` запис провайдера також потребує `client_id` або `client_id_env_var` реєстрації застосунку, а також `tenant` або `tenant_env_var`, якщо не встановлено `exchange_url`.  Запитувана область за замовчуванням - `https://www.googleapis.com/auth/cloud-platform` для `gcp` і `https://management.azure.com/.default` для `entra`; `scopes` у записі провайдера замінює її.

### GitHub Actions {#github-actions}

Надайте завданню `id-token: write` і налаштуйте хмару так, щоб вона довіряла `https://token.actions.githubusercontent.com` із суб'єктом, обмеженим вашим репозиторієм і гілкою або середовищем розгортання.  StackQL запитує токен у runner.  Це завдання перелічує бакети S3 за допомогою прийнятої ролі AWS:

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

Поза runner або без `id-token: write` запит завершується помилкою ще до того, як до хмари буде надіслано будь-який запит.

### GitLab CI {#gitlab-ci}

GitLab записує токен у змінну, указану в `id_tokens`, з аудиторією, яку очікує хмара.  Для Microsoft Entra це `api://AzureADTokenExchange`, а реєстрація застосунку потребує федеративних облікових даних для проєкту:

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

Встановіть `oidc: true` для кроку, зареєструйте видавця й аудиторію робочої області в AWS IAM і дозвольте суб'єкту кроку приймати роль.  Bitbucket поміщає токен у `BITBUCKET_STEP_OIDC_TOKEN`, що є значенням за замовчуванням для цього джерела:

```json
{"aws": {"federation": {"source": "bitbucket", "target": "aws", "role_arn_env_var": "STACKQL_AWS_ROLE_ARN", "region": "us-east-1"}}}
```

### Kubernetes {#kubernetes}

Запустіть StackQL у поді з окремим обліковим записом служби й змонтуйте проєцьований токен облікового запису служби.  Політика довіри ролі AWS має приймати видавця кластера, аудиторію `sts.amazonaws.com` і суб'єкт `system:serviceaccount:<namespace>:<service-account>`.  Токен проєцюється з цією аудиторією:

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

Змонтуйте том у `/var/run/federation` у контейнері StackQL і вкажіть цей файл у джерелі:

```json
{"aws": {"federation": {"source": "kubernetes", "token_file": "/var/run/federation/token", "target": "aws", "role_arn_env_var": "STACKQL_AWS_ROLE_ARN", "region": "us-east-1"}}}
```

### Keycloak {#keycloak}

Видавець, як-от Keycloak, може видати токен за допомогою надання облікових даних клієнта.  У realm створіть клієнт OpenID Connect з увімкненими автентифікацією клієнта й ролями облікового запису служби та додайте audience mapper, щоб його токен доступу містив аудиторію, якій довіряє хмара.  Для Google Cloud створіть для realm постачальника пулу ідентичностей робочих навантажень OIDC і надайте зіставленому principal доступ до ресурсів, які він читає.  Коли ідентифікатор і секрет клієнта зберігаються в `KEYCLOAK_CLIENT_ID` і `KEYCLOAK_CLIENT_SECRET`:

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

Після цього запит на кшталт `SELECT name FROM google.storage.buckets WHERE project = 'my-project';` виконується з отриманим в обміні токеном.  Додайте `google_service_account`, щоб діяти від імені облікового запису служби замість безпосереднього використання федеративного principal.
