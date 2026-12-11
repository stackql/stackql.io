---
title: StackQL Workbench
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - stackql workbench
  - aplicación de escritorio
  - editor de consultas
  - ide sql
  - chat
  - agentes de IA
  - mcp
  - github copilot
description: StackQL Workbench es una aplicación de escritorio para Windows y macOS con interfaz de chat, explorador de providers, editor de consultas, Query Library y log de actividad.
image: "/img/workbench/workbench-chat-chart.png"
slug: /workbench
---

StackQL Workbench es una aplicación de escritorio para Windows y macOS que usa el motor `stackql` instalado en el mismo equipo. Ofrece dos formas de trabajar con los providers: una interfaz de chat, en la que un modelo escribe y ejecuta instrucciones de StackQL bajo los controles de seguridad del motor, y un editor de consultas con un explorador de providers para las instrucciones que escribe usted mismo. Ambas muestran cada instrucción como SQL y la registran en un log de actividad.

Los instaladores MSI de Windows y PKG de macOS de StackQL instalan Workbench junto al binario `stackql`. El código fuente está en [stackql/stackql-workbench](https://github.com/stackql/stackql-workbench) en GitHub (licencia MIT).

## Instalación {#installing}

Workbench no tiene instalador propio. Instale StackQL con el MSI o el PKG desde la [página de instalación](/installing-stackql) y Workbench se instala con él.

| Plataforma | Instalador | Qué necesita Workbench |
|---|---|---|
| Windows x64 y arm64 | `stackql_windows_amd64.msi` o `stackql_windows_arm64.msi`, que instalan `stackql-workbench.exe` junto a `stackql.exe`, con accesos directos **StackQL Workbench** en el menú Inicio y en el escritorio. El paquete de Chocolatey instala el mismo MSI. | El runtime de Microsoft Edge WebView2, que forma parte de Windows 11 y está presente en la mayoría de los equipos con Windows 10. Si falta, Workbench lo indica al iniciarse, con un enlace a las instrucciones de instalación de Microsoft. |
| macOS, Apple Silicon e Intel | `stackql_darwin_multiarch.pkg`, que instala `StackQL Workbench.app` en `/Applications` y `stackql` en `/usr/local/bin` | macOS 13 o posterior. En una versión anterior de macOS, el PKG solo instala `stackql`. |

Los archivos ZIP, Homebrew, el script de instalación de PowerShell y los paquetes de Linux solo instalan `stackql`. Los instaladores incluyen Workbench a partir de StackQL [v1.1.959](https://github.com/stackql/stackql/releases/tag/v1.1.959). La versión [v1.2.1028](https://github.com/stackql/stackql/releases/tag/v1.2.1028) incluye Workbench 0.2.0.

Workbench usa el motor con el que se instaló: `stackql.exe` en la misma carpeta en Windows, `/usr/local/bin/stackql` en macOS. Una ruta establecida en **Settings** lo reemplaza. Una aplicación instalada no usa la variable de entorno `STACKQL_BIN`, y la barra de estado lo indica cuando está definida.

## La ventana {#the-window}

Workbench se abre en el chat. El menú lateral permite cambiar entre **Chat**, **Explorer**, **Library** y **Activity**, y abrir **Settings**. La barra de menús (**File**, **Edit**, **View**, **Query**, **Providers**, **Help**) repite esas opciones, y **View** establece el tema: claro, oscuro o el de la configuración del sistema.

La barra de estado muestra el estado del motor, su versión y la dirección de su listener del protocolo de red de Postgres en `127.0.0.1`. Al hacer clic en la dirección se copia una cadena de conexión, `postgres://stackql@127.0.0.1:<port>/stackql?sslmode=disable`, que cualquier cliente de Postgres del mismo equipo puede usar mientras Workbench está en ejecución. Al hacer clic en el estado se muestran el binario del motor, su carpeta de datos y un botón **Restart**.

Workbench se comunica con el motor por dos canales independientes. El explorador y el editor de consultas envían instrucciones a [`stackql srv`](/command-line-usage/srv) mediante el protocolo de red de Postgres en `127.0.0.1`. El chat pasa por el [servidor MCP](/command-line-usage/mcp) del motor, `stackql mcp`, mediante stdio. Workbench inicia y detiene ambos procesos por sí mismo; ninguno de los dos sigue en ejecución cuando se cierra la aplicación.

## Chat {#chat}

Haga una pregunta sobre sus providers en lenguaje natural. El asistente descubre lo que exponen los providers, escribe instrucciones de StackQL y las ejecuta mediante las [herramientas MCP](/mcp) del motor, y después responde.

![Un turno de chat en StackQL Workbench respondido con un gráfico de barras](/img/workbench/workbench-chat-chart.png)

Además de su respuesta, un turno puede mostrar:

- **Pasos**: lo que hizo el asistente por el camino, cada llamada a una herramienta con su SQL o sus argumentos, su número de filas y su duración. La lista está abierta mientras se ejecuta el turno y se pliega cuando termina. La línea que la encabeza muestra el uso de tokens del turno según lo informó el proveedor del modelo: los tokens de entrada, cuántos de ellos se leyeron de la caché de prompts y los tokens de salida.
- **Conjunto de resultados**: las filas en las que se basa la respuesta, como tabla. Haga clic en una columna para ordenar por ella. Los controles de la tarjeta muestran la instrucción, descargan las filas como CSV o las abren en la cuadrícula de resultados del explorador.
- **Gráficos**: pida un gráfico, una representación gráfica o una tendencia y el asistente dibuja uno a partir del resultado: de barras, de líneas, de áreas, circular o de dispersión. **Chart** y **Table** alternan entre las dos vistas de las mismas filas.

![Los pasos de un turno de chat desplegados, con el SQL que ejecutó el asistente y la tabla de resultados](/img/workbench/workbench-chat-steps.png)

Los chips situados sobre un turno muestran el backend y el modelo que usó, el modo de seguridad y, para un agente delegado, las herramientas que se le asignaron. Una instrucción que falla de camino a una respuesta no aparece en la conversación: el asistente la corrige y continúa, y el fallo se escribe en el log de la aplicación (**Help -> Show Log File**). La vista [Actividad](#activity) enumera cada instrucción que ejecutó el asistente, haya fallado o no. En una conversación vacía, Workbench sugiere preguntas tomadas de entradas de la [Query Library](#query-library) para los providers que tiene instalados.

### Backends de modelo {#model-backends}

El chat necesita un backend de modelo. El explorador, el editor de consultas, la biblioteca y el log de actividad funcionan sin él. La primera vez que envía un mensaje sin un backend configurado, se abre la configuración del backend de modelo (**File -> Model Backend...**).

| Backend | Inicio de sesión | Notas |
|---|---|---|
| GitHub Copilot | El inicio de sesión que ya tiene la GitHub Copilot CLI en este equipo. Instale la CLI y ejecute `copilot login` una vez. Workbench nunca ve el inicio de sesión. | Las solicitudes se descuentan de su plan de Copilot. **List models** muestra cada modelo con lo que cuesta una solicitud. La CLI recibe las herramientas del motor y nada más: ni shell ni acceso a archivos. |
| Gemini | Clave de API | **List models** lee los modelos que puede usar la clave. |
| Anthropic | Clave de API | Igual que el anterior. |
| OpenAI-compatible | Clave de API, o ninguna para un servidor local | Abarca OpenAI y los servidores de inferencia locales que implementan la Chat Completions API. Establezca la URL base del servidor. |

Las claves de API se guardan en el almacén de credenciales del sistema operativo (el Administrador de credenciales de Windows, el llavero de macOS), una por backend, y nunca se escriben en el archivo de configuración ni se muestran en la aplicación. Con un backend de clave de API, las consultas independientes que el modelo solicita en un mismo paso se ejecutan a la vez.

El backend de GitHub Copilot tiene una opción experimental, deshabilitada de forma predeterminada, que permite al agente delegar en subagentes las partes de una solicitud que abarca varios providers, servicios o recursos. Un subagente recibe las mismas herramientas del motor y el mismo modo de seguridad, y nada más.

![La sección del backend de modelo en la configuración de StackQL Workbench](/img/workbench/workbench-settings-model-backend.png)

### Modos de seguridad y aprobaciones {#safety-modes-and-approvals}

El modo de seguridad se elige junto al cuadro de mensaje y se pasa al servidor MCP del motor como su [modo del servidor](/command-line-usage/mcp#server-modes). El motor clasifica cada instrucción y aplica el modo; Workbench no ejecuta ningún clasificador propio.

| Modo | `SELECT` y metadatos | `INSERT`, `UPDATE`, `REPLACE` | `DELETE` | `EXEC` |
|---|---|---|---|---|
| Read only | se ejecuta | se rechaza | se rechaza | se rechaza |
| Safe (valor predeterminado) | se ejecuta | requiere aprobación | requiere aprobación | requiere aprobación |
| Delete safe | se ejecuta | se ejecuta | requiere aprobación | requiere aprobación |
| Full access | se ejecuta | se ejecuta | se ejecuta | se ejecuta |

Con un backend de clave de API, una instrucción que requiere aprobación aparece como una tarjeta de aprobación en el paso que la propuso, con el SQL exacto, y solo se ejecuta si usted la aprueba. La GitHub Copilot CLI no transmite la solicitud de aprobación del motor, por lo que con ese backend el motor rechaza una instrucción que requiere aprobación en lugar de preguntar por ella. Las instrucciones que no requieren aprobación se siguen ejecutando.

## Explorador y editor de consultas {#explorer-and-query-editor}

La vista **Explorer** contiene el árbol de providers, el editor de consultas y la cuadrícula de resultados.

![El explorador de StackQL Workbench con el provider github expandido, una consulta en el editor y sus resultados](/img/workbench/workbench-explorer.png)

El árbol enumera los providers instalados y, bajo cada uno, sus servicios, recursos, campos y métodos. Un método muestra su verbo SQL (`SELECT`, `INSERT`, `UPDATE`, `DELETE`, `EXEC`) y sus **Inputs**, con las entradas obligatorias marcadas, y sus **Outputs**. El árbol se lee del motor con instrucciones `SHOW` y `DESCRIBE` a medida que lo expande. Un provider con una versión más reciente en el registro lleva un marcador **UPDATE**. Desde el explorador también puede:

- agregar un provider desde el registro (**Providers -> Add from Registry...**) o actualizar uno desde su menú contextual
- ir a un recurso por su nombre con **Go to Resource** (Ctrl+P) o filtrar el árbol
- generar una instrucción desde el menú contextual de un recurso (**Generate SELECT**) o de un método (**Generate SELECT statement**, **Generate INSERT statement**, etc.). Se abre en una nueva pestaña del editor como plantilla, con `<name>` donde se necesita un valor, y no se ejecuta
- ejecutar `DESCRIBE EXTENDED` sobre un recurso, insertar un nombre de campo en el editor o copiar un nombre completo

El editor tiene pestañas, resaltado de sintaxis SQL y autocompletado de nombres de providers, servicios, recursos y campos a partir de lo que ha cargado el explorador. **Run** (Ctrl+Enter) ejecuta las instrucciones del editor de una en una; Ctrl+Shift+Enter ejecuta la selección o la instrucción en la que está el cursor. El historial de instrucciones enumera lo que ha ejecutado, de la más reciente a la más antigua, y abre una instrucción en una nueva pestaña. **Copy as CLI** copia un comando `stackql exec` para la instrucción, para PowerShell en Windows y para un shell POSIX en macOS.

En la cuadrícula de resultados, haga clic en una columna para ordenar por ella. Los valores JSON anidados se abren en un visor de celdas con formato legible y opción de copiar. Un resultado se puede exportar como CSV o JSON, o copiar como tabla de Markdown. **Messages** muestra los avisos del motor para la instrucción, que es donde aparece el motivo que da un provider para un resultado vacío. El motor no puede cancelar una instrucción en ejecución, por lo que una consulta larga ofrece **Stop waiting**, y la instrucción puede completarse igualmente en el motor.

## Query Library {#query-library}

La vista **Library** enumera las entradas de la [Query Library de StackQL](pathname:///docs/query-library/), agrupadas por caso de uso, con búsqueda y una opción para mostrar solo las entradas cuyos providers están instalados. Una entrada muestra su descripción, sus providers, los valores que hay que rellenar y su consulta y sus variantes. **Open in editor** abre la instrucción en una nueva pestaña del editor, con `{{name}}` donde va un valor. No se rellena ni se ejecuta nada.

![La Query Library en StackQL Workbench con una entrada abierta](/img/workbench/workbench-library.png)

La biblioteca se obtiene del repositorio de la Query Library y se almacena en caché; cuando no se puede acceder a él, se muestra la copia en caché, marcada como tal.

## Actividad {#activity}

La vista **Activity** enumera cada instrucción ejecutada desde el editor y cada llamada a una herramienta que hizo el asistente, de la más reciente a la más antigua, con la hora, quién la ejecutó (**You** o **Agent**), el modo de seguridad, la instrucción, la duración, el número de filas y el resultado (se ejecutó, falló, se rechazó, se aprobó, se denegó o se dejó de esperar). Se puede filtrar por quién ejecutó una instrucción y por resultado, y la lista mostrada se puede guardar como JSONL.

![El log de actividad de StackQL Workbench](/img/workbench/workbench-activity.png)

Las entradas del asistente proceden del [log de auditoría](/command-line-usage/mcp#audit-log) de MCP del motor, por lo que el resultado es la decisión del propio motor. El log de auditoría no incluye el número de filas, por lo que las filas del agente no lo muestran.

## Credenciales {#credentials}

Las credenciales de los providers son las variables de entorno que lee el motor, igual que para el comando `stackql`. Consulte la documentación de cada provider para conocer las variables que necesita. Workbench muestra qué variables están definidas y nunca muestra sus valores.

- **Windows**: el motor recibe las variables de su cuenta de usuario y las del equipo. Una variable definida mientras Workbench está abierto, con `setx` o en la configuración del sistema, se usa después de **Providers -> Reload Credentials**, que reinicia el motor. No es necesario cerrar Workbench.
- **macOS**: una aplicación iniciada desde el Finder o el Dock no ve las variables exportadas en un perfil del shell, así que use un archivo de credenciales.

Un archivo de credenciales se establece en **Settings -> Credentials file** y se pasa al motor con [`--env.file`](/command-line-usage/global-flags). Un archivo dotenv admite un `KEY=VALUE` por línea, por lo que un valor que ocupa varias líneas, como una clave de cuenta de servicio de Google, detiene el motor al iniciarse con `expected KEY=VALUE on line N`. Escriba ese valor en una sola línea o use un archivo `.json`, `.yaml` o `.toml` que contenga una asignación plana de nombres a valores. Al guardar la opción se reinicia el motor.

## Configuración {#settings}

**Settings** (Ctrl+,) tiene dos secciones. Cada ruta se puede escribir o elegir con **Browse**.

- **Engine**: la ubicación de `stackql`, la carpeta de datos del motor y el archivo de credenciales. La carpeta de datos es donde el motor guarda los providers que ha descargado. De forma predeterminada es `.stackql` en su carpeta personal, que también usa el comando `stackql`, por lo que un provider descargado en uno está disponible en el otro. Al guardar la configuración del motor se reinicia el motor.
- **Model backend**: consulte [Backends de modelo](#model-backends).

Workbench no escribe nada en la carpeta en la que está instalado. Guarda su estado por usuario:

| Qué | Windows | macOS |
|---|---|---|
| Configuración, historial de instrucciones, log de auditoría del agente y log de la aplicación | `%APPDATA%\io.stackql.workbench` | `~/Library/Application Support/io.stackql.workbench` |
| Iconos de providers y Query Library en caché | `%LOCALAPPDATA%\io.stackql.workbench` | `~/Library/Caches/io.stackql.workbench` |
| Providers descargados por el motor | `%USERPROFILE%\.stackql` | `~/.stackql` |

## Atajos de teclado {#keyboard-shortcuts}

En macOS, use Cmd en lugar de Ctrl.

| Atajo | Acción |
|---|---|
| Ctrl+N | Nuevo chat |
| Ctrl+1, Ctrl+2, Ctrl+3, Ctrl+4 | Chat, Explorer, Activity, Library |
| Ctrl+P | Ir a un recurso |
| Ctrl+B | Mostrar u ocultar el menú lateral |
| Ctrl+T | Nueva pestaña del editor |
| Ctrl+Enter | Ejecutar |
| Ctrl+Shift+Enter | Ejecutar la selección o la instrucción actual |
| Ctrl+, | Settings |

Los issues y las solicitudes de funcionalidades se abren en [stackql/stackql-workbench](https://github.com/stackql/stackql-workbench/issues), al que también se puede acceder desde **Help -> Report an Issue**.
