---
title: تسجيل الدخول والاتحاد
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - المصادقة
  - oauth
  - aws iam identity center
  - sso
  - اتحاد هوية حمل العمل
  - github actions oidc
description: "تسجيل الدخول إلى موفري StackQL تفاعليًا باستخدام AUTH LOGIN (رمز تخويل OAuth، وAWS IAM Identity Center)، أو تبادل رموز هوية أحمال العمل في CI وKubernetes مقابل بيانات اعتماد سحابية باستخدام اتحاد حمل العمل."
image: "/img/stackql-featured-image.png"
---

راجع أيضًا:  
[[` AUTH `]](/language-spec/auth) [[ استخدام موفر ]](/getting-started/using-a-provider) [[ جلسات الموفر ]](/getting-started/provider-sessions)

تتم مصادقة معظم الموفرين من متغيرات البيئة أو من ملف مفاتيح، كما هو موضح في [استخدام موفر](/getting-started/using-a-provider).  من الإصدار `v1.2.1025`، يدعم StackQL أيضًا طريقتين للمصادقة لا تحتاجان إلى سر طويل الأجل على الجهاز الذي يعمل عليه:

- **تسجيل الدخول التفاعلي**، لشخص يعمل في وحدة طرفية: تشغل الجملة [`AUTH LOGIN`](/language-spec/auth) تدفق رمز التخويل في OAuth 2.0 لواجهات API التي تمنح حق الوصول لمستخدم مسجل الدخول، أو تسجيل الدخول بتخويل الجهاز في AWS IAM Identity Center (SSO) دون AWS CLI.
- **اتحاد حمل العمل**، لمهام CI ووحدات pod في Kubernetes: يتم تبادل رمز الهوية المميز الذي تصدره المنصة لحمل العمل مقابل بيانات اعتماد سحابية قصيرة الأجل عندما يحتاج إليها طلب ما.

يتم تكوين كلتيهما في إدخال الموفر ضمن كائن JSON للعلامة [`--auth`](/command-line-usage/global-flags).

## تسجيل الدخول باستخدام OAuth {#oauth-sign-in}

استخدم هذا التدفق عندما تمنح واجهة API حق الوصول لمستخدم مسجل الدخول.  سجّل عميل OAuth عامًا لدى خادم التخويل الخاص بواجهة API، ومكّن منح رمز التخويل مع S256 PKCE، وسجّل عنوان رد الاتصال `http://127.0.0.1:8765/callback` بشكله الدقيق.  اطلب النطاقات التي تحتاج إليها واجهة API، بما في ذلك أي نطاق يشترطه خادم التخويل قبل أن يصدر رمز التحديث المميز.

1. ضع نقاط النهاية ومعرف العميل في البيئة:

   ```bash
   export STACKQL_OAUTH_AUTHORIZE_URL='https://issuer.example/authorize'
   export STACKQL_OAUTH_TOKEN_URL='https://issuer.example/token'
   export STACKQL_OAUTH_CLIENT_ID='your-client-id'
   ```

2. شغّل StackQL في الوحدة الطرفية التي ستسجل الدخول منها، مع استبدال `myprovider` بالموفر المثبت و`read` بالنطاقات التي تحتاج إليها واجهة API:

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

3. شغّل الجملة `AUTH LOGIN`.  يطبع StackQL العنوان الذي يجب فتحه وينتظر رد الاتصال لمدة تصل إلى ثلاث دقائق:

   ```sql
   AUTH LOGIN myprovider INTERACTIVE;
   ```

   ```
   Open this URL to sign in: https://issuer.example/authorize?client_id=your-client-id&code_challenge=...&code_challenge_method=S256&redirect_uri=http%3A%2F%2F127.0.0.1%3A8765%2Fcallback&response_type=code&scope=read&state=...
   ```

   افتحه في متصفح على الجهاز نفسه وسجّل الدخول.  يعرض المتصفح `Callback received. Return to StackQL for the sign-in result.` عندما يحصل StackQL على رمز التخويل.

4. شغّل الاستعلامات على الموفر في الجلسة نفسها.  يحدّث StackQL رمز الوصول المميز قبل الاستعلام عندما يحتاج إلى ذلك.

