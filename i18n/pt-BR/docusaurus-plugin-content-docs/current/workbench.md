---
title: StackQL Workbench
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - stackql workbench
  - aplicativo de desktop
  - editor de consultas
  - ide sql
  - chat
  - agentes de ia
  - mcp
  - github copilot
description: O StackQL Workbench é um aplicativo de desktop para Windows e macOS com interface de chat, explorador de providers, editor de consultas, Query Library e log de atividades.
image: "/img/workbench/workbench-chat-chart.png"
slug: /workbench
---

O StackQL Workbench é um aplicativo de desktop para Windows e macOS que usa o mecanismo `stackql` instalado na mesma máquina. Ele oferece duas formas de trabalhar com providers: uma interface de chat, em que um modelo escreve e executa instruções do StackQL sob os controles de segurança do mecanismo, e um editor de consultas com um explorador de providers para as instruções que você mesmo escreve. Ambos mostram cada instrução como SQL e a gravam em um log de atividades.

O Workbench é instalado pelos instaladores MSI para Windows e PKG para macOS do StackQL, ao lado do binário `stackql`. O código-fonte está em [stackql/stackql-workbench](https://github.com/stackql/stackql-workbench) no GitHub (licença MIT).

## Instalação {#installing}

O Workbench não tem instalador próprio. Instale o StackQL com o MSI ou o PKG da [página de instalação](/installing-stackql), e o Workbench é instalado junto.

| Plataforma | Instalador | O que o Workbench requer |
|---|---|---|
| Windows x64 e arm64 | `stackql_windows_amd64.msi` ou `stackql_windows_arm64.msi`, que instalam `stackql-workbench.exe` ao lado de `stackql.exe`, com atalhos **StackQL Workbench** no menu Iniciar e na área de trabalho. O pacote do Chocolatey instala o mesmo MSI. | O runtime Microsoft Edge WebView2, que faz parte do Windows 11 e está presente na maioria das máquinas com Windows 10. Quando ele está ausente, o Workbench avisa ao iniciar, com um link para as instruções de instalação da Microsoft. |
| macOS, Apple Silicon e Intel | `stackql_darwin_multiarch.pkg`, que instala `StackQL Workbench.app` em `/Applications` e `stackql` em `/usr/local/bin` | macOS 13 ou posterior. Em um macOS mais antigo, o PKG instala somente o `stackql`. |

Os arquivos ZIP, o Homebrew, o script de instalação do PowerShell e os pacotes para Linux instalam somente o `stackql`. Os instaladores incluem o Workbench a partir do StackQL [v1.1.959](https://github.com/stackql/stackql/releases/tag/v1.1.959). A [v1.2.1028](https://github.com/stackql/stackql/releases/tag/v1.2.1028) inclui o Workbench 0.2.0.

O Workbench usa o mecanismo com o qual foi instalado: `stackql.exe` na mesma pasta no Windows, `/usr/local/bin/stackql` no macOS. Um caminho definido em **Settings** o substitui. Um aplicativo instalado não usa a variável de ambiente `STACKQL_BIN`, e a barra de status informa isso quando ela está definida.

## A janela {#the-window}

O Workbench abre no chat. O menu lateral alterna entre **Chat**, **Explorer**, **Library** e **Activity** e abre **Settings**. A barra de menus (**File**, **Edit**, **View**, **Query**, **Providers**, **Help**) repete essas opções, e **View** define o tema: claro, escuro ou a configuração do sistema.

A barra de status mostra o estado do mecanismo, a versão dele e o endereço do listener do protocolo de comunicação do Postgres em `127.0.0.1`. Clicar no endereço copia uma string de conexão, `postgres://stackql@127.0.0.1:<port>/stackql?sslmode=disable`, que qualquer cliente Postgres na mesma máquina pode usar enquanto o Workbench estiver em execução. Clicar no estado mostra o binário do mecanismo, a pasta de dados dele e um botão **Restart**.

O Workbench acessa o mecanismo por dois canais separados. O explorador e o editor de consultas enviam instruções ao [`stackql srv`](/command-line-usage/srv) pelo protocolo de comunicação do Postgres em `127.0.0.1`. O chat passa pelo [servidor MCP](/command-line-usage/mcp) do mecanismo, `stackql mcp`, via stdio. O próprio Workbench inicia e encerra os dois processos; nenhum deles continua em execução depois que o aplicativo é fechado.

## Chat {#chat}

Faça uma pergunta sobre os seus providers em linguagem natural. O assistente descobre o que os providers expõem, escreve instruções do StackQL e as executa pelas [ferramentas MCP](/mcp) do mecanismo e, em seguida, responde.

![Um turno do chat no StackQL Workbench respondido com um gráfico de barras](/img/workbench/workbench-chat-chart.png)

Além da resposta, um turno pode mostrar:

- **Etapas**: o que o assistente fez no caminho, cada chamada de ferramenta com o seu SQL ou os seus argumentos, o seu número de linhas e a sua duração. A lista fica aberta enquanto o turno é executado e se recolhe quando ele termina. A linha que a encabeça mostra o uso de tokens do turno conforme informado pelo fornecedor do modelo: os tokens de entrada, quantos deles foram lidos do cache de prompts, e os tokens de saída.
- **Conjunto de resultados**: as linhas em que a resposta se baseia, em forma de tabela. Clique em uma coluna para ordenar por ela. Os controles do cartão mostram a instrução, baixam as linhas como CSV ou as abrem na grade de resultados do explorador.
- **Gráficos**: peça um gráfico, uma plotagem ou uma tendência, e o assistente desenha um a partir do resultado: de barras, de linhas, de área, de pizza ou de dispersão. **Chart** e **Table** alternam entre as duas apresentações das mesmas linhas.

![As etapas de um turno do chat abertas, com o SQL que o assistente executou e a tabela de resultados](/img/workbench/workbench-chat-steps.png)

Os chips acima de um turno mostram o backend e o modelo que ele usou, o modo de segurança e, para um agente delegado, as ferramentas que ele recebeu. Uma instrução que falha no caminho até uma resposta não aparece na conversa: o assistente a corrige e continua, e a falha é gravada no log do aplicativo (**Help -> Show Log File**). A tela [Atividade](#activity) lista todas as instruções que o assistente executou, com ou sem falha. Em uma conversa vazia, o Workbench sugere perguntas tiradas de itens da [Query Library](#query-library) para os providers que você instalou.

### Backends de modelo {#model-backends}

O chat precisa de um backend de modelo. O explorador, o editor de consultas, a biblioteca e o log de atividades funcionam sem ele. Na primeira vez que você envia uma mensagem sem um backend definido, as configurações de backend de modelo se abrem (**File -> Model Backend...**).

| Backend | Login | Observações |
|---|---|---|
| GitHub Copilot | O login que a GitHub Copilot CLI já tem nesta máquina. Instale a CLI e execute `copilot login` uma vez. O Workbench nunca vê o login. | As solicitações são descontadas do seu plano do Copilot. **List models** mostra cada modelo com o custo de uma solicitação. A CLI recebe as ferramentas do mecanismo e nada mais: nem shell, nem acesso a arquivos. |
| Gemini | Chave de API | **List models** lê os modelos que a chave pode usar. |
| Anthropic | Chave de API | Como acima. |
| OpenAI-compatible | Chave de API, ou nenhuma para um servidor local | Abrange a OpenAI e os servidores de inferência locais que implementam a Chat Completions API. Defina a URL base do servidor. |

As chaves de API ficam armazenadas no repositório de credenciais do sistema operacional (Gerenciador de Credenciais do Windows, Keychain do macOS), uma por backend, e nunca são gravadas no arquivo de configurações nem exibidas no aplicativo. Com um backend de chave de API, as consultas independentes que o modelo pede em uma mesma etapa são executadas ao mesmo tempo.

O backend GitHub Copilot tem uma configuração experimental, desativada por padrão, que permite que o agente repasse a subagentes as partes de uma solicitação que abrange vários providers, serviços ou recursos. Um subagente recebe as mesmas ferramentas do mecanismo e o mesmo modo de segurança, e nada mais.

![A seção de backend de modelo das configurações do StackQL Workbench](/img/workbench/workbench-settings-model-backend.png)

### Modos de segurança e aprovações {#safety-modes-and-approvals}

O modo de segurança é escolhido ao lado da caixa de mensagem e é passado ao servidor MCP do mecanismo como o seu [modo do servidor](/command-line-usage/mcp#server-modes). O mecanismo classifica cada instrução e aplica o modo; o Workbench não executa um classificador próprio.

| Modo | `SELECT` e metadados | `INSERT`, `UPDATE`, `REPLACE` | `DELETE` | `EXEC` |
|---|---|---|---|---|
| Read only | executada | recusada | recusada | recusada |
| Safe (padrão) | executada | requer aprovação | requer aprovação | requer aprovação |
| Delete safe | executada | executada | requer aprovação | requer aprovação |
| Full access | executada | executada | executada | executada |

Com um backend de chave de API, uma instrução que requer aprovação aparece como um cartão de aprovação na etapa que a propôs, com o SQL exato, e só é executada se você a aprovar. A GitHub Copilot CLI não repassa a solicitação de aprovação do mecanismo; por isso, com esse backend, uma instrução que requer aprovação é recusada pelo mecanismo em vez de gerar uma solicitação de aprovação. As instruções que não requerem aprovação continuam sendo executadas.

## Explorador e editor de consultas {#explorer-and-query-editor}

A tela **Explorer** reúne a árvore de providers, o editor de consultas e a grade de resultados.

![O explorador do StackQL Workbench com o provider github expandido, uma consulta no editor e os resultados dela](/img/workbench/workbench-explorer.png)

A árvore lista os providers instalados e, abaixo de cada um, os seus serviços, recursos, campos e métodos. Um método mostra o seu verbo SQL (`SELECT`, `INSERT`, `UPDATE`, `DELETE`, `EXEC`) e as suas entradas em **Inputs**, com as obrigatórias marcadas, e as saídas em **Outputs**. A árvore é lida do mecanismo com instruções `SHOW` e `DESCRIBE` à medida que você a abre. Um provider com uma versão mais nova no registro traz o marcador **UPDATE**. No explorador, você também pode:

- adicionar um provider do registro (**Providers -> Add from Registry...**) ou atualizar um provider pelo menu de contexto dele
- ir para um recurso pelo nome com **Go to Resource** (Ctrl+P) ou filtrar a árvore
- gerar uma instrução pelo menu de contexto de um recurso (**Generate SELECT**) ou de um método (**Generate SELECT statement**, **Generate INSERT statement** e assim por diante). Ela se abre em uma nova aba do editor como um template, com `<name>` onde é preciso um valor, e não é executada
- executar `DESCRIBE EXTENDED` em um recurso, inserir um nome de campo no editor ou copiar um nome qualificado

O editor tem abas, realce de sintaxe SQL e preenchimento automático de nomes de providers, serviços, recursos e campos a partir do que o explorador já carregou. **Run** (Ctrl+Enter) executa as instruções do editor uma de cada vez; Ctrl+Shift+Enter executa a seleção ou a instrução sob o cursor. O histórico de instruções lista o que você executou, da mais recente para a mais antiga, e abre uma instrução em uma nova aba. **Copy as CLI** copia um comando `stackql exec` para a instrução, para o PowerShell no Windows e para um shell POSIX no macOS.

Na grade de resultados, clique em uma coluna para ordenar por ela. Os valores JSON aninhados se abrem em um visualizador de células com formatação legível e cópia. Um resultado pode ser exportado como CSV ou JSON, ou copiado como uma tabela Markdown. **Messages** mostra os avisos do mecanismo para a instrução, que é onde aparece o motivo informado por um provider para um resultado vazio. O mecanismo não consegue cancelar uma instrução em execução; por isso, uma consulta longa oferece **Stop waiting**, e a instrução ainda pode ser concluída no mecanismo.

## Query Library {#query-library}

A tela **Library** lista os itens da [Query Library do StackQL](pathname:///docs/query-library/), agrupados por caso de uso, com busca e uma opção para mostrar apenas os itens cujos providers estão instalados. Um item mostra a sua descrição, os seus providers, os valores a preencher e a sua consulta e variações. **Open in editor** abre a instrução em uma nova aba do editor, com `{{name}}` onde vai um valor. Nada é preenchido nem executado.

![A Query Library no StackQL Workbench com um item aberto](/img/workbench/workbench-library.png)

A biblioteca é baixada do repositório da Query Library e armazenada em cache; quando o repositório não pode ser acessado, a cópia em cache é exibida e marcada como tal.

## Atividade {#activity}

A tela **Activity** lista cada instrução executada no editor e cada chamada de ferramenta feita pelo assistente, das mais recentes para as mais antigas, com o horário, quem a executou (**You** ou **Agent**), o modo de segurança, a instrução, a duração, o número de linhas e o resultado (executada, com falha, recusada, aprovada, rejeitada ou com a espera interrompida). A lista pode ser filtrada por quem executou a instrução e por resultado, e a lista exibida pode ser salva como JSONL.

![O log de atividades do StackQL Workbench](/img/workbench/workbench-activity.png)

Os registros do assistente vêm do [log de auditoria](/command-line-usage/mcp#audit-log) do MCP do mecanismo; por isso, o resultado é a decisão do próprio mecanismo. O log de auditoria não registra o número de linhas; por isso, as linhas do agente ficam sem esse valor.

## Credenciais {#credentials}

As credenciais dos providers são as variáveis de ambiente que o mecanismo lê, como no comando `stackql`. Consulte a documentação de cada provider para saber de quais variáveis ele precisa. O Workbench mostra quais variáveis estão definidas e nunca mostra os valores delas.

- **Windows**: o mecanismo recebe as variáveis da sua conta de usuário e da máquina. Uma variável definida com o Workbench aberto, com `setx` ou nas configurações do sistema, passa a ser usada depois de **Providers -> Reload Credentials**, que reinicia o mecanismo. Não é preciso fechar o Workbench.
- **macOS**: um aplicativo iniciado pelo Finder ou pelo Dock não vê as variáveis exportadas em um perfil do shell; por isso, use um arquivo de credenciais.

O arquivo de credenciais é definido em **Settings -> Credentials file** e passado ao mecanismo com [`--env.file`](/command-line-usage/global-flags). Um arquivo dotenv aceita um `KEY=VALUE` por linha; por isso, um valor que ocupa várias linhas, como uma chave de conta de serviço do Google, interrompe o mecanismo na inicialização com `expected KEY=VALUE on line N`. Coloque esse valor em uma única linha ou use um arquivo `.json`, `.yaml` ou `.toml` com um mapeamento simples de nomes para valores. Salvar a configuração reinicia o mecanismo.

## Configurações {#settings}

**Settings** (Ctrl+,) tem duas seções. Todo caminho pode ser digitado ou escolhido com **Browse**.

- **Engine**: o local do `stackql`, a pasta de dados do mecanismo e o arquivo de credenciais. A pasta de dados é onde o mecanismo guarda os providers que baixou. Por padrão, ela é `.stackql` na sua pasta pessoal, que o comando `stackql` também usa; assim, um provider baixado em um fica disponível no outro. Salvar as configurações do mecanismo reinicia o mecanismo.
- **Model backend**: consulte [Backends de modelo](#model-backends).

O Workbench não grava nada na pasta em que está instalado. Ele guarda o seu estado por usuário:

| O quê | Windows | macOS |
|---|---|---|
| Configurações, histórico de instruções, o log de auditoria do agente e o log do aplicativo | `%APPDATA%\io.stackql.workbench` | `~/Library/Application Support/io.stackql.workbench` |
| Ícones de providers e Query Library em cache | `%LOCALAPPDATA%\io.stackql.workbench` | `~/Library/Caches/io.stackql.workbench` |
| Providers baixados pelo mecanismo | `%USERPROFILE%\.stackql` | `~/.stackql` |

## Atalhos de teclado {#keyboard-shortcuts}

No macOS, use Cmd no lugar de Ctrl.

| Atalho | Ação |
|---|---|
| Ctrl+N | Novo chat |
| Ctrl+1, Ctrl+2, Ctrl+3, Ctrl+4 | Chat, Explorer, Activity, Library |
| Ctrl+P | Ir para um recurso |
| Ctrl+B | Mostrar ou ocultar o menu lateral |
| Ctrl+T | Nova aba do editor |
| Ctrl+Enter | Executar |
| Ctrl+Shift+Enter | Executar a seleção ou a instrução atual |
| Ctrl+, | Settings |

Issues e solicitações de funcionalidades devem ser abertas em [stackql/stackql-workbench](https://github.com/stackql/stackql-workbench/issues), que também pode ser acessado por **Help -> Report an Issue**.
