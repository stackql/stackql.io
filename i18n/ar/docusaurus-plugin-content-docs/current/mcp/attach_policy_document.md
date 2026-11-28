---
title: attach_policy_document
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - mcp
  - attach_policy_document
  - تحميل الملفات
  - model context protocol
description: أداة MCP تقبل مستند سياسة أو امتثال واحدًا ضمن الاستدعاء وتعرضه كمورد MCP للقراءة فقط، وتُنشر عند تمكين ملحق الملفات
image: "/img/stackql-featured-image.png"
---

تقبل مستند سياسة أو امتثال واحدًا كنص، مثل سياسة OPA/Rego أو مجموعة ضوابط امتثال أو مستند GRC آخر، وتعرضه للقراءة فقط كمورد MCP باسم `stackql://policies/<id>`، بحيث يمكن للوكيل قراءته مرة أخرى أثناء التحقق من البنية التحتية الفعلية مقابله.  يُحتفظ بالمستند في ذاكرة الخادم فقط.  متاحة في StackQL من الإصدار `v1.1.975` فصاعدًا.

لا تُنشر الأداة إلا عندما يعمل الخادم مع تمكين [ملحق الملفات](/command-line-usage/mcp#file-uploads) (`server.extensions.files.enabled: true`).

راجع أيضًا:
[[ نظرة عامة على MCP ]](/command-line-usage/mcp) [[ ملحقات MCP ]](/command-line-usage/mcp#mcp-extensions) [[ `run_select_query` ]](/mcp/run_select_query)

* * *

## الإدخالات {#inputs}

| الوسيطة | مطلوب | الوصف |
|--|--|--|
|`document`|نعم|الملف بصفته `FileInput` في MCP مع بايتاته ضمن الاستدعاء: `id` و`mimeType` و`size` مطلوبة، ويحمل `data` المحتوى مرمزًا بتنسيق base64 (RFC 4648، الأبجدية القياسية، مع الحشو)، و`name` و`digest` (`{"algorithm": "sha-256", "value": "<base64url, unpadded>"}`) اختياريان.|
|`label`|لا|اسم للمستند.|

<br/>

الملفات المقبولة هي `.rego` و`.yaml` و`.yml` و`.json` و`.md` و`.txt` و`.csv`، بنوع وسائط نصي (`text/*` أو `application/json` أو `application/yaml` أو `application/octet-stream` يُحكم عليه من المحتوى).  يجب أن يكون المستند نص UTF-8 غير فارغ لا يتجاوز حجمه `server.extensions.files.max_inline_bytes` (1 MiB افتراضيًا، و2 MiB كحد أقصى).  يؤدي غياب `data`، أو base64 غير صالح، أو قيمة `size` لا تطابق البايتات بعد فك الترميز، أو ملف يتجاوز الحد، أو ملخص خاطئ، أو محتوى ثنائي، أو ملف فارغ، إلى إعادة خطأ أداة دون تخزين أي شيء.

* * *

## الإخراج {#output}

| أداة العرض | الشكل |
|--|--|
| نص + رابط مورد | ملخص من سطر واحد و`resource_link` إلى `stackql://policies/<id>`، حيث ينشئ الخادم `<id>` |

<br/>

اقرأ المستند مرة أخرى باستخدام `resources/read` على URI المعاد.  لا تبقى المستندات المخزنة بعد إعادة التشغيل، وعند تجاوز 100 مستند يُحذف أقدمها.

* * *

## التقييد {#gating}

مسموح في جميع أوضاع الخادم.  لا تلمس الأداة أي مورد سحابي ولا تكتب إلا في ذاكرة الخادم، لذا تُصنف كعملية قراءة.  يحتفظ سجل التدقيق باسم المستند ونوع وسائطه وحجمه وملخصه، ولا يحتفظ بمحتواه أبدًا.