يستخدم الاستعلام رمز وصول مميزًا واحدًا من البداية إلى النهاية.  إذا انتهت صلاحية الرمز المميز أثناء استعلام وتعذر تحديثه، فسجّل الدخول مرة أخرى وأعد تشغيل الاستعلام.  لا يوجد أمر لفرض التحديث ما دام الرمز المميز صالحًا؛ لتسجيل الدخول مرة أخرى، شغّل `AUTH REVOKE myprovider;` ثم `AUTH LOGIN myprovider INTERACTIVE;` (قد يعيد خادم التخويل استخدام جلسة المتصفح).

| الحقل | الوصف |
|--|--|
| `type` | `interactive`. |
| `authorization_url`، `authorization_url_env_var` | نقطة نهاية التخويل، أو اسم متغير بيئة يحتوي عليها.  أحدهما مطلوب لهذا التدفق. |
| `token_url`، `token_url_env_var` | نقطة نهاية الرمز المميز، أو اسم متغير بيئة يحتوي عليها. |
| `client_id`، `client_id_env_var` | معرف العميل، أو اسم متغير بيئة يحتوي عليه. |
| `client_secret_env_var` | للعميل السري، اسم متغير بيئة يحتوي على سره. |
| `redirect_uri`، `redirect_uri_env_var` | عنوان رد الاتصال، والافتراضي `http://127.0.0.1:8765/callback`.  يجب أن يستخدم `http`، وعنوان IP للاسترجاع (`127.0.0.1` أو `::1`، لا الاسم `localhost`)، ومنفذًا صريحًا ومسارًا، ويجب أن يطابق العنوان المسجل لدى خادم التخويل.  يفشل أي عنوان آخر مع الخطأ `OAuth redirect URI must be an HTTP loopback address with an explicit port and callback path`. |
| `scopes`، `scopes_env_var` | النطاقات المطلوبة، أو اسم متغير بيئة يحتوي عليها. |

<br/>

تحتفظ الجلسة بتسجيل الدخول في الذاكرة، وينتهي تسجيل الدخول بانتهاء العملية.

## AWS IAM Identity Center {#aws-iam-identity-center}

يجري StackQL تسجيل الدخول بتخويل الجهاز في IAM Identity Center بنفسه، ويستخدم بيانات الاعتماد المؤقتة لدور مجموعة الأذونات المعين للمستخدم الذي سجل الدخول لتوقيع طلبات AWS.  لا حاجة إلى AWS CLI.  تحتاج إلى مجموعة أذونات تسمح بالاستعلامات التي تريد تشغيلها في الحساب المستهدف، على سبيل المثال `ec2:DescribeVpcs` للاستعلام أدناه.

1. كوّن ملف تعريف مسمى في `~/.aws/config`، أو في الملف الذي يحدده `AWS_CONFIG_FILE`، مع الحساب ودور مجموعة الأذونات وعنوان URL للبوابة ومنطقة Identity Center التي يقدمها لك مسؤول AWS:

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

   يجب أن يشير ملف التعريف إلى قسم `[sso-session ...]`.  يفشل ملف التعريف الذي يحتوي على `sso_start_url` في ملف التعريف نفسه (الشكل القديم) مع الخطأ `auth: AWS profile "engineering" uses legacy inline SSO; configure sso_session and a matching [sso-session ...] section`.

2. شغّل StackQL مع تسمية ملف التعريف في `aws_profile` (بدونه، يحدد `AWS_PROFILE` ملف التعريف).  يتيح إلغاء تعيين متغيرات مفاتيح AWS لهذا الأمر أن يوفر ملف التعريف بيانات الاعتماد؛ استخدم ملف تعريف لا يحتوي على مفاتيح ثابتة في ملف بيانات الاعتماد المشترك ولا على `credential_process`:

   ```bash
   env -u AWS_ACCESS_KEY_ID -u AWS_SECRET_ACCESS_KEY -u AWS_SESSION_TOKEN \
     stackql shell --auth='{"aws":{"type":"aws_identity_center","aws_profile":"engineering"}}'
   ```

3. سجّل الدخول من واجهة الأوامر نفسها:

   ```sql
   AUTH LOGIN aws INTERACTIVE;
   ```

   ```
   Open this URL to sign in: https://device.sso.us-east-1.amazonaws.com/
   Enter code: ABCD-EFGH
   ```

   افتح العنوان، وأدخل الرمز، ووافق على الطلب.  أضف `"open_browser": true` إلى الإدخال `aws` ليفتح StackQL المتصفح الافتراضي أيضًا؛ ولا يزال يطبع العنوان والرمز، وإذا تعذر تشغيل المتصفح فإنه يذكر ذلك ويترك لك فتح العنوان يدويًا.

