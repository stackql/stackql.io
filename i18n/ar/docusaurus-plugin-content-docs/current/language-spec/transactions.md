---
title: المعاملات
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - المعاملات
  - begin
  - commit
  - rollback
  - التعويض
description: "BEGIN وCOMMIT وROLLBACK في StackQL: تجميع جمل INSERT للموفر بحيث يتجاهل التراجع الموارد التي كانت ستنشئها أو يحذفها، مع دفاتر يومية دائمة واستعادة وتكوين لكل جلسة."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

تجمع جمل الموفر بحيث يتم تأكيدها معًا، أو التراجع عنها بحذف الموارد التي أنشأتها.  متاح في StackQL من الإصدار `v1.1.959` فصاعدًا.

راجع أيضًا:  
[[` INSERT `]](/language-spec/insert) [[` SET `]](/language-spec/set) [[ IaC الأصلية (معاينة) ]](/getting-started/native-iac) [[ العلامات العامة ]](/command-line-usage/global-flags)

* * *

## بناء الجملة {#syntax}

*beginStatement::=*

<RailroadDiagram
type="begin"
/>

*commitStatement::=*

<RailroadDiagram
type="commit"
/>

*rollbackStatement::=*

<RailroadDiagram
type="rollback"
/>

&nbsp;  
&nbsp;  

```sql
{ BEGIN | START TRANSACTION };
COMMIT;
ROLLBACK;
```

لا تملك واجهات API السحابية معاملات خاصة بها، لذا ينفذ StackQL المعاملة كتعويض: يتم تسجيل كل عملية تعديل بيانات لدى الموفر داخل المعاملة في دفتر يومية دائم، وتتراجع `ROLLBACK` عن عمليات التعديل المنفذة باستدعاء العملية العكسية التي يعلنها الموفر (بالنسبة إلى الإنشاء، عملية الحذف).  ليس هذا عزلًا على مستوى قاعدة البيانات: يرى العملاء الآخرون كل تغيير بمجرد أن يطبقه الموفر، ولا تتم محاكاة أي عزل لواجهة SQL الخلفية.

من الإصدار `v1.1.959`، يتم تشغيل كل معاملة بواسطة دعم المعاملات من `omnisdk` في المحرك دون الحاجة إلى أي تكوين.  تمت إزالة منسقي المعاملات السابقين والعلامة `--acid` في ذلك الإصدار.

## السلوك {#behaviour}

في الوضع المؤجل (`lazy`) الافتراضي، توضع عملية تعديل البيانات داخل المعاملة في قائمة الانتظار بدلًا من إرسالها، وتتجاهل `ROLLBACK` قائمة الانتظار، لذا لا ترسل الجمل التالية أي شيء إلى الموفر:

```sql
BEGIN;
INSERT INTO google.compute.networks (project, data__name, data__autoCreateSubnetworks)
SELECT 'my-project', 'txn-network-01', false;
ROLLBACK;
```

```
transaction begun: Y2JI4I55B3LQLDIFFS2VUCYNT5
mutating statement queued
Rollback OK
```

