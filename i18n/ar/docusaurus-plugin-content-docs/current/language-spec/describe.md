---
title: DESCRIBE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - جرد الموارد السحابية
description: "DESCRIBE في StackQL: سرد حقول مورد، أو معلمات أسلوب محدد ونوع قيمته المرجعة، قبل الاستعلام عنه أو تعديله."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';
import Tabs from '@theme/Tabs';
import TabItem from '@theme/TabItem';

تصف موردًا أو أسلوبًا محددًا لمورد.

راجع أيضًا:
[[ التسلسل الهرمي لموارد StackQL ]](/getting-started/resource-hierarchy)

* * *

## بناء الجملة {#syntax}

*describeStatement::=*

<RailroadDiagram
type="describe"
/>

&nbsp;
&nbsp;

```sql
DESCRIBE [ METHOD ] [ EXTENDED ] <multipartIdentifier> ;
DESC [ EXTENDED ] <multipartIdentifier> ;
```

يقبل StackQL الكلمة الأساسية `DESC` كاسم مستعار لـ `DESCRIBE` عند وصف مورد؛ أما جملة `DESCRIBE METHOD` فتتطلب الكلمة الأساسية كاملة.

## الاستجابة {#response}

<Tabs
  defaultValue="describe-resource"
  values={[
    { label: 'DESCRIBE', value: 'describe-resource', },
    { label: 'DESCRIBE METHOD', value: 'describe-method', },
  ]
}>
<TabItem value="describe-resource">

| العمود | الوصف |
| --- | --- |
| `name` | اسم الحقل |
| `type` | نوع البيانات (`string`، `integer`، `boolean`، `number`، `object`، `array`) |
| `description` | وصف الحقل (عند تحديد `EXTENDED`) |

</TabItem>
<TabItem value="describe-method">

| العمود | الوصف |
| --- | --- |
| `name` | اسم الحقل |
| `type` | نوع البيانات (`string`، `integer`، `boolean`، `number`، `object`، `array`) |
| `param_type` | `input_required` أو `input_optional` أو `output` |
| `shape` | كائن JSON يصف الحقل: `type`، وحيثما ينطبق ذلك `format` و`enum` و`wire_name` (اسم الحقل في واجهة API نفسها) و`child_count` و`properties` و`required` و`items`.  يتم توسيع الكائنات والمصفوفات المتداخلة مستوى واحدًا؛ وتحمل العقدة التي يستمر مخططها `truncated: true`.  ومع `EXTENDED`، يتضمن أيضًا `description` |
| `description` | وصف الحقل (عند تحديد `EXTENDED`) |

</TabItem>
</Tabs>

* * *

## أمثلة {#examples}

### جملة `DESCRIBE` أساسية {#basic-describe-statement}
شغّل جملة `DESCRIBE` أساسية لسرد الحقول في مورد من جلسة مصادق عليها.

```sql
-- Show the available fields in a Compute Engine resource
DESCRIBE google.compute.instances;
```

### جملة `DESCRIBE` موسعة {#extended-describe-statement}
شغّل جملة `DESCRIBE` موسعة لسرد الحقول في مورد وأوصافها من جلسة مصادق عليها.

```sql
-- Show the available fields in a Compute Engine resource
DESCRIBE EXTENDED google.compute.instances;
```

### الاسم المستعار `DESC` {#desc-alias}
الكلمة الأساسية `DESC` اختصار لـ `DESCRIBE` عند وصف مورد، مع `EXTENDED` أو بدونها.  ويعاملها StackQL كجملة للقراءة فقط في كل موضع يعامل فيه `DESCRIBE` كذلك، بما في ذلك الأداة `run_select_query` في خادم MCP في الوضعين `read_only` و`safe`.

```sql
-- Same result as DESCRIBE EXTENDED google.compute.instances
DESC EXTENDED google.compute.instances;
```

### جملة `DESCRIBE METHOD` أساسية {#basic-describe-method-statement}
افحص أسلوبًا واحدًا لمورد. تتضمن النتيجة معلمات الإدخال وحقول الاستجابة، مع عرض المستوى الأول من البنية المتداخلة في العمود `shape`.  بدءًا من الإصدار `v1.1.959`، تعيد جملة `DESCRIBE METHOD` طريقة العرض السطحية هذه مع الأنواع، ولا تقرأ إلا مستندات الموفر التي تم التحقق منها، دون أي استدعاءات لواجهة API الخاصة بالموفر؛ وتضيف `EXTENDED` الأوصاف.

```sql
-- Show the inputs and outputs for the buckets.get method
DESCRIBE METHOD google.storage.buckets.get;
```

### جملة `DESCRIBE METHOD` موسعة {#extended-describe-method-statement}
شغّل جملة `DESCRIBE METHOD` موسعة لتضمين وصف لكل حقل إلى جانب الشكل.

```sql
-- Show inputs, outputs, and descriptions for the buckets.insert method
DESCRIBE METHOD EXTENDED google.storage.buckets.insert;
```

### اكتشاف حمولة `INSERT` {#discovering-an-insert-payload}
جملة `DESCRIBE METHOD` هي الوسيلة المعيارية لاكتشاف الحقول التي تقبلها جملة `INSERT` (أو أي أسلوب لتعديل البيانات). تظهر حقول نص الطلب كإدخالات `data__` بأنواعها المعلنة، ويعرض العمود `shape` المستوى الأول من كل حقل متداخل.

```sql
-- See what google.compute.instances.insert accepts
DESCRIBE METHOD EXTENDED google.compute.instances.insert;
```

### التعمق في حقل متداخل {#drilling-into-a-nested-field}
تعيد العلاقة `stackql_preview.metadata.method_fields` طريقة العرض نفسها مع التحكم في التوسيع، ولا تحتاج إلى العلامة `--preview`.  تقبل `SELECT *` وتتطلب الشروط `provider` و`service` و`resource` و`method`.  الشروط الاختيارية هي `path` (مسار مفصول بنقاط إلى الحقل المراد توسيعه، مع اجتياز عناصر المصفوفات ضمنيًا) و`depth` (عدد المستويات المراد توسيعها، القيمة الافتراضية `1`، والحد الأقصى `32`) و`descriptions` (`'true'` لتضمين الأوصاف) و`param_type` (`input` أو `output` أو `input_required` أو `input_optional`) و`include_global` (`'true'` لتضمين معلمات الاستعلام الاختيارية التي يعلنها مستند الموفر على المستوى العام).  تقتصر طريقة العرض على 4096 عقدة مخطط.  تقبل أداة MCP [`describe_method`](/mcp/describe_method) الخيارات نفسها.

يوسع الاستعلام التالي تكوينات الوصول لواجهات الشبكة الخاصة بمثيل بعمق مستويين، مع الأوصاف، ويعرض إدخالات الطلب فقط:

```sql
SELECT * FROM stackql_preview.metadata.method_fields
WHERE provider = 'google' AND service = 'compute'
  AND resource = 'instances' AND method = 'insert'
  AND path = 'data__networkInterfaces.accessConfigs'
  AND depth = 2 AND descriptions = 'true' AND param_type = 'input';
```
