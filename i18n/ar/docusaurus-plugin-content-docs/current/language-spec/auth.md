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
description: "AUTH في StackQL: تسجيل الدخول إلى موفر للجلسة الحالية باستخدام AUTH LOGIN ... INTERACTIVE، وإنهاء تسجيل الدخول باستخدام AUTH REVOKE."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

تسجل الدخول إلى موفر للجلسة الحالية، أو تنهي تسجيل الدخول.  تسجيل الدخول التفاعلي متاح في StackQL من الإصدار `v1.2.1025` فصاعدًا.

راجع أيضًا:  
[[ تسجيل الدخول والاتحاد ]](/getting-started/sign-in-and-federation) [[ استخدام موفر ]](/getting-started/using-a-provider) [[` SET `]](/language-spec/set)

* * *

## بناء الجملة {#syntax}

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
اسم الموفر كما يُستخدم في الاستعلامات، على سبيل المثال `aws`.  مطلوب.

__*INTERACTIVE*__  
تبدأ تدفق تسجيل الدخول الذي يحدده إدخال الموفر في العلامة [`--auth`](/command-line-usage/global-flags)، وتطبع العنوان الذي يجب فتحه (والرمز الذي يجب إدخاله، في حالة تدفق تخويل الجهاز) في تدفق التشخيص، وتنتظر انتهاء تسجيل الدخول:

| إدخال `--auth` للموفر | التدفق |
|--|--|
| `"type": "interactive"` مع عنوان URL للتخويل | رمز تخويل OAuth 2.0 مع PKCE، ويكتمل برد اتصال إلى عنوان استرجاع على الجهاز المحلي.  راجع [تسجيل الدخول باستخدام OAuth](/getting-started/sign-in-and-federation#oauth-sign-in). |
| `"type": "aws_identity_center"` | تخويل الجهاز في AWS IAM Identity Center، ويكتمل في أي متصفح.  راجع [AWS IAM Identity Center](/getting-started/sign-in-and-federation#aws-iam-identity-center). |

<br/>

تفشل الجملة `AUTH LOGIN <provider> INTERACTIVE` لموفر ليس له مثل هذا الإدخال مع الخطأ `auth: unknown type "interactive"`.  بدون `INTERACTIVE`، لا تزال الجملة `AUTH LOGIN <provider>` تبدأ تسجيل الدخول بتخويل الجهاز لإدخال `aws_identity_center`؛ أما لإدخال OAuth أو لبيانات الاعتماد القائمة على المفاتيح فلا تبدأ أي تسجيل دخول، وتتحقق فقط من إمكانية تحميل بيانات الاعتماد المكونة للموفر.

تنهي الجملة `AUTH REVOKE <provider>` تسجيل دخول OAuth الذي تحتفظ به الجلسة، وتحذف تسجيل الدخول المحفوظ في حالة AWS IAM Identity Center، لذا يحتاج الاستعلام التالي إلى جملة `AUTH LOGIN` جديدة.  لا يتم إبطال بيانات الاعتماد المأخوذة من متغيرات البيئة أو ملفات المفاتيح: في حالة حساب الخدمة تفشل الجملة مع الخطأ `service account credentials cannot be revoked through AUTH REVOKE`.

تعمل الجملتان في واجهة الأوامر التفاعلية وفي الأمر `stackql exec`.  ينتمي تسجيل الدخول إلى الجلسة: يستمر تسجيل الدخول باستخدام OAuth حتى انتهاء العملية، ويُحفظ تسجيل الدخول إلى AWS IAM Identity Center أيضًا تحت جذر التطبيق للعمليات اللاحقة.  عند تمكين [إدارة الوصول](/command-line-usage/access-management)، تُرفض الجملتان `AUTH LOGIN` و`AUTH REVOKE`؛ وفّر بيانات اعتماد الموفرين من خلال تكوين المضيف بدلًا من ذلك.

* * *

## أمثلة {#examples}

### تسجيل الدخول إلى AWS IAM Identity Center {#sign-in-to-aws-iam-identity-center}

يتم تشغيل واجهة الأوامر مع إدخال `aws_identity_center` يسمي ملف تعريف AWS يستخدم `sso_session`.  تطبع الجملة `AUTH LOGIN` عنوان تحقق ورمزًا؛ وبعد الموافقة في متصفح، يتم توقيع الاستعلامات في واجهة الأوامر نفسها باستخدام بيانات الاعتماد المؤقتة للدور:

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

يفشل الاستعلام قبل تسجيل الدخول مع الخطأ `AWS IAM Identity Center sign-in required; run AUTH LOGIN aws INTERACTIVE with the selected SSO profile`.

### إنهاء تسجيل الدخول {#end-a-sign-in}

بعد `AUTH REVOKE`، يختفي تسجيل الدخول المحفوظ إلى AWS، لذا يفشل أي استعلام لاحق مع خطأ طلب تسجيل الدخول حتى يتم تشغيل الجملة `AUTH LOGIN` مرة أخرى:

```sql
AUTH REVOKE aws;
```