- تطبع `BEGIN` النص `transaction begun: <id>`، وتطبع عملية التعديل الموضوعة في قائمة الانتظار `mutating statement queued`، وتطبع `COMMIT` النص `transaction committed`، وتطبع `ROLLBACK` النص `Rollback OK`.
- لا يمكن تأكيد سوى عمليات الإنشاء: جملة `INSERT` عبر أسلوب موفر يذكر تعريف `inverse` الخاص به أسلوب الحذف وحقل الاستجابة الذي يحدد المورد المنشأ.  تفشل `UPDATE` و`DELETE` و`REPLACE` وعمليات تعديل البيانات الأخرى، وجملة `INSERT` عبر أسلوب لا يعلن عملية عكسية، قبل إرسال أي شيء إلى الموفر، عند `COMMIT` في الوضع المؤجل (`lazy`) أو عند تنفيذها في الوضع الفوري (`eager`).  تعريفات العمليات العكسية جديدة، ومعظم أساليب الموفرين المنشورة لا تملك تعريفًا بعد، لذا تحقق من الموفر قبل الاعتماد على معاملة معه.  يعلنها مؤلفو الموفرين كما هو موضح في [تطوير موفري StackQL](/developers/developing-stackql-providers#transaction-inverses).
- في الوضع المؤجل (`lazy`)، تُرسل عمليات التعديل الموضوعة في قائمة الانتظار عند `COMMIT`.  أما القراءة، أو الجملة التي تحتوي على `RETURNING`، فترسل أولًا عمليات التعديل الموجودة في قائمة الانتظار لكي ترى أثرها.  في الوضع الفوري (`eager`)، تُرسل كل عملية تعديل عند تنفيذها، وتحذف `ROLLBACK` الموارد التي تم إنشاؤها بالفعل.  يتم تعيين الوضع باستخدام [`$.transaction`](#transaction-configuration)، أو باستخدام `rollback_type` في العلامة [`--session`](/command-line-usage/global-flags) (تحدد `nop`، وهي القيمة الافتراضية، الوضع `lazy`؛ وتحدد `eager` الوضع `eager`).
- داخل المعاملة، تنهي أول جملة فاشلة الدفعة.  يُرفض خطأ بناء الجملة أو جملة DDL المحلية (`CREATE TABLE` و`CREATE VIEW` و`CREATE MATERIALIZED VIEW`) ويؤدي إلى إلغاء المعاملة؛ وبعد ذلك تُرفض `COMMIT` حتى تنفيذ `ROLLBACK`.  خارج المعاملة، تتصرف جمل DDL المحلية كما في السابق.
- تُرفض `SET` و`UNSET` والجمل الأخرى التي ليست عمليات قراءة أو إنشاء لدى الموفر داخل المعاملة مع الخطأ `statement cannot execute inside a provider transaction`.  كوّن الجلسة قبل `BEGIN`.
- تُرفض المعاملات المتداخلة، وتفشل `COMMIT` أو `ROLLBACK` دون معاملة مفتوحة مع الخطأ `no active provider transaction`.
- ينتهي الأمر `stackql exec` بحالة الخروج `1` عندما تفشل جملة داخل معاملة.
- يجب استهلاك مؤشرات القراءة قبل `COMMIT` أو `ROLLBACK`.  تحتاج عملاء PostgreSQL التي تفتح المعاملات ضمنيًا (SQLAlchemy وpsycopg) إلى اتصال `AUTOCOMMIT` لتشغيل جمل DDL المحلية.

يُحفظ دفتر اليومية وسجلات المعاملات مع حالة [IaC الأصلية](/getting-started/native-iac#ledger-and-state-location) ضمن `<approot>/iac`: سجلات المعاملات في `ledger/<collection>/.transactions/` ودفاتر اليومية في `journal/txn-<id>.jsonl`.

## حالة المعاملة {#transaction-status}

تعيد العلاقة `stackql_preview.txn.status` الحقول `id` و`status` و`version` للمعاملة المفتوحة، وعمليات التعديل المعلقة `pending` (مصفوفة JSON)، ولا تأخذ أي شروط:

```sql
BEGIN;
SELECT * FROM stackql_preview.txn.status;
ROLLBACK;
```

```
transaction begun: SHFQN2KCDNFPWNN6XXWPC22KX4
|----------------------------|--------|---------|---------|
|             id             | status | version | pending |
|----------------------------|--------|---------|---------|
| SHFQN2KCDNFPWNN6XXWPC22KX4 | active |       4 | null    |
|----------------------------|--------|---------|---------|
Rollback OK
```

## تكوين المعاملة {#transaction-configuration}

تستخدم المعاملة افتراضيًا المجموعة `sql` في جذر حالة IaC.  تستبدل `SET "$.transaction"` التكوين للمعاملة التالية في الجلسة؛ ويجب أن تكون القيمة كائن JSON كاملًا، وتحتاج إلى `collection`، ولا يمكن تغييرها أثناء وجود معاملة مفتوحة:

```sql
SET "$.transaction" = '{"collection": "demo", "mode": "lazy"}';
BEGIN;
SELECT * FROM stackql_preview.txn.status;
COMMIT;
```

| المفتاح | الوصف |
|--|--|
| `collection` | مطلوب.  مجموعة دفتر الأستاذ التي تسجل المعاملة مواردها فيها. |
| `state` | دليل اختياري ضمن جذر حالة IaC، كما في IaC الأصلية. |
| `mode` | `lazy` أو `eager`، ويتجاوز `rollback_type`. |
| `keys`، `targets` | عنونة صريحة للموارد.  يربط `targets` علاقة بمفتاح موردها وحقل الهوية ومعلمة العنونة، على سبيل المثال `{"aws.ec2.vpcs": {"key": "vpc", "identity": "VpcId", "addressed_by": "VpcId"}}`.  لا يلزم إلا عندما يتعذر اشتقاق هوية عملية الإنشاء من العملية العكسية التي يعلنها الموفر. |
| `lease_seconds` | التأجير المحتفظ به على المجموعة.  القيمة الافتراضية: `300`. |
| `timeout_seconds` | الحد الأقصى لعمر التنفيذ.  القيمة الافتراضية: `900`. |
| `resume_id` | معرف معاملة سابقة لاستئنافها؛ راجع [الاستعادة](#recovery). |

<br/>

تستعيد `UNSET "$.transaction"` القيم الافتراضية.  لا يمكن استخدام الأسماء المستعارة للموفرين (`$.providers`) داخل معاملة.

## الاستعادة {#recovery}

العملية التي تنتهي بينما توجد معاملة مفتوحة تترك المعاملة في دفتر اليومية، وتنتهي صلاحية تأجيرها بعد `lease_seconds`.  لإكمالها، أعد الاتصال، وعيّن المجموعة والحالة نفسيهما مع `resume_id`، ثم نفّذ `BEGIN`؛ اقرأ الحالة قبل أي شيء آخر، ثم نفّذ `COMMIT` أو `ROLLBACK`:

```sql
SET "$.transaction" = '{"collection": "demo", "resume_id": "SHFQN2KCDNFPWNN6XXWPC22KX4"}';
BEGIN;
SELECT * FROM stackql_preview.txn.status;
ROLLBACK;
```

أوقف العملية السابقة أو اعزلها أولًا: لا يمكن للتأجير منع طلبات الموفر التي تكون قيد التنفيذ بالفعل.  لا يمكن استئناف معرف معاملة مغلقة.

عندما تكون نتيجة عملية تعديل غير محسومة، تحقق من حالة الموفر، ثم سجّلها باستخدام `stackql_preview.txn.recover`، مع تمرير `version` المعاملة من الحالة، ومصفوفة JSON باسم `resources` تحتوي على `key` و`outcome` (`applied` أو `absent`) و`version` المرصود للمورد، و`identity` التي تم التحقق منها بالنسبة إلى عملية إنشاء مطبقة، ومع تمرير `continue`: تشهد `'true'` بأن الجملة اكتملت، وتلغي `'false'` الجملة تمهيدًا لتراجع لاحق.  لا ترسل الاستعادة أي طلب إلى الموفر:

```sql
SELECT * FROM stackql_preview.txn.recover
WHERE version = '7'
  AND resources = '[{"key": "item", "outcome": "applied", "version": "2", "identity": "id-0123"}]'
  AND continue = 'false';
ROLLBACK;
```

## الأذونات {#permissions}

عند تمكين [إدارة الوصول](/command-line-usage/access-management)، تتطلب `BEGIN` و`COMMIT` و`ROLLBACK` الإذن `execute` على `host/sql/begin` و`host/sql/commit` و`host/sql/rollback`، وتنطبق عمليات التحقق من الملكية والأذونات على كل عملية في المعاملة.  وبدونها، ترتبط المعاملة المفتوحة بجلستها، لكن معرف المعاملة الدائم لا يثبت ملكية مستخدم لها.
