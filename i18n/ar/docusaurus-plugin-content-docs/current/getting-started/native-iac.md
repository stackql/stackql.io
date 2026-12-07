---
title: IaC الأصلية (معاينة)
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - البنية التحتية كتعليمات برمجية
  - iac
  - الحالة المطلوبة
  - المواءمة
  - معاينة
description: "مواءمة عمليات النشر السحابية ومعاينتها وتطبيقها وإزالتها واستعادتها من مواصفة موارد للحالة المطلوبة بجمل SQL على علاقات stackql_preview.iac، وهي ميزة في مرحلة المعاينة في StackQL."
image: "/img/stackql-featured-image.png"
---

راجع أيضًا:  
[[ المعاملات ]](/language-spec/transactions) [[ جلسات الموفرين والأسرار ]](/getting-started/provider-sessions) [[` mcp `]](/command-line-usage/mcp) [[ العلامات العامة ]](/command-line-usage/global-flags)

يعرض StackQL محرك حالة مطلوبة كعلاقات SQL ضمن `stackql_preview.iac`.  تتم مواءمة مجموعة مسماة من الموارد، معلنة في مواصفة موارد بتنسيق JSON أو منشأة من تصميم مرجعي مدمج، باستخدام `INSERT`، ومعاينتها باستخدام `SELECT`، وإزالتها باستخدام `DELETE`، واستعادتها باستخدام `UPDATE`.  يسجل StackQL الموارد التي يديرها، مع هوياتها وتبعياتها، في دفتر أستاذ محلي، وتستخدم عمليات التشغيل اللاحقة على المجموعة نفسها دفتر الأستاذ هذا لتحديث الموارد نفسها أو إزالتها.  يحتفظ دفتر الأستاذ بالملكية والتقدم، لا بنسخة من سمات الموارد: تتم مقارنة الحالة المطلوبة بالحالة الفعلية لدى الموفر في كل عملية تشغيل.

:::caution[معاينة]

IaC الأصلية ميزة في مرحلة المعاينة: قد يتغير السلوك وبناء الجملة والإخراج بين الإصدارات دون إشعار، لذا لا تعتمد عليها في بيئة الإنتاج.  أفعال SQL الموضحة هنا متاحة في StackQL من الإصدار `v1.1.975` فصاعدًا.  استخدمت الإصدارات من `v1.0` إلى `v1.1.959` جملة `SELECT` على `stackql_preview.iac.run` و`stackql_preview.iac.destroy` بدلًا من ذلك؛ ولم يعد أي من الشكلين مقبولًا.

:::

