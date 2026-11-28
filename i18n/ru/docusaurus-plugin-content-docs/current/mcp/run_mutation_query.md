---
title: run_mutation_query
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - mcp
  - run_mutation_query
  - model context protocol
description: MCP-инструмент, который выполняет INSERT, UPDATE, REPLACE или DELETE для провайдера с помощью StackQL
image: "/img/stackql-featured-image.png"
---

Выполняет инструкции `INSERT`, `UPDATE`, `REPLACE` или `DELETE` для провайдера.  **Реальные побочные эффекты** - успешный вызов изменяет состояние в облаке.

Контролируется [режимом сервера](/command-line-usage/mcp#server-modes):

| Режим | `INSERT` / `UPDATE` / `REPLACE` | `DELETE` |
|--|--|--|
|`read_only`|отклонено|отклонено|
|`safe` (по умолчанию)|требуется подтверждение (elicitation)|требуется подтверждение|
|`delete_safe`|разрешено|требуется подтверждение|
|`full_access`|разрешено|разрешено|

<br/>

:::info

Полезная нагрузка из нескольких инструкций контролируется по ее инструкции с наибольшими привилегиями

:::

Если изменение данных требует подтверждения, а клиент не объявил возможность MCP elicitation, вызов отклоняется.

См. также:
[[ Обзор MCP ]](/command-line-usage/mcp) [[ `run_lifecycle_operation` ]](/mcp/run_lifecycle_operation) [[ `describe_method` ]](/mcp/describe_method) [[ INSERT в спецификации языка ]](/language-spec/insert) [[ DELETE в спецификации языка ]](/language-spec/delete)

* * *

## Входные данные {#inputs}

| Аргумент | Обязательный | Описание |
|--|--|--|
|`sql`|Да|Инструкция `INSERT`, `UPDATE`, `REPLACE` или `DELETE`.|
|`source`|Нет|Идентификатор записи Query Library, если SQL получен из [`query_library_get`](/mcp/query_library_get). Только для указания источника; не влияет на выполнение и подтверждения.|
|`format`|Нет|Текстовое отображение: `markdown` или `json`. Если не указан, используется настройка отображения сервера.|

* * *

## Выходные данные {#output}

| Средство отображения | Форма |
|--|--|
| KV | `{messages: [...], timestamp}` - подтверждение отправки, а не тело ответа API; также `rows`, если инструкция возвращает результаты |

<br/>

Начиная с `v1.1.975`, если инструкция возвращает строки, например `INSERT ... RETURNING` или инструкция [нативной IaC](/getting-started/native-iac) с `RETURNING *`, они включаются в результат в поле `rows`.

* * *

## Инструкции нативной IaC {#native-iac-statements}

Если сервер запущен с флагом `--preview '{"unstable":true}'`, этот инструмент выполняет инструкции нативной IaC: `INSERT INTO` и `DELETE FROM stackql_preview.iac.run`, `INSERT INTO stackql_preview.iac.plan` и `UPDATE stackql_preview.iac.recover`.  Как и любые другие изменения данных, они контролируются своим глаголом SQL.  Если на сервере включено [расширение задач](/command-line-usage/mcp#tasks) и клиент объявляет его, одиночная инструкция `INSERT` или `DELETE` для `stackql_preview.iac.run` или `INSERT` для `stackql_preview.iac.plan` после получения подтверждения, если оно требуется, выполняется как задача, состояние которой клиент периодически запрашивает; остальные вызовы синхронны и ограничены параметром `server.request_timeout`.  Каждый вызов инструмента - это отдельный сеанс, поэтому инструкция `SET "$.document_merge" = ...;`, которая нужна развертыванию, должна находиться в том же пакете `sql`.

* * *

## Пример {#example}

Попробуйте этот промпт в любом MCP-клиенте с поддержкой elicitation, в котором зарегистрирован MCP-сервер StackQL:

```
The firewall rule allow-test-old in project my-project  
is no longer needed.  Please remove it.
```

MCP-клиент покажет запрос подтверждения до отправки операции удаления, если только сервер не работает в режиме `full_access`.

В следующем видео показан процесс elicitation, когда MCP-сервер StackQL работает в режиме `safe`, который используется по умолчанию - клиенту предлагается подтвердить инструкцию `DELETE` до отправки каких-либо изменений на стороне облака.  Вы можете воспроизвести это на собственном MCP-сервере StackQL с помощью официального [MCP Inspector](https://github.com/modelcontextprotocol/inspector), запущенного командой `npx @modelcontextprotocol/inspector`:


<video autoPlay loop muted playsInline style={{width: 'calc(100% - 4rem)', display: 'block', margin: '0 auto', border: 'none', outline: 'none'}}>
  <source src="/img/videos/mcp_inspector_run_mutation_query_web.webm" type="video/webm" />
  <source src="/img/videos/mcp_inspector_run_mutation_query_web.mp4" type="video/mp4" />
</video>
