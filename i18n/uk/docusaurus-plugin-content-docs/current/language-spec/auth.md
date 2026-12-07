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
description: "AUTH у StackQL: вхід для провайдера в поточному сеансі за допомогою AUTH LOGIN ... INTERACTIVE і завершення входу за допомогою AUTH REVOKE."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

Виконує вхід для провайдера в поточному сеансі або завершує вхід.  Інтерактивний вхід доступний у StackQL `v1.2.1025` і новіших версіях.

Див. також:  
[[ Вхід і федерація ]](/getting-started/sign-in-and-federation) [[ Використання провайдера ]](/getting-started/using-a-provider) [[` SET `]](/language-spec/set)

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
Ім'я провайдера, яке використовується в запитах, наприклад `aws`.  Обов'язковий.

__*INTERACTIVE*__  
Запускає потік входу, налаштований у записі [`--auth`](/command-line-usage/global-flags) для провайдера, виводить у потік діагностичних повідомлень адресу, яку потрібно відкрити (а для потоку авторизації пристрою - також код, який потрібно ввести), і чекає на завершення входу:

| Запис `--auth` для провайдера | Потік |
|--|--|
| `"type": "interactive"` з URL авторизації | Код авторизації OAuth 2.0 з PKCE; потік завершується зворотним викликом на адресу loopback на локальній машині.  Див. [Вхід через OAuth](/getting-started/sign-in-and-federation#oauth-sign-in). |
| `"type": "aws_identity_center"` | Авторизація пристрою в AWS IAM Identity Center; потік завершується в будь-якому браузері.  Див. [AWS IAM Identity Center](/getting-started/sign-in-and-federation#aws-iam-identity-center). |

<br/>

`AUTH LOGIN <provider> INTERACTIVE` для провайдера без такого запису завершується помилкою `auth: unknown type "interactive"`.  Без `INTERACTIVE` інструкція `AUTH LOGIN <provider>` усе одно запускає вхід із пристрою для запису `aws_identity_center`; для запису OAuth або для облікових даних на основі ключів вона не запускає входу, а лише перевіряє, що налаштовані облікові дані провайдера можна завантажити.

`AUTH REVOKE <provider>` завершує вхід через OAuth, який зберігає сеанс, а для AWS IAM Identity Center видаляє збережений вхід, тож наступний запит потребуватиме нового `AUTH LOGIN`.  Облікові дані зі змінних середовища або файлів ключів не відкликаються: для облікового запису служби інструкція завершується помилкою `service account credentials cannot be revoked through AUTH REVOKE`.

Обидві інструкції виконуються в інтерактивній оболонці та в `stackql exec`.  Вхід належить сеансу: вхід через OAuth діє до завершення процесу, а вхід в AWS IAM Identity Center також зберігається в кореневому каталозі застосунку для наступних процесів.  Якщо ввімкнено [керування доступом](/command-line-usage/access-management), `AUTH LOGIN` і `AUTH REVOKE` відхиляються; натомість надавайте облікові дані провайдерів через конфігурацію хоста.

* * *

## Приклади {#examples}

### Вхід в AWS IAM Identity Center {#sign-in-to-aws-iam-identity-center}

Оболонку запущено із записом `aws_identity_center`, що вказує профіль AWS, який використовує `sso_session`.  `AUTH LOGIN` виводить адресу й код перевірки; після схвалення в браузері запити в тій самій оболонці підписуються тимчасовими обліковими даними ролі:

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

Запит, виконаний до входу, завершується помилкою `AWS IAM Identity Center sign-in required; run AUTH LOGIN aws INTERACTIVE with the selected SSO profile`.

### Завершення входу {#end-a-sign-in}

Після `AUTH REVOKE` збереженого входу в AWS більше немає, тому подальший запит завершується помилкою про обов'язковий вхід, доки знову не буде виконано `AUTH LOGIN`:

```sql
AUTH REVOKE aws;
```