4. استعلم باستخدام بيانات اعتماد الدور.  منطقة الاستعلام مستقلة عن `sso_region`:

   ```sql
   SELECT vpc_id, cidr_block
   FROM aws.ec2.vpcs
   WHERE region = 'ap-southeast-2';
   ```

يفشل الاستعلام قبل تسجيل الدخول مع الخطأ `AWS IAM Identity Center sign-in required; run AUTH LOGIN aws INTERACTIVE with the selected SSO profile`، دون بدء تسجيل الدخول.

يحفظ StackQL تسجيل الدخول في الدليل `aws-sso` تحت جذر التطبيق ([`--approot`](/command-line-usage/global-flags)، والافتراضي `.stackql` في دليل العمل).  تعيد عملية StackQL لاحقة لها جذر التطبيق نفسه وتكوين AWS نفسه استخدام تسجيل الدخول، مع تجديد بيانات اعتماد الدور وتحديث رمز Identity Center المميز حسب الحاجة، إلى أن يتعذر تحديث الرمز المميز.  احتفظ بجذر التطبيق على نظام ملفات محلي وخاص.

يمكن تحديد ملف تعريف آخر يشير إلى `sso_session` نفسه في الجلسة نفسها دون تسجيل الدخول مرة أخرى:

```sql
SET "$.auth.aws.aws_profile" = 'another-profile';
```

يحتاج ملف التعريف الذي يشير إلى `sso_session` مختلف إلى جملة `AUTH LOGIN` خاصة به.  تحذف الجملة `AUTH REVOKE aws;` تسجيل الدخول المحفوظ؛ ثم يعيد الاستعلام التالي خطأ طلب تسجيل الدخول، وقد يعيد تسجيل الدخول التالي استخدام جلسة AWS في المتصفح.

## اتحاد حمل العمل {#workload-federation}

يصدر نظام CI أو نظام مجموعة Kubernetes لحمل العمل رمز هوية مميزًا من نوع OpenID Connect.  مع وجود كائن `federation` في إدخال الموفر ضمن `--auth`، يحصل StackQL على ذلك الرمز المميز ويتبادله مقابل بيانات اعتماد قصيرة الأجل للسحابة المستهدفة: دور AWS يتم توليه، أو رمز وصول مميز من Google Cloud، أو رمز وصول مميز من Microsoft Entra.  لا حاجة إلى `type` في الإدخال.  كوّن السحابة للوثوق بجهة إصدار الرمز المميز، مع قصر ذلك على موضوع حمل العمل وجمهوره.

| الحقل | يُستخدم مع | الوصف |
|--|--|--|
| `source` | كل إدخال | مصدر رمز الهوية المميز: `github` أو `gitlab` أو `bitbucket` أو `kubernetes` أو `keycloak`. |
| `target` | كل إدخال | `aws` أو `gcp` أو `entra`.  لا تعمل القيمة `aws` إلا مع الموفرين الذين يستخدمون AWS SigV4 لتوقيع الطلبات، ولا يقبل هؤلاء الموفرون إلا `aws`. |
| `audience` | `github` | مطلوب.  الجمهور الذي يُطلب من GitHub، على سبيل المثال `sts.amazonaws.com`. |
| `token_env_var` | `gitlab`، `bitbucket` | متغير البيئة الذي يحتوي على الرمز المميز.  مطلوب لـ `gitlab`؛ والافتراضي لـ `bitbucket` هو `BITBUCKET_STEP_OIDC_TOKEN`. |
| `token_file`، `token_file_env_var` | `kubernetes` | ملف الرمز المميز المسقط، أو اسم متغير بيئة يحتوي على مساره.  تتم قراءة الملف في كل مرة يلزم فيها تبادل جديد. |
| `issuer_token_url`، `issuer_client_id_env_var`، `issuer_client_secret_env_var`، `issuer_scope` | `keycloak` | نقطة نهاية الرمز المميز وبيانات اعتماد العميل (حسب اسم متغير البيئة) لمنح بيانات اعتماد العميل لدى جهة الإصدار. |
| `role_arn`، `role_arn_env_var`، `region`، `session_name` | `target` `aws` | الدور الذي يتم توليه (أو المتغير الذي يحتوي على ARN الخاص به)، ومنطقة AWS STS، واسم جلسة الدور (الافتراضي `omnisdk`). |
| `google_audience`، `google_service_account` | `target` `gcp` | اسم المورد الكامل لموفر مجموعة هوية حمل العمل (مطلوب)، واختياريًا حساب خدمة لانتحال هويته. |
| `exchange_url` | أي `target` | يستبدل نقطة نهاية تبادل الرموز المميزة الافتراضية. |