IaC الأصلية منفصلة عن [stackql-deploy](https://stackql-deploy.io/)، إطار عمل النشر في StackQL، الذي يشغل استعلامات StackQL عادية من ملف بيان ولا يحتفظ بأي حالة خاصة به.

## تمكين IaC الأصلية {#enabling-native-iac}

لا توجد العلاقات إلا عند تشغيل StackQL مع التفعيل الاختياري لميزات المعاينة.  بدونه، تفشل الجملة مع الخطأ `could not locate table`:

```bash
stackql shell --preview '{"unstable":true}'
```

تعمل العلامة نفسها مع `exec` و`srv` و`mcp`.  ينقل المفتاح `iacStateRoot` في `--preview` دفتر الأستاذ من موقعه الافتراضي ضمن جذر التطبيق (راجع [دفتر الأستاذ وموقع الحالة](#ledger-and-state-location)):

```bash
stackql shell --preview '{"unstable":true,"iacStateRoot":"/srv/stackql/iac"}'
```

تحتاج المواءمة والمعاينة والإزالة أيضًا إلى بيانات اعتماد للموفرين الواردين في المواصفة، ويتم حلها كما في أي استعلام آخر.

## العلاقات والأفعال {#relations-and-verbs}

<div className="table-stack-mobile">

| الجملة | الأثر |
|--|--|
| `INSERT INTO stackql_preview.iac.run` | توائم مجموعة مع الحالة المطلوبة: تنشئ كل مورد أو تحدثه أو تتركه دون تغيير. |
| `DELETE FROM stackql_preview.iac.run` | تزيل موارد المجموعة باستخدام الهويات والتبعيات الموجودة في دفتر الأستاذ.  تُحذف الموارد التابعة أولًا. |
| `SELECT ... FROM stackql_preview.iac.plan` | تعاين عملية مواءمة: صف واحد لكل مورد مع الإجراء المخطط له ومجموعة التغييرات.  تقرأ دفتر الأستاذ وحالة الموفر؛ ولا ترسل أي عمليات لتعديل البيانات ولا تكتب أي شيء. |
| `INSERT INTO stackql_preview.iac.plan` | تطبق مجموعة تغييرات أعادتها عملية معاينة. |
| `UPDATE stackql_preview.iac.recover` | تسجل نتيجة تحقق منها المشغل لإدخال معلق في دفتر الأستاذ.  دفتر الأستاذ المحلي فقط؛ لا استدعاءات للموفر. |
| `SELECT ... FROM stackql_preview.iac.ledger` | تقرأ هويات الموارد ومراحلها.  لا أقفال ولا دفاتر يومية ولا استدعاءات للموفر. |
| `INSERT INTO stackql_preview.iac.run (blueprint, ...)` | توائم تصميمًا مرجعيًا مدمجًا مثل `aws_vpc_subnet`. |

</div>

<br/>

يُرفض أي فعل آخر برسالة تذكر الجملة التي يجب استخدامها، على سبيل المثال `SELECT` من `run`:

```sql
/*
SELECT * FROM stackql_preview.iac.run WHERE collection = 'demo';
-- FAILS with use INSERT INTO stackql_preview.iac.run to converge or DELETE FROM stackql_preview.iac.run to destroy
*/
```

### الاكتشاف {#discovery}

تسرد `SHOW` و`DESCRIBE` العلاقات وما تقبله، ولا تحتاجان إلى مجموعة ولا تجريان أي استدعاءات للموفر:

```sql
SHOW RESOURCES IN stackql_preview.iac;
```

```
|----------------|------------------------------------|
|      name      |                 id                 |
|----------------|------------------------------------|
| run            | stackql_preview.iac.run            |
|----------------|------------------------------------|
| recover        | stackql_preview.iac.recover        |
|----------------|------------------------------------|
| ledger         | stackql_preview.iac.ledger         |
|----------------|------------------------------------|
| plan           | stackql_preview.iac.plan           |
|----------------|------------------------------------|
| aws_vpc_subnet | stackql_preview.iac.aws_vpc_subnet |
|----------------|------------------------------------|
```

تعطي `SHOW METHODS` الأفعال والإدخالات المطلوبة لعلاقة:

```sql
SHOW METHODS IN stackql_preview.iac.run;
```

```
|------------|------------------------------------|---------|
| MethodName |           RequiredParams           | SQLVerb |
|------------|------------------------------------|---------|
| run        | collection, one of                 | INSERT  |
|            | blueprint/resources/resources_file |         |
|------------|------------------------------------|---------|
| destroy    | collection                         | DELETE  |
|------------|------------------------------------|---------|
```

تسرد `SHOW METHODS IN stackql_preview.iac.plan` الأسلوب `preview` (`SELECT`، ويتطلب `collection` و`resources`) والأسلوب `apply` (`INSERT`، ويتطلب `collection` و`change_set`).  تسرد `DESCRIBE stackql_preview.iac.plan` أعمدة المعاينة الخمسة، وتسرد `DESCRIBE EXTENDED stackql_preview.iac.aws_vpc_subnet` إدخالات تصميم مرجعي.  وتجيب `DESCRIBE` على `run` أو `ledger` أو `recover` بأن العلاقة تأخذ مواصفة بدلًا من أعمدة.

## قواعد الجمل {#statement-rules}

- استخدم دائمًا الاسم المؤهل بالكامل `stackql_preview.iac.<relation>`.
- تحتاج جملة `INSERT` إلى قائمة أعمدة وصف `VALUES` واحد بالضبط.
- كل قيمة هي قيمة حرفية نصية أو رقمية؛ وتُرفض التعبيرات مثل `concat(...)`.  يوضع JSON في قيمة حرفية نصية في SQL.  يتم حل [متغيرات الجلسة](/getting-started/session-variables) (`$name`) إلى قيم حرفية أولًا، وهي مقبولة.
- لا تقبل العبارة `WHERE` إلا شروط `column = literal` المربوطة بـ `AND`؛ وتُرفض `LIKE` و`>` و`OR` و`ORDER BY`.
- مع `RETURNING *` تعيد الجملة صفوف نتائجها.  وبدونها، تكتمل عملية المواءمة أو الإزالة حتى النهاية مع ذلك، ولا تعيد أي صفوف، وتفشل إذا فشل أي مورد أو ظل عالقًا.
- يؤدي المورد الذي فشل أو حدث فيه خطأ أو ظل عالقًا إلى فشل الجملة، وينتهي الأمر `stackql exec` بحالة الخروج `1`؛ ولا تزال صفوف التشخيص تُعاد مع `RETURNING *`.

## المعلمات {#parameters}

| المعلمة | تستخدمها | القاعدة |
|--|--|--|
| `collection` | كل جملة | مطلوبة.  بادئة مفتاح دفتر الأستاذ، ونطاق التأجير، والوسيلة التي تشير بها عمليات التشغيل اللاحقة إلى الموارد نفسها. |
| `resources` | `run` `INSERT`، `plan` `SELECT` | [مواصفة موارد](#resource-specification) بتنسيق JSON ضمن الجملة.  المصدر الوحيد الذي تقبله المعاينة. |
| `resources_file` | `run` `INSERT` | مسار ملف مواصفة بتنسيق JSON، تقرؤه عملية StackQL. |
| `blueprint` | `run` `INSERT` | معرف [تصميم مرجعي](#blueprints)، على سبيل المثال `aws_vpc_subnet`؛ وإدخالاته أعمدة إضافية. |
| `inputs` | `run` `INSERT`، `plan` | كائن JSON واحد يحتوي على إدخالات الربط.  تحتفظ أرقام JSON بدقتها؛ والسلاسل النصية قيم حرفية، وليست SQL ولا قوالب. |
| `inputs_file` | `run` `INSERT`، `plan` | مسار ملف يحتوي على الكائن نفسه.  قدّم `inputs` أو `inputs_file`، لا كليهما. |
| `state` | كل جملة | اسم دليل اختياري، نسبي إلى جذر حالة IaC وداخله.  الافتراضي: الجذر نفسه. |
| `region` وأي عمود آخر | `run`، `plan` | لا يستهلكها StackQL: تُمرر كنطاق تنفيذ لعملية التشغيل (معلمات الموفر).  ترفضها `ledger` و`recover`. |
| `run_id` | `run` | اختيارية.  يختم StackQL كل تنفيذ بمعرف فريد `<UTC timestamp>-<random>` عند حذفها؛ ويجب أن يكون المعرف الصريح فريدًا داخل دليل الحالة. |
| `prune` | `run` `INSERT`، `plan` `SELECT` | اختيارية، `0` (افتراضي) أو `1`.  مع `1`، تُحذف الموارد المسجلة في دفتر أستاذ المجموعة وغير الموجودة في المواصفة.  راجع [تقليم الموارد المغفلة](#pruning-omitted-resources).  من الإصدار `v1.2.1025`. |
| `change_set` | `plan` `INSERT` | مطلوبة.  السلسلة النصية `change_set` من صف معاينة. |
| `keys` | `run` `DELETE` | اختيارية.  مصفوفة JSON غير فارغة من مفاتيح الموارد لإزالة جزئية، على سبيل المثال `'["aws/ec2/subnet"]'`. |
| `resource_key` | `ledger`، `recover` | مرشح اختياري على `ledger`؛ ومطلوبة على `recover`. |
| `version`، `outcome`، `identity` | `recover` | راجع [الاستعادة](#recovery). |

<br/>

تحتاج `INSERT INTO stackql_preview.iac.run` إلى واحدة بالضبط من `blueprint` أو `resources` أو `resources_file`.  تتطلب `SELECT FROM stackql_preview.iac.plan` المعلمتين `collection` و`resources`.  لا تقبل `ledger` إلا `collection` و`state` و`resource_key`.  تقبل `recover` كلًا من `collection` و`state` و`resource_key` و`version` في `WHERE`، ولا تقبل في `SET` إلا `outcome` و`identity`.

## مواصفة الموارد {#resource-specification}

المواصفة قائمة JSON من الموارد، أو كائن يحتوي العضو `resources` فيه على تلك القائمة.  يجب أن تكون مفاتيح الموارد فريدة.  يذكر كل مورد موفره، وعنوان `service.resource` الذي يتم إنشاؤه من خلاله، وحقل الاستجابة الذي يحمل هويته، ومعلمة الطلب التي تشير إليه بتلك الهوية، إلى جانب خصائصه المطلوبة وتبعياته على الموارد الأخرى.  تعلن المواصفة التالية، من [أمثلة omnisdk](https://github.com/stackql-labs/omnisdk/tree/main/cicd/examples/aws-vpc-subnet)، شبكة VPC في AWS وشبكة فرعية تعتمد عليها:

```json
{
  "resources": [
    {
      "key": "aws/ec2/vpc",
      "provider": "aws",
      "address": "ec2.vpcs",
      "identity": "line_items.VpcId",
      "addressed_by": "VpcId",
      "write_once": {
        "TagSpecification.1.ResourceType": "vpc",
        "TagSpecification.1.Tag.1.Key": "resource-key"
      },
      "desired": {
        "CidrBlock": "10.42.0.0/16",
        "TagSpecification.1.Tag.1.Value": {"from": "self", "attribute": "key"}
      }
    },
    {
      "key": "aws/ec2/subnet",
      "provider": "aws",
      "address": "ec2.subnets",
      "identity": "line_items.SubnetId",
      "addressed_by": "SubnetId",
      "write_once": {
        "TagSpecification.1.ResourceType": "subnet",
        "TagSpecification.1.Tag.1.Key": "resource-key",
        "TagSpecification.1.Tag.1.Value": {"from": "self", "attribute": "key"}
      },
      "desired": {"CidrBlock": "10.42.1.0/24"},
      "inbound": [{"from": "aws/ec2/vpc", "as": "VpcId"}]
    }
  ]
}
```

| الحقل | المعنى |
|--|--|
| `key` | مفتاح مورد فريد داخل المجموعة. |
| `provider`، `address` | الموفر و`service.resource` الذي يتم إنشاء المورد من خلاله. |
| `identity` | حقل الاستجابة الذي يحمل معرف المورد. |
| `addressed_by` | معلمة الطلب التي تأخذ ذلك المعرف لعمليات القراءة والتحديث والحذف. |
| `write_once` | إدخالات الطلب التي تُرسل فقط عند إنشاء المورد. |
| `desired` | الخصائص التي تتم المحافظة عليها في كل عملية مواءمة.  يمكن أن تكون القيمة ربطًا ذا نوع مثل `{"from": "self", "attribute": "key"}`، أو إدخالًا، أو قيمة من البيئة، أو سمة مورد آخر. |
| `inbound` | التبعيات: يمرر `[{"from": "<key>", "as": "<parameter>"}]` هوية المورد `<key>` بصفتها `<parameter>`، ويرتب الموارد للإنشاء والإزالة. |

<br/>

يتم رفض الحقلين المتوقفين `params` و`correlationParam`.  يحدد [omnisdk](https://github.com/stackql-labs/omnisdk) التنسيق الكامل.

## المواءمة {#converge}

تؤدي جملة `INSERT` في `stackql_preview.iac.run` مع ملف مواصفة واسم المجموعة ونطاق التنفيذ إلى مواءمة المجموعة:

```sql
INSERT INTO stackql_preview.iac.run (resources_file, collection, state, region)
VALUES ('/path/to/resources.json', 'my-collection', 'demo', 'ap-southeast-2')
RETURNING *;
```

تحتوي صفوف النتائج على `key` (`<collection>/<resource_key>`) و`status` و`identity`.  يؤدي تشغيل الجملة نفسها مرة أخرى إلى التحقق من ثبات النتيجة عند التكرار: يجب ألا تتغير الهويات وألا يتكرر أي شيء.  يتم الإبلاغ عن `status = 'applied'` أيضًا لمورد لم يحتج إلى أي تغيير.  واصل المواءمة باستخدام أحدث مستند للحالة المطلوبة: إعادة تطبيق مستند أقدم تعد تغييرًا، ويمكن أن تطلب حذف حقول لا يعلنها المستند الأقدم.

### التصاميم المرجعية {#blueprints}

ينشئ التصميم المرجعي مواصفة من بضعة إدخالات.  يتكون `aws_vpc_subnet` من شبكة VPC وشبكة فرعية داخلها؛ و`region` و`vpc_cidr` و`subnet_cidr` مطلوبة، و`vpc_tags` و`subnet_tags` كائنات JSON.  كتل CIDR الخاصة به غير قابلة للتغيير، لذا يُرفض أي تغيير عليها بدلًا من استبدال الموارد، وتُطبق الوسوم عند الإنشاء ولا تتم مواءمتها:

```sql
INSERT INTO stackql_preview.iac.run (blueprint, collection, region, vpc_cidr, subnet_cidr)
VALUES ('aws_vpc_subnet', 'my-vpc', 'ap-southeast-2', '10.42.0.0/16', '10.42.1.0/24')
RETURNING *;
```

يؤدي الإدخال المفقود إلى الفشل قبل إرسال أي شيء، على سبيل المثال `omnisdk: vpc_cidr is required`.

## المعاينة والتطبيق {#preview-and-apply}

تعاين جملة `SELECT` على `stackql_preview.iac.plan` مع مواصفة ضمن الجملة عملية المواءمة دون تغيير أي شيء:

```sql
SELECT resource_key, action, reason, depends_on, change_set
FROM stackql_preview.iac.plan
WHERE collection = 'my-collection' AND resources = '<inline JSON specification>';
```

قيمة `action` هي `create` أو `update` أو `replace` أو `no-op` أو `unknown` (يتم الإبلاغ عنها، على سبيل المثال، لمورد يعتمد على مورد لم يتم إنشاؤه بعد).  العمود `depends_on` مصفوفة JSON.  يحمل كل صف قيمة `change_set` نفسها، وتطبقها جملة `INSERT` في العلاقة نفسها:

```sql
INSERT INTO stackql_preview.iac.plan (collection, change_set)
VALUES ('my-collection', '<change_set>')
RETURNING status;
```

- استخدم قيم `collection` و`state` وأعمدة النطاق والإدخالات نفسها المستخدمة في المعاينة.
- يعيد التطبيق التحقق من الخطة في ظل تأجير المجموعة، ويُرفض لكونه قديمًا إذا تغيرت الحالة منذ المعاينة؛ فأعد المعاينة.
- مجموعة التغييرات هي JSON داخل قيمة حرفية نصية في SQL، لذا يجب مضاعفة كل `'` وكل `\` فيها.

## الإزالة {#destroy}

تؤدي جملة `DELETE` من `stackql_preview.iac.run`، مع المجموعة والحالة والنطاق المستخدمة في المواءمة نفسها، إلى إزالة المجموعة، بدءًا بالموارد التابعة:

```sql
DELETE FROM stackql_preview.iac.run
WHERE collection = 'my-collection' AND state = 'demo' AND region = 'ap-southeast-2'
RETURNING *;
```

تحتوي صفوف النتائج على `key` و`status`، وعلى `reason` عندما لا تتم إزالة مورد.  يعني الصف الذي يحتوي على `status = 'outstanding'` أن المورد لا يزال موجودًا، وتفشل الجملة مع الخطأ `IaC operation did not complete successfully for key <key> (status outstanding); inspect the journal`.

تؤدي إضافة `keys` إلى إزالة الموارد المسماة فقط.  التحديد الفارغ خطأ، ولا يُحذف المورد الذي تعتمد عليه موارد يتم الاحتفاظ بها:

```sql
DELETE FROM stackql_preview.iac.run
WHERE collection = 'my-collection' AND state = 'demo' AND region = 'ap-southeast-2'
  AND keys = '["aws/ec2/subnet"]'
RETURNING *;
```

بعد الإزالة الجزئية، احذف تعريفات الموارد المحذوفة من المواصفة قبل المواءمة مرة أخرى: بدون [التقليم](#pruning-omitted-resources)، إغفال مورد لا يحذفه، وإعادة تطبيق تعريفه تعيد إنشاءه.

## تقليم الموارد المغفلة {#pruning-omitted-resources}

من الإصدار `v1.2.1025`، يمكن لعملية المواءمة أيضًا حذف ما لم تعد المواصفة تعلنه.  مرّر الحالة المطلوبة الكاملة مع `prune = 1`.  يوفر دفتر الأستاذ هوية كل مورد مغفل؛ ويواءم StackQL الموارد التي يتم الاحتفاظ بها أولًا، ثم يحذف الموارد المغفلة، بدءًا بالموارد التابعة:

```sql
INSERT INTO stackql_preview.iac.run (resources_file, collection, state, region, prune)
VALUES ('/path/to/smaller-collection.json', 'my-collection', 'demo', 'ap-southeast-2', 1)
RETURNING *;
```

لمراجعة عمليات الحذف أولًا، أضف `prune = 1` إلى المعاينة.  يُعاد كل مورد مغفل مع `action = 'delete'` و`reason = 'Omitted from desired state'`، وتحمل مجموعة التغييرات المعادة عملية التقليم، لذا يؤدي تطبيقها باستخدام `INSERT INTO stackql_preview.iac.plan` إلى حذف ما تمت معاينته بالضبط:

```sql
SELECT resource_key, action, reason, change_set
FROM stackql_preview.iac.plan
WHERE collection = 'my-collection' AND resources = '<inline JSON specification>' AND prune = 1;
```

يُرفض التقليم، قبل تغيير أي شيء، في الحالات التالية:

- المواصفة فارغة: `omnisdk: pruning requires a nonempty desired state; use Destroy to remove the whole collection`.  استخدم [`DELETE FROM stackql_preview.iac.run`](#destroy) لإزالة مجموعة كاملة.
- ليس لمورد مغفل هوية مؤكدة في دفتر الأستاذ، على سبيل المثال بعد عملية تشغيل منقطعة: `omnisdk: cannot prune <key> without a confirmed identity`.  عالج ذلك باستخدام [الاستعادة](#recovery) أولًا.
- يعتمد مورد يتم الاحتفاظ به على مورد مغفل: `omnisdk: cannot prune <key>: retained resource <key> depends on it`.

لا تقبل المعلمة `prune` إلا `0` أو `1`؛ وتفشل أي قيمة أخرى مع الخطأ `IaC prune must be 0 or 1`.  أغفل المعلمة `prune` للاحتفاظ بالموارد غير الموجودة في المواصفة.

## دفتر الأستاذ وموقع الحالة {#ledger-and-state-location}

جذر الحالة هو `<approot>/iac`، حيث يكون جذر التطبيق افتراضيًا `.stackql` ضمن دليل العمل الخاص بعملية StackQL (أو قيمة [`--approot`](/command-line-usage/global-flags))؛ ويتجاوزه `iacStateRoot` في `--preview`.  يُحفظ دفتر الأستاذ في `<root>/ledger/<collection>/` ودفاتر يومية التشغيل في `<root>/journal/`؛ ومع `state = 'demo'` ينتقلان إلى `<root>/demo/ledger/<collection>/` و`<root>/demo/journal/`.  يجب أن تكون قيمة `state` اسمًا نسبيًا داخل الجذر.  عند تمكين [إدارة الوصول](/command-line-usage/access-management)، يتم تقسيم الجذر أيضًا حسب السمة `tenant` للجهة المستدعية أو معرف كيان الأمان الخاص بها.  تشير مسارات الملفات (`resources_file` و`inputs_file` وتراكبات `@file`) إلى نظام ملفات عملية StackQL، وهو جهاز الخادم بالنسبة إلى خادم MCP أو خادم بروتوكول اتصال PostgreSQL.

يقرأ الاستعلام التالي هوية كل مورد في مجموعة ومرحلته:

```sql
SELECT resource_key, identity, phase, version
FROM stackql_preview.iac.ledger
WHERE collection = 'my-collection' AND state = 'demo';
```

أعمدة دفتر الأستاذ هي `address` و`addressed_by` و`collection` و`depends_on` و`identity` و`key` و`phase` (`live` أو `pending`) و`provider` و`resource_key` و`version`.  قيمة `identity` في صف `pending` هي الهوية المؤكدة السابقة، وليست دليلًا على أن العملية المعلقة قد حدثت.

حافظ على `collection` و`state` وأعمدة النطاق وجذر الحالة وأي [تراكب مستندات](#provider-overlays) كما هي في كل عملية تشغيل لعملية النشر نفسها: قد يؤدي اختلاف موقع دفتر الأستاذ إلى إنشاء موارد مكررة.  لا تحذف دفتر الأستاذ أو دفاتر اليومية ولا تنقلها ولا تعدلها أبدًا لتجاوز خطأ، ولا تنتقل أبدًا إلى اسم مجموعة جديد للالتفاف على خطأ؛ افحص الصفوف المعادة ودفتر اليومية أولًا.

## الاستعادة {#recovery}

قد تترك عملية انقطعت أو فشلت إدخالًا في دفتر الأستاذ في حالة `pending`، على سبيل المثال عملية إنشاء نتيجتها غير معروفة أو عملية حذف لم يكملها الموفر.  ما دام الإدخال معلقًا، تفشل الإزالة مع الخطأ `<key> has unresolved intent; recover its outcome before destroying this collection`، وتفشل المعاينة التي تتضمن المفتاح مع الخطأ `<key> has unresolved intent; recover it before planning`.  لا تتم إعادة تنفيذ أي شيء تلقائيًا.

1. اقرأ الإدخال ودوّن قيمة `version` الخاصة به:

   ```sql
   SELECT resource_key, identity, phase, version
   FROM stackql_preview.iac.ledger
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet';
   ```

2. تحقق من النتيجة الفعلية لدى الموفر وتأكد من أن العملية لم تعد قيد التنفيذ.  تحقق من الاكتمال والجاهزية، لا من الوجود فقط؛ فالوسوم ليست دليلًا.

3. سجّل النتيجة باستخدام الإصدار من الخطوة 1 (و`state` إذا كانت عملية النشر تستخدم حالة).  تمسح القيمة `absent` عملية إنشاء أولى غير محلولة:

   ```sql
   UPDATE stackql_preview.iac.recover SET outcome = 'absent'
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet' AND version = '1'
   RETURNING *;
   ```

   تسجل القيمة `applied` عملية مكتملة مع هويتها التي تم التحقق منها:

   ```sql
   UPDATE stackql_preview.iac.recover SET outcome = 'applied', identity = 'subnet-0123456789abcdef0'
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet' AND version = '3'
   RETURNING *;
   ```

4. شغّل عملية المواءمة الأصلية مرة أخرى بالمجموعة والحالة والإدخالات والمواصفة نفسها.

تُرفض `absent` ما لم يكن الإدخال عملية إنشاء أولى بلا هوية سابقة وبلا موارد تابعة.  تحتاج `applied` إلى `identity` ولا يمكنها استبدال هوية سابقة.  تحتوي صفوف النتائج على `key` و`identity` و`status` (`recovered_absent` أو `recovered_applied`).  يُرفض الإصدار القديم (`ledger: version conflict: recovery observed 2, current 1`)، وكذلك الإدخال غير المعلق (`<collection>/<key> is not pending`).  تكتب كل عملية استعادة إقرارًا دائمًا في دفتر اليومية.

## تراكبات الموفر {#provider-overlays}

يمكن لعملية النشر التي تحتاج إلى تغييرات في مستندات الموفر، مثل مسار تحديث يفتقر إليه الموفر المنشور، أن تطبق تراكبًا على نسخة الجلسة من مستندات الموفر باستخدام [`SET "$.document_merge"`](/getting-started/provider-sessions#document-merge) قبل المواءمة:

```sql
SET "$.document_merge" = '@/absolute/path/merge.json';

INSERT INTO stackql_preview.iac.run (collection, region, resources_file, inputs_file)
VALUES ('my-collection', 'ap-southeast-2', '/path/to/resources.json', '/path/to/inputs.json')
RETURNING *;

UNSET "$.document_merge";
```

التراكب محصور في نطاق الجلسة، لذا تحتاج واجهة الأوامر التي يعاد فتحها إلى `SET` مرة أخرى قبل متابعة النشر.

## عبر خادم MCP {#through-the-mcp-server}

شغّل [خادم MCP](/command-line-usage/mcp) مع التفعيل الاختياري لميزات المعاينة، على سبيل المثال `stackql mcp --mcp.server.type=stdio --preview '{"unstable":true}'`.  تشغل الأداة [`run_select_query`](/mcp/run_select_query) جمل `SELECT` على `plan` و`ledger`، و`SHOW` و`DESCRIBE`؛ وتشغل الأداة [`run_mutation_query`](/mcp/run_mutation_query) جمل `INSERT` و`DELETE` و`UPDATE`.  كل استدعاء أداة جلسة جديدة، لذا ضع `SET "$.document_merge" = ...;` والجملة التي تحتاج إليها في دفعة `sql` نفسها.  يحدد وضع الخادم مصير كل استدعاء:

| الجملة | الفئة | `read_only` | `safe` (افتراضي) | `delete_safe` | `full_access` |
|--|--|--|--|--|--|
| `SELECT` على `plan` أو `ledger`، `SHOW`، `DESCRIBE` | `select` | سماح | سماح | سماح | سماح |
| `INSERT INTO` `run` أو `plan`، `UPDATE` `recover` | `mutation_create` | رفض | يتطلب موافقة | سماح | سماح |
| `DELETE FROM` `run`؛ `INSERT INTO` `run` مع العمود `prune` (من الإصدار `v1.2.1025`) | `mutation_delete` | رفض | يتطلب موافقة | يتطلب موافقة | سماح |
| دفعة تحتوي على `SET` أو `UNSET` | `unknown` | رفض | يتطلب موافقة | يتطلب موافقة | سماح |

<br/>

قد تستغرق المواءمة والإزالة وقتًا أطول من الإعداد `request_timeout` للخادم.  عند تمكين [ملحق المهام](/command-line-usage/mcp#tasks) على الخادم وإعلانه من جانب العميل، تعمل جملة `INSERT` أو `DELETE` واحدة على `stackql_preview.iac.run` أو جملة `INSERT` على `stackql_preview.iac.plan` كمهمة لها مهلتها الخاصة (الافتراضي 30 دقيقة)؛ أما الدفعة التي تحمل `SET` أيضًا فتعمل بشكل متزامن.  قد تكون عملية المواءمة أو الإزالة التي انتهت مهلتها قد غيرت الموارد بالفعل، لذا اقرأ دفتر الأستاذ قبل إعادة المحاولة.  عند تمكين [ملحق المهارات](/command-line-usage/mcp#skills)، يقدم الخادم أيضًا المهارة `stackql-iac` التي تصف هذه الجمل للوكيل.

## الأذونات {#permissions}

عند تمكين [إدارة الوصول](/command-line-usage/access-management)، تتطلب المواءمة الإذن `execute` على `host/sql/insert` و`host/iac/run`، وتتطلب الإزالة `host/sql/delete` و`host/iac/destroy`، وتتطلب الاستعادة `host/sql/update` و`host/iac/recover`، بالإضافة إلى منح عمليات الموفر وبيانات الاعتماد التي تحتاج إليها الموارد.  تتطلب المواءمة مع `prune = 1`، وجملة `INSERT` في `plan` التي تطبق مجموعة تغييرات تتضمن تقليمًا، الإذن `execute` على `host/iac/destroy` أيضًا.

## استكشاف الأخطاء وإصلاحها {#troubleshooting}

- `'state' must name a directory inside the iac state root`: استخدم اسمًا نسبيًا بدون `..`.
- `ledger accepts collection, state and optional resource_key predicates`: أزل `region` وأعمدة النطاق الأخرى من عمليات قراءة دفتر الأستاذ.
- أخطاء بيانات الاعتماد عند الإزالة: لا يتم تمرير تكوين `--auth` إلا لموفر المورد الأول في عملية مواءمة أو معاينة.  أما الإزالة، والموفرون بعد الأول، فيحلون بيانات الاعتماد من إعدادات مستند الموفر نفسه ومتغيرات البيئة.
- تترك عملية التشغيل الفاشلة التي تبلغ عن تعويض مواردها وعدم بقاء أي مورد عالق علامات حذف (tombstones) لتلك المفاتيح في دفتر الأستاذ.  تحقق من أن الموارد القديمة لم تعد موجودة لدى الموفر قبل المواءمة مرة أخرى.
