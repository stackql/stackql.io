---
title: describe_method
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - mcp
  - describe_method
  - model context protocol
description: Інструмент MCP, що повертає типізований контракт вхідних і вихідних даних одного методу доступу StackQL із вкладеними схемами, розгорнутими за глибиною або шляхом
image: "/img/stackql-featured-image.png"
---

Повертає типізований контракт вхідних і вихідних даних для одного методу доступу: його вхідні дані, зокрема поля тіла запиту, і поля відповіді для кожного рядка.  Саме звідси агент отримує імена стовпців: кожен рядок має `param_type` зі значенням `input_required` (обов'язковий предикат `WHERE` з точним збігом), `input_optional` або `output` (поле, на яке може посилатися `SELECT` чи `RETURNING`).  Ресурс не має єдиного списку полів, оскільки кожен метод повертає власну форму, тому викликайте цей інструмент для методу, вибраного з [`list_methods`](/mcp/list_methods), перед першим запитом до нього.

Починаючи з `v1.1.959`, результат за замовчуванням неглибокий: вкладені об'єкти й масиви розгортаються на один рівень, з кількістю дочірніх елементів і маркерами усічення там, де схема продовжується, а описи не включаються.  Використовуйте `depth` і `path`, щоб заглибитися у вкладене поле, і `descriptions`, щоб включити описи полів.  Виявлення читає перевірені документи провайдерів і не виконує викликів API провайдерів.  У попередніх випусках інструмент завжди повертав повний розширений контракт.

Див. також:
[[ Огляд MCP ]](/command-line-usage/mcp) [[ `list_methods` ]](/mcp/list_methods) [[ `run_select_query` ]](/mcp/run_select_query)

* * *

## Вхідні дані {#inputs}

| Аргумент | Обов'язковий | Опис |
|--|--|--|
|`provider`|Так|Ім'я провайдера.|
|`service`|Так|Сервіс цього провайдера.|
|`resource`|Так|Ресурс у `provider.service`.|
|`method`|Так|Ім'я методу, яке повертає [`list_methods`](/mcp/list_methods).|
|`depth`|Ні|Кількість рівнів вкладеної схеми, які потрібно розгорнути.  За замовчуванням: `1`, максимум `32`.|
|`path`|Ні|Шлях із крапками до вкладеного поля, яке потрібно розгорнути замість усього контракту, наприклад `data__networkInterfaces.accessConfigs`.  Елементи масивів обходяться неявно.|
|`descriptions`|Ні|`true` включає описи полів.  За замовчуванням: `false`.|
|`param_type`|Ні|Повертати лише поля `input`, `output`, `input_required` або `input_optional`.|
|`include_global`|Ні|`true` включає необов'язкові параметри керування запитами, які документ провайдера оголошує глобально, а не для окремого методу.  За замовчуванням: `false`.|
|`format`|Ні|Формат текстового відображення: `markdown` або `json`.  Якщо аргумент не вказано, сервер використовує власне налаштування відображення.|

<br/>

Відображення обмежено 4096 вузлами схеми; більше відображення завершується помилкою з проханням вказати вужчий `path` або `depth`.  Те саме відображення доступне в SQL через [`DESCRIBE METHOD`](/language-spec/describe) і відношення `stackql_preview.metadata.method_fields`.

<br/>

:::info

Ідентифікатори не можуть містити пробільних символів, крапок з комою чи зворотних скісних рисок; такі вхідні дані відхиляються ще до побудови будь-якої інструкції.  Починаючи з `v1.2.1028`, ім'я провайдера також не може містити лапок, зворотних апострофів, скісних рисок або `..`; таке ім'я відхиляється з повідомленням `forbidden characters in provider`.

:::

* * *

## Вихідні дані {#output}

| Засіб відображення | Форма |
|--|--|
| KV | Один рядок на кожне вхідне та вихідне поле: ім'я, тип, `param_type` (`input_required`, `input_optional` або `output`), `shape` (підмножина JSON Schema з властивостями або елементами, переліками, форматами, іменами полів в API, кількістю дочірніх елементів і маркерами усічення) і, з `descriptions`, опис |

* * *

## Контроль {#gating}

Дозволено в усіх режимах сервера.  Лише читання.

* * *

## Приклад {#example}

Спробуйте цей промпт у будь-якому клієнті MCP, у якому зареєстровано сервер MCP StackQL:

```
Show me everything I need to know to call the insert method  
on Google Compute networks -- required parameters,  
optional parameters, and the request body shape.
```

Ось приклад у Claude Desktop:

<video autoPlay loop muted playsInline style={{maxWidth: '600px', width: '100%', display: 'block', margin: '0 auto', border: 'none', outline: 'none'}}>
  <source src="/img/videos/claude_desktop_mcp_describe_method_web.webm" type="video/webm" />
  <source src="/img/videos/claude_desktop_mcp_describe_method_web.mp4" type="video/mp4" />
</video>
