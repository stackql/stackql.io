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
description: "AUTH в StackQL: вход в провайдер для текущего сеанса с помощью AUTH LOGIN ... INTERACTIVE и отмена входа с помощью AUTH REVOKE."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

Выполняет вход в провайдер для текущего сеанса или отменяет вход.  Интерактивный вход доступен в StackQL `v1.2.1025` и более поздних версиях.

См. также:  
[[ Вход и федерация ]](/getting-started/sign-in-and-federation) [[ Использование провайдера ]](/getting-started/using-a-provider) [[` SET `]](/language-spec/set)

* * *

## Синтаксис {#syntax}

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
Имя провайдера, используемое в запросах, например `aws`.  Обязательный.

__*INTERACTIVE*__  
Запускает поток входа, настроенный в записи провайдера во флаге [`--auth`](/command-line-usage/global-flags), выводит в поток диагностических сообщений адрес, который нужно открыть (а для потока авторизации устройства - код, который нужно ввести), и ожидает завершения входа:

| Запись `--auth` для провайдера | Поток |
|--|--|
| `"type": "interactive"` с URL-адресом авторизации | Код авторизации OAuth 2.0 с PKCE; вход завершается обратным вызовом на адрес loopback на локальной машине.  См. [Вход через OAuth](/getting-started/sign-in-and-federation#oauth-sign-in). |
| `"type": "aws_identity_center"` | Авторизация устройства в AWS IAM Identity Center; вход завершается в любом браузере.  См. [AWS IAM Identity Center](/getting-started/sign-in-and-federation#aws-iam-identity-center). |

<br/>

`AUTH LOGIN <provider> INTERACTIVE` для провайдера без такой записи завершается ошибкой `auth: unknown type "interactive"`.  Без `INTERACTIVE` инструкция `AUTH LOGIN <provider>` для записи `aws_identity_center` все равно запускает вход по коду устройства; для записи OAuth или для учетных данных на основе ключей она не запускает вход, а только проверяет, что настроенные учетные данные провайдера можно загрузить.

`AUTH REVOKE <provider>` отменяет вход через OAuth, который хранится в сеансе, а для AWS IAM Identity Center удаляет сохраненный вход, поэтому для следующего запроса нужен новый `AUTH LOGIN`.  Учетные данные из переменных среды или файлов ключей не отзываются: для сервисного аккаунта инструкция завершается ошибкой `service account credentials cannot be revoked through AUTH REVOKE`.

Обе инструкции выполняются в интерактивной оболочке и в `stackql exec`.  Вход принадлежит сеансу: вход через OAuth действует до завершения процесса, а вход в AWS IAM Identity Center также сохраняется в корневом каталоге приложения для последующих процессов.  Если включено [управление доступом](/command-line-usage/access-management), `AUTH LOGIN` и `AUTH REVOKE` отклоняются; вместо этого предоставляйте учетные данные провайдеров через конфигурацию хоста.

* * *

## Примеры {#examples}

### Вход в AWS IAM Identity Center {#sign-in-to-aws-iam-identity-center}

Оболочка запускается с записью `aws_identity_center`, в которой указан профиль AWS, использующий `sso_session`.  `AUTH LOGIN` выводит адрес и код проверки; после подтверждения в браузере запросы в той же оболочке подписываются временными учетными данными роли:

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

Запрос до входа завершается ошибкой `AWS IAM Identity Center sign-in required; run AUTH LOGIN aws INTERACTIVE with the selected SSO profile`.

### Отмена входа {#end-a-sign-in}

После `AUTH REVOKE` сохраненного входа в AWS больше нет, поэтому последующий запрос завершается ошибкой о необходимости входа, пока снова не будет выполнен `AUTH LOGIN`:

```sql
AUTH REVOKE aws;
```