<br/>

مع `target` `entra`، يحتاج إدخال الموفر أيضًا إلى `client_id` أو `client_id_env_var` الخاص بتسجيل التطبيق، وإلى `tenant` أو `tenant_env_var` ما لم يتم تعيين `exchange_url`.  النطاق المطلوب افتراضيًا هو `https://www.googleapis.com/auth/cloud-platform` لـ `gcp` و`https://management.azure.com/.default` لـ `entra`؛ ويستبدله الحقل `scopes` في إدخال الموفر.

### GitHub Actions {#github-actions}

امنح المهمة `id-token: write`، وكوّن السحابة للوثوق بـ `https://token.actions.githubusercontent.com` مع قصر الموضوع على مستودعك وفرعك أو بيئة النشر.  يطلب StackQL الرمز المميز من جهاز runner.  تسرد هذه المهمة حاويات S3 باستخدام دور AWS يتم توليه:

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

خارج جهاز runner، أو بدون `id-token: write`، يفشل الاستعلام قبل إرسال أي طلب إلى السحابة.

### GitLab CI {#gitlab-ci}

يكتب GitLab الرمز المميز في المتغير المسمى تحت `id_tokens`، مع الجمهور الذي تتوقعه السحابة.  بالنسبة إلى Microsoft Entra، يكون الجمهور `api://AzureADTokenExchange`، ويحتاج تسجيل التطبيق إلى بيانات اعتماد متحدة للمشروع:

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

عيّن `oidc: true` على الخطوة، وسجّل جهة الإصدار والجمهور الخاصين بمساحة العمل في AWS IAM، واسمح لموضوع الخطوة بتولي الدور.  يضع Bitbucket الرمز المميز في `BITBUCKET_STEP_OIDC_TOKEN`، وهو الافتراضي لهذا المصدر:

```json
{"aws": {"federation": {"source": "bitbucket", "target": "aws", "role_arn_env_var": "STACKQL_AWS_ROLE_ARN", "region": "us-east-1"}}}
```

### Kubernetes {#kubernetes}

شغّل StackQL في وحدة pod لها حساب خدمة مخصص لها، وركّب رمزًا مميزًا مسقطًا لحساب الخدمة.  يجب أن تقبل سياسة الثقة الخاصة بدور AWS جهة الإصدار الخاصة بنظام المجموعة، والجمهور `sts.amazonaws.com`، والموضوع `system:serviceaccount:<namespace>:<service-account>`.  يتم إسقاط الرمز المميز مع ذلك الجمهور:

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

ركّب وحدة التخزين في `/var/run/federation` في حاوية StackQL، واجعل المصدر يشير إلى الملف:

```json
{"aws": {"federation": {"source": "kubernetes", "token_file": "/var/run/federation/token", "target": "aws", "role_arn_env_var": "STACKQL_AWS_ROLE_ARN", "region": "us-east-1"}}}
```

### Keycloak {#keycloak}

يمكن لجهة إصدار مثل Keycloak توفير الرمز المميز من خلال منح بيانات اعتماد العميل.  في المجال (realm)، أنشئ عميل OpenID Connect مع تمكين مصادقة العميل وأدوار حساب الخدمة، وأضف أداة تعيين للجمهور (audience mapper) حتى يحمل رمز الوصول المميز الخاص به الجمهور الذي تثق به السحابة.  بالنسبة إلى Google Cloud، أنشئ موفر مجموعة هوية حمل العمل من نوع OIDC لهذا المجال، وامنح كيان الأمان الناتج عن التعيين حق الوصول إلى الموارد التي يقرؤها.  مع وجود معرف العميل وسره في `KEYCLOAK_CLIENT_ID` و`KEYCLOAK_CLIENT_SECRET`:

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

عندئذ يعمل استعلام مثل `SELECT name FROM google.storage.buckets WHERE project = 'my-project';` باستخدام الرمز المميز الناتج عن التبادل.  أضف `google_service_account` لانتحال هوية حساب خدمة بدلًا من استخدام كيان الأمان المتحد مباشرة.
