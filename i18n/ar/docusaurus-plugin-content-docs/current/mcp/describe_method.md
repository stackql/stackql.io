---
title: describe_method
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - mcp
  - describe_method
  - model context protocol
description: أداة MCP تعيد عقد الإدخال والإخراج ذا الأنواع المحددة لأسلوب وصول واحد في StackQL، مع توسيع المخططات المتداخلة حسب العمق أو المسار
image: "/img/stackql-featured-image.png"
---

تعيد عقد الإدخال والإخراج ذا الأنواع المحددة لأسلوب وصول واحد: إدخالاته، بما في ذلك حقول نص الطلب، وحقول الاستجابة لكل صف. من هنا يحصل الوكيل على أسماء الأعمدة: يحمل كل صف قيمة `param_type` هي `input_required` (شرط `WHERE` إلزامي يتطلب مطابقة تامة) أو `input_optional` أو `output` (حقل يمكن أن تشير إليه جملة `SELECT` أو عبارة `RETURNING`). لا توجد للمورد قائمة حقول واحدة، لأن كل أسلوب يعيد شكله الخاص، لذا استدع هذه الأداة للأسلوب الذي اخترته من [`list_methods`](/mcp/list_methods) قبل أول استعلام عليه.

من الإصدار `v1.1.959`، تكون النتيجة سطحية افتراضيًا: يتم توسيع الكائنات والمصفوفات المتداخلة بمستوى واحد، مع أعداد العناصر الفرعية وعلامات الاقتطاع حيث يستمر المخطط، ويتم إغفال الأوصاف.  استخدم `depth` و`path` للتعمق في حقل متداخل، و`descriptions` لتضمين أوصاف الحقول.  يقرأ الاكتشاف مستندات الموفر التي تم التحقق منها ولا يجري أي استدعاءات لواجهة API الخاصة بالموفر.  في الإصدارات السابقة، كانت الأداة تعيد دائمًا العقد الكامل والموسع.

راجع أيضًا:
[[ نظرة عامة على MCP ]](/command-line-usage/mcp) [[ `list_methods` ]](/mcp/list_methods) [[ `run_select_query` ]](/mcp/run_select_query)

* * *

## الإدخالات {#inputs}

| الوسيطة | مطلوب | الوصف |
|--|--|--|
|`provider`|نعم|اسم الموفر.|
|`service`|نعم|الخدمة ضمن هذا الموفر.|
|`resource`|نعم|المورد ضمن `provider.service`.|
|`method`|نعم|اسم الأسلوب كما تعيده الأداة [`list_methods`](/mcp/list_methods).|
|`depth`|لا|عدد مستويات المخطط المتداخل المراد توسيعها.  القيمة الافتراضية `1`، والحد الأقصى `32`.|
|`path`|لا|مسار منقط إلى حقل متداخل لتوسيعه بدلًا من العقد كاملًا، على سبيل المثال `data__networkInterfaces.accessConfigs`.  يتم اجتياز عناصر المصفوفات ضمنيًا.|
|`descriptions`|لا|تضمّن القيمة `true` أوصاف الحقول.  القيمة الافتراضية `false`.|
|`param_type`|لا|إعادة حقول `input` أو `output` أو `input_required` أو `input_optional` فقط.|
|`include_global`|لا|تضمّن القيمة `true` عناصر التحكم الاختيارية في الاستعلام التي يعلنها مستند الموفر على المستوى العام بدلًا من كل أسلوب على حدة.  القيمة الافتراضية `false`.|
|`format`|لا|تنسيق عرض النص: `markdown` أو `json`.  عند حذفها، تستخدم الأداة إعداد العرض الخاص بالخادم.|

<br/>

يقتصر العرض الواحد على 4096 عقدة مخطط؛ ويفشل العرض الأكبر بخطأ يطلب قيمة `path` أو `depth` أضيق.  ويتوفر العرض نفسه في SQL من خلال [`DESCRIBE METHOD`](/language-spec/describe) والعلاقة `stackql_preview.metadata.method_fields`.

<br/>

:::info

لا يجوز أن تحتوي المعرفات على مسافات بيضاء أو فواصل منقوطة أو شرطات مائلة عكسية؛ ويتم رفض مثل هذا الإدخال قبل بناء أي جملة.  من الإصدار `v1.2.1025`، لا يجوز أيضًا أن يحتوي اسم الموفر على علامات اقتباس أو علامات اقتباس عكسية أو شرطات مائلة أو `..`، ويُرفض مع الخطأ `forbidden characters in provider`.

:::

* * *

## الإخراج {#output}

| أداة العرض | الشكل |
|--|--|
| KV | صف واحد لكل حقل إدخال وإخراج: الاسم والنوع و`param_type` (`input_required` أو `input_optional` أو `output`) و`shape` (مجموعة فرعية من JSON Schema تتضمن الخصائص أو العناصر والتعدادات والتنسيقات وأسماء الحقول الأصلية في واجهة API وأعداد العناصر الفرعية وعلامات الاقتطاع)، والوصف مع `descriptions` |

* * *

## التقييد {#gating}

مسموح في جميع أوضاع الخادم. للقراءة فقط.

* * *

## مثال {#example}

جرّب هذا الموجه مع أي عميل MCP مسجل فيه خادم StackQL MCP:

```
Show me everything I need to know to call the insert method  
on Google Compute networks -- required parameters,  
optional parameters, and the request body shape.
```

إليك مثالًا في Claude Desktop:

<video autoPlay loop muted playsInline style={{maxWidth: '600px', width: '100%', display: 'block', margin: '0 auto', border: 'none', outline: 'none'}}>
  <source src="/img/videos/claude_desktop_mcp_describe_method_web.webm" type="video/webm" />
  <source src="/img/videos/claude_desktop_mcp_describe_method_web.mp4" type="video/mp4" />
</video>
