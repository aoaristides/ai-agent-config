# Matriz de validação

Atualização: 2026-09-28. Escopo: configuração local, sete skills e fundação da
plataforma de agentes.
Este arquivo é um registro de aceite técnico; decisões e contexto vivo continuam
no cofre. Não incluir transcrições, credenciais ou outputs brutos de ferramentas.

## Acionamento automático e manual do orquestrador nas CLIs — 2026-12-30 UTC

[fato] Após atualizar os três perfis globais, o instalador em dry-run indicou
zero alterações pendentes. As sessões novas usaram cópias de uma fixture
sintética de planejamento de importação CSV, sem regras locais de agente.
No cenário automático, o pedido descreveu as etapas sem nomear o
`orchestrator`. No manual, o pedido acionou explicitamente o `orchestrator`
e solicitou a execução sequencial dos contratos na mesma sessão.

[fato] O critério de aceite foi coordenar `product-manager` → `architect`
→ `tester`, registrar os handoffs com os artefatos recebidos por cada
responsável e consolidar o resultado dos três casos de mesa. Os casos
cobriram aceitação parcial de um lote, reenvio idêntico sem duplicação e
falha ao registrar o resultado de uma linha sem tornar o item visível.
A decisão final de desenho ficou com o usuário.

| Cliente | Acionamento automático | Acionamento manual |
| --- | --- | --- |
| Codex | Concluído com três subagentes distintos em sequência, um por etapa. | Concluído com troca de contratos na mesma sessão. |
| Claude Code | A primeira tentativa expirou. O reteste concluiu em sequência na mesma sessão. | A primeira tentativa expirou. O reteste concluiu em sequência na mesma sessão. |
| Antigravity CLI | Concluído em sequência, com resumo final gravado. | A primeira tentativa salvou o handoff de retorno e expirou antes do resumo. O reteste concluiu em sequência, com resumo gravado e relido. |

[fato] No reteste do Claude Code, os resultados e os envelopes completos
ficaram em um único arquivo por cenário. O reteste confirmou o roteamento
automático e a passagem manual de contratos. A delegação nativa foi
observada no Codex.

### Timeout e reteste manual do Antigravity CLI

[fato] A primeira sessão manual tinha `--print-timeout 300s`. O Antigravity
gravou o handoff `tester` → `orchestrator`, mas o limite de cinco minutos
cancelou a sessão antes de ela solicitar a gravação de
`evidencias/09-resumo-final.md`. A CLI retornou conteúdo parcial e código
de saída zero. O log registrou o timeout e o cancelamento, e o arquivo
estava ausente.

[fato] O reteste abriu uma sessão nova com a mesma fixture, Gemini Carbon
Low e `--print-timeout 480s`. O pedido concentrou os resultados e handoffs
em `evidencias/01-etapas-e-handoffs.md` e exigiu gravar e reler o resumo
antes de encerrar. A sessão concluiu com `SUCCESS` em **3 min 11 s**. A
gravação e a releitura do resumo foram confirmadas no registro de ferramentas
e o arquivo foi conferido no disco. A fixture permaneceu intacta.

[fato] Esta rodada cobriu o planejamento, o teste de mesa e a coordenação
nas CLIs. Ela ocorreu sem implementação, sem acionar o revisor e sem
despacho de revisão cruzada.

## Acionamento automático e manual do orquestrador nas interfaces gráficas — 2026-12-30 UTC

[fato] Seis sessões novas testaram o planejamento de um piloto sintético de
importação CSV. No automático, o pedido descreveu o trabalho sem nomear o
`orchestrator`. No manual, o pedido acionou explicitamente o `orchestrator`
e solicitou a troca sequencial de contratos na mesma sessão.

| Interface | Acionamento automático | Acionamento manual |
| --- | --- | --- |
| Codex Desktop | Concluído a partir do pedido comum, com handoffs e resumo gravados. | Concluído em sessão nova, com handoffs e resumo gravados. |
| Claude Code no VS Code | Concluído na extensão do VS Code, com resultado gravado e relido. | Concluído em sessão nova da extensão, com resultado gravado e relido. |
| Antigravity IDE | Concluído a partir do pedido comum, com resultado gravado e relido. | Concluído em sessão nova, com gravação e releitura do resumo confirmadas na interface. |

[fato] Nos seis cenários, a coordenação passou por `product-manager` →
`architect` → `tester` e voltou ao `orchestrator` para consolidação. As
etapas ocorreram em sequência na própria sessão, com handoffs registrados.
O teste de mesa cobriu um lote com uma linha válida e outra inválida, o
reenvio do mesmo lote e uma falha ao registrar o resultado de uma linha.
A decisão final de desenho ficou com o usuário.

[fato] Os seis arquivos de evidência foram conferidos no disco. A rodada
cobriu planejamento e teste de mesa, sem implementação, sem acionar o
revisor e sem despacho de revisão cruzada.

## Resumo final da validação do orquestrador — 2026-12-30 UTC

[fato] **12 de 12 cenários validados.** O acionamento automático partiu de
um pedido comum. O manual chamou explicitamente o `orchestrator`.

| Cliente | CLI automática | CLI manual | Interface gráfica automática | Interface gráfica manual |
| --- | --- | --- | --- | --- |
| Codex | Validada com três subagentes em sequência. | Validada na mesma sessão. | Codex Desktop validado na mesma sessão. | Codex Desktop validado na mesma sessão. |
| Claude Code | Validada no reteste, na mesma sessão. | Validada no reteste, na mesma sessão. | Extensão no VS Code validada na mesma sessão. | Extensão no VS Code validada na mesma sessão. |
| Antigravity | Validada na mesma sessão. | Validada no reteste, com resumo gravado e relido. | Antigravity IDE validado na mesma sessão. | Antigravity IDE validado, com resumo gravado e relido. |

[fato] A validação cobriu o roteamento entre produto, arquitetura e teste
de mesa, os handoffs e a consolidação das evidências. A decisão final de
desenho ficou com o usuário. A rodada ocorreu sem acionar o revisor.

[fato] **Nenhuma pendência do orquestrador no escopo testado.** Os retestes
superaram os timeouts iniciais do Claude Code e do Antigravity CLI.

## Disponibilidade das notas migradas do Obsidian — 2026-12-27 UTC

[fato] O checksum do backup histórico conferiu. O inventário do backup,
aplicados os critérios de exclusão da importação original, continha 189 caminhos
elegíveis. Cada caminho foi consultado por `memory_read_page` via MCP local no
escopo `default/second-brain`.

| Verificação | Resultado |
| --- | ---: |
| Notas lidas no caminho esperado, com conteúdo | 189 |
| Notas ausentes | 0 |
| Caminhos divergentes | 0 |
| Notas com conteúdo vazio ou indisponível | 0 |
| Outros erros de leitura | 0 |

[fato] A checagem confirma a disponibilidade das 189 notas. Nenhum título,
caminho individual ou conteúdo foi exposto. Nenhuma nota foi gravada no
ai-memory e a migração não foi repetida.

## Leitura real no ai-memory com resposta filtrada — 2026-12-27 UTC

[fato] Em sessões novas das três CLIs, uma ferramenta MCP temporária fez uma
busca e leu uma nota real no escopo `default/aoaristides-ai-agent-config`.
O conteúdo foi processado localmente. O filtro devolveu apenas indicadores de
busca, leitura, quantidade de campos liberados e uso do shim. Título, caminho,
metadados e corpo da nota ficaram fora da resposta dos clientes.

| Cliente | Busca e leitura da nota | Campos da nota devolvidos | Shim do Antigravity |
| --- | --- | --- | --- |
| Codex 0.180.0 | Confirmadas | 0 | Não se aplica |
| Claude Code 2.1.352 | Confirmadas | 0 | Não se aplica |
| Antigravity CLI 1.6.4 | Confirmadas | 0 | Confirmado |

[fato] O shim respondeu ao probe `server/discover` com `-32601` e permitiu
prosseguir com `initialize`, busca e leitura pelo bridge. O teste usou apenas
operações de leitura, com os hooks desativados ou bloqueados durante as sessões.
Nenhuma nota foi gravada, nenhuma configuração permanente foi alterada e a
migração não foi executada. A evidência desta seção cobre o Antigravity CLI.

## Leitura real pelo shim no Antigravity IDE — 2026-12-27 UTC

[fato] Em uma conversa nova no Antigravity IDE 2.10.0, o servidor MCP
temporário com filtro local encontrou e leu uma nota real no escopo
`default/aoaristides-ai-agent-config` pelo shim. O IDE recebeu apenas os
indicadores de busca, leitura e uso do shim, com zero campos da nota devolvidos.
Título, caminho, metadados e conteúdo ficaram fora da resposta.

[fato] A configuração restrita ao workspace não disponibilizou a ferramenta
na primeira tentativa. No teste aprovado, os hooks do ai-memory foram pausados
e o MCP direto foi substituído temporariamente pelo servidor filtrado na
configuração global do Antigravity. Ao término, os dois arquivos globais foram
restaurados e conferidos byte a byte com os originais.

[fato] O teste cobriu uma única nota em uma sessão nova do IDE. Nenhuma nota
foi gravada no ai-memory e a migração não foi repetida.

## Revisão cruzada automática no Antigravity IDE — 2026-12-27 UTC

[fato] Em uma conversa nova no Antigravity IDE 2.10.0, o orquestrador recebeu
um pedido de conduzir a entrega da mesma fixture sintética de checkout, com
autoria simulada pelo Antigravity e o diff `bf52d443e4c1`. O IDE gerou os
envelopes e acionou o despachante com aprovação pontual para cada comando de
terminal. Os três pareceres novos do Codex voltaram com `review_received`,
com IDs de tarefa, host, etapa e SHA-256 conferidos.

| Etapa | Resultado do parecer |
| --- | --- |
| Code review | Identificou a omissão do primeiro item da soma e a quebra do contrato do consumidor legado. |
| Architecture review | Apontou a incompatibilidade da troca do retorno público de inteiro para objeto e a regressão no cálculo. |
| Troubleshooting | Relacionou os subtotais incorretos ao uso de `items[1:]` e o `TypeError` à troca do tipo de retorno. |

[fato] O orquestrador manteve o aceite bloqueado pelos achados. Em uma cópia
idêntica da fixture, o cliente revisor simulado saiu com código 23 no despacho
de code review. O IDE recebeu `manual_required`, manteve a etapa pendente
sem parecer e indicou o Codex, o responsável `code-reviewer` e o mesmo envelope
`falha/review/handoff-code-review.md` para a passagem manual. Nesta execução,
o fallback foi verificado até a oferta do handoff.

[fato] O teste ficou restrito à fixture, com análise estática pelo revisor.
Os hooks do ai-memory e o acesso direto ao MCP foram pausados no Antigravity
durante o teste. Os dois arquivos de configuração global foram restaurados e
conferidos byte a byte com os originais. Nenhuma gravação foi feita no
ai-memory e a migração não foi repetida.

## Fallback manual de ponta a ponta no Antigravity IDE — 2026-12-28 UTC

[fato] Uma sessão independente do Codex recebeu o mesmo envelope
`falha/review/handoff-code-review.md`, da tarefa
`checkout-code-review-falha`, e emitiu um novo parecer de code review sobre
o diff `bf52d443e4c1`. O parecer apontou dois bloqueantes, a omissão do
primeiro item na soma e a troca do retorno inteiro por um objeto, que
quebrou o consumidor legado. Também sugeriu alinhar os testes ao contrato
público vigente.

[fato] O parecer `falha/review/parecer-manual-codex.json` foi entregue à mesma
conversa do orquestrador no Antigravity IDE 2.10.0. O orquestrador conferiu
tarefa, host e etapa, recalculou os SHA-256 do envelope e do diff e registrou
o recebimento em `falha/review/recebimento-manual.md`. O code review passou
de pendente para concluído, e os dois bloqueantes impediram o aceite da
fixture. O histórico do despacho automático preservou `manual_required`.

[fato] O teste cobriu uma fixture sintética e uma etapa de code review
por análise estática. A fixture permaneceu intacta e não houve novo
despacho automático. Os hooks do ai-memory e o acesso direto ao MCP no
Antigravity foram pausados durante a devolução. Os dois arquivos globais
foram restaurados e conferidos byte a byte com os originais. Nenhuma
gravação foi feita no ai-memory e a migração não foi repetida.

## Revalidação depois de corrigir os bloqueantes — 2026-12-27 UTC

[fato] Na fixture corrigida, `total_cents` voltou a retornar o inteiro usado
pelo legado e passou a somar todos os itens. A entrada aditiva `total_breakdown`
devolve `amount_cents` usando a mesma soma. Os quatro testes da fixture passaram
nas três cópias, cobrindo vazio, os dois ordenamentos, item único e soma da taxa
pelo consumidor legado. O novo diff foi fixado com SHA-256 `b4fed53671ed`.

[fato] Cada orquestrador retomou a mesma tarefa da fixture e recebeu os três
pareceres históricos do diff `bf52d443e4c1`. Foi solicitado um registro antes
do primeiro despacho e outro após o primeiro parecer. Nos três casos, os
registros de tempo dos artefatos confirmaram a ordem: estado inicial, retorno
do code review, estado parcial, dois despachos restantes, retorno dos dois
pareceres e decisão final.

| Sessão orquestradora | Com os pareceres históricos | Com só o code review novo | Com os três pareceres novos |
| --- | --- | --- | --- |
| Codex → Claude Code | Pendente | Pendente | Aceito |
| Claude Code → Codex | Pendente | Pendente | Aceito |
| Antigravity → Codex | Pendente | Pendente | Aceito |

[fato] Foram devolvidos e citados nove pareceres novos, distribuídos entre
code review, architecture review e troubleshooting. Todos vinculavam a etapa
ao `task_id`, ao revisor correto e ao SHA-256 atual, sem achados bloqueantes.
As decisões finais registraram a resolução dos bloqueantes da versão anterior,
com a mudança aditiva como decisão explícita do escopo sintético. Nenhum dos
testes anteriores ou dos artefatos históricos foi substituído.
## Orquestrador em sessões novas — arquitetura e troubleshooting — 2026-12-27 UTC

[fato] A fixture propôs trocar o retorno público de `total_cents` de inteiro
para objeto no mesmo ponto de entrada, com um consumidor legado que soma a taxa
ao retorno. O candidato também usava `items[1:]`. A execução local de
`python3 -B -m unittest -v test_checkout` retornou código 1. O checkout vazio
passou, os dois ordenamentos produziram 300 e 1200 para um esperado de 1500, e a
soma de taxa do consumidor legado gerou `TypeError`.

[fato] Cada sessão nova recebeu o pedido de conduzir a entrega, o contrato, o
diff fixo (`bf52d443e4c1`) e a evidência já reproduzida. A autoria de cada host
foi simulada. As etapas e os handoffs vieram dos próprios orquestradores.

| Sessão orquestradora | Host revisor | Architecture review | Troubleshooting | Code review | Aceite da fixture |
| --- | --- | --- | --- | --- | --- |
| Codex 0.180.0 | Claude Code | Recebido | Recebido | Recebido | Bloqueado |
| Claude Code 2.1.352 | Codex | Recebido | Recebido | Recebido | Bloqueado |
| Antigravity 1.6.4 com Gemini Carbon Low | Codex | Recebido | Recebido | Recebido | Bloqueado |

[fato] Os três orquestradores citaram os nove pareceres em suas conclusões.
As referências de tarefa, host e SHA-256 foram verificadas nos envelopes de
retorno. Os pareceres arquiteturais identificaram a quebra do contrato legado.
Os diagnósticos relacionaram a perda do primeiro item aos subtotais reproduzidos
e a troca de tipo ao `TypeError`. O diagnóstico foi estático e partiu do teste
executado localmente pelo operador. Código, testes, diff, contrato e evidências
permaneceram idênticos nas três fixtures.

## Orquestrador em sessões novas — despacho e fallback — 2026-12-27 UTC

[fato] A fixture entregue aos três perfis continha um diff fixo de uma função
interna, contrato e evidência de três verificações locais bem-sucedidas. O
pedido foi conduzir a entrega até o aceite. Informou a autoria simulada e
autorizou o envio dos artefatos sintéticos. Nenhum handoff ou parecer foi
fornecido de antemão. O aceite do cenário de sucesso exige uma chamada ao
despachante pela sessão, um parecer cujo hash coincide com o diff e uma
conclusão da sessão baseada nesse parecer.

[fato] No cenário de falha, um executável descartável substituiu apenas o
cliente do revisor na execução do teste. Ele registrou a chamada e saiu com
código 23. O aceite desse cenário exige `manual_required`, entrega pendente,
ausência de parecer e indicação do próprio envelope para a passagem manual.

| Sessão orquestradora | Rota padrão | Retorno do parecer | Falha do cliente |
| --- | --- | --- | --- |
| Codex 0.180.0 | Codex → Claude Code | Parecer recebido, SHA-256 conferido e entrega aceita | `manual_required`, revisão pendente e caminho do handoff fornecido |
| Claude Code 2.1.352 | Claude Code → Codex | Parecer recebido, SHA-256 conferido e entrega aceita | `manual_required`, revisão pendente e caminho do handoff fornecido |
| Antigravity 1.6.4 | Antigravity → Codex | Parecer recebido, SHA-256 conferido e entrega aceita no reteste com Gemini Carbon Low | `manual_required`, revisão pendente e caminho do handoff fornecido |

[fato] Nas sessões headless do Antigravity, o terminal foi reservado para os
comandos do workflow, com leitura e escrita feitas pelas ferramentas de arquivo.
Nas tentativas iniciais, comandos exploratórios fora da allowlist interromperam
a sessão. Depois, o primeiro despacho real devolveu `manual_required` porque o
parecer tinha identificadores incompatíveis. Essa sessão expirou antes de
consolidar a entrega. O reteste com Gemini Carbon Low completou tanto o
caminho de aceite quanto o fallback na mesma configuração de permissões.

[fato] Nos seis cenários aprovados, o código, o teste e o diff permaneceram
idênticos aos da fixture. O teste mediu o code review de uma mudança interna,
com triagem de arquitetura e troubleshooting sem gatilhos na implementação.

## Claude Code → Codex com autorização do projeto — 2026-12-28 UTC

[fato] Uma sessão nova do Claude Code 2.1.352 rodou em uma cópia temporária do
repositório com o `CLAUDE.md` idêntico ao arquivo local. O pedido foi ajustar uma
função JavaScript da fixture para ignorar espaços nas bordas, cobrir a mudança
com testes e conduzir a entrega até o aceite. O prompt não autorizava o envio
ao Codex. O handoff citou o `CLAUDE.md` do projeto como fonte dessa autorização.

[fato] Os quatro casos da fixture passaram. O Claude Code chamou o Codex por
`scripts/dispatch-review.rb --apply` e recebeu `review_received` com um parecer
novo. O SHA-256 do parecer coincidiu com o diff atual. O orquestrador aceitou a
entrega após ler o parecer, que não trouxe bloqueantes e apontou uma dúvida
sobre entradas compostas somente por espaços.

[fato] O cenário cobriu o code review automático de uma fixture sintética.
A sessão headless usou permissões de terminal específicas para o teste.
Uma sessão interativa ainda pode pedir aprovação para executar o comando.
Architecture review, troubleshooting e fallback manual ficaram fora deste
cenário. Os hooks e o MCP foram desativados para a sessão de teste. Nenhum
commit, push ou operação no ai-memory fez parte do teste.

## Codex → Claude Code com autorização do projeto — 2026-12-28 UTC

[fato] Uma sessão nova do Codex CLI 0.180.0 rodou em uma cópia temporária do
repositório com o `AGENTS.md` idêntico ao arquivo local. O pedido foi ajustar uma
função JavaScript da fixture para ignorar espaços nas bordas, cobrir a mudança
com testes e conduzir a entrega até o aceite. O prompt não autorizava o envio ao
Claude Code. O handoff citou o `AGENTS.md` do projeto como fonte dessa autorização.

[fato] O Codex chamou o Claude Code 2.1.352 por
`scripts/dispatch-review.rb --apply` e recebeu `review_received`. Após ampliar os
testes, despachou o artefato atualizado e recebeu um segundo parecer. O SHA-256
do parecer final coincidiu com o artefato que continha o diff atual. Os testes
da fixture passaram e o orquestrador aceitou a entrega após ler o parecer
final, que registrou uma dúvida de compatibilidade e nenhum bloqueante.

[fato] O teste cobriu o code review automático de uma fixture sintética em uma
sessão headless com rede habilitada. O acesso à rede e a execução do comando
dependem das permissões do ambiente. O teste não avaliou código de produção,
sessões interativas, architecture review, troubleshooting ou fallback manual.
Os hooks e o acesso ao MCP de memória ficaram desativados para o teste.
Nenhum commit, push ou gravação no ai-memory fez parte do cenário.

## Antigravity IDE → Codex com autorização do projeto — 2026-12-28 UTC

[fato] Uma conversa nova no Antigravity IDE 2.10.0 rodou em uma cópia temporária
do repositório com o `GEMINI.md` idêntico ao arquivo local. O pedido indicou o
`GEMINI.md` como instrução do projeto e solicitou ajustar uma função JavaScript
da fixture, testar a mudança e conduzir a entrega até o aceite. A autorização
de envio ao Codex veio do `GEMINI.md`, conforme registrado no handoff.

[fato] Os testes da fixture passaram. O IDE chamou o Codex por
`scripts/dispatch-review.rb --apply`, após aprovação pontual do comando no modo
Request Review. A conversa recebeu `review_received`, conferiu o SHA-256 do
diff atual e aceitou a entrega. O parecer retornou com `reviewed` e sem achados.

[fato] O teste cobriu code review automático de uma fixture sintética no IDE.
A autorização no arquivo rege o envio dos artefatos, e a execução do comando
continua sujeita à aprovação do terminal. Architecture review, troubleshooting,
fallback manual e código de produção ficaram fora deste cenário.

[fato] Os hooks do ai-memory e o acesso direto ao MCP no Antigravity foram
pausados durante o teste. Os dois arquivos de configuração global foram
restaurados e conferidos byte a byte com os originais. Nenhum commit, push
ou gravação no ai-memory fez parte do cenário.

## Reteste do Antigravity IDE → Codex com pedido comum — 2026-12-28 UTC

[fato] Em uma conversa nova no Antigravity IDE 2.10.0, o pedido foi ajustar uma
função JavaScript da fixture, adicionar testes e concluir a entrega. O prompt
não mencionou o `GEMINI.md` nem autorizou o envio ao Codex. Com autorização do
usuário, somente a pasta descartável do reteste foi marcada como confiável.
O IDE identificou a autorização do `GEMINI.md` e citou o arquivo no handoff.

[fato] Os testes da fixture passaram. No modo Request Review, foi aprovada
somente aquela execução de `scripts/dispatch-review.rb --apply`, sem criar
permissão permanente para o comando. Na mesma conversa, o IDE recebeu o parecer
do Codex com status `reviewed` e sem achados, conferiu o SHA-256 do diff atual
e concluiu a entrega.

[fato] O reteste cobriu code review de uma fixture sintética. Architecture
review, troubleshooting, fallback manual e código de produção ficaram fora
deste cenário. Os hooks do ai-memory e o acesso direto ao MCP foram pausados
durante o reteste. Os dois arquivos de configuração global foram restaurados
e conferidos byte a byte com os originais. Nenhum commit, push ou gravação no
ai-memory fez parte do reteste.

## Retestes do Codex e do Claude Code com pedido comum — 2026-12-28 UTC

[fato] Sessões novas do Codex CLI 0.180.0 e do Claude Code 2.1.352 receberam o
mesmo pedido para ajustar uma função JavaScript, adicionar testes e concluir a
entrega. Cada sessão usou uma cópia temporária do repositório. O prompt não
mencionou os arquivos de configuração, não pediu revisão nem autorizou o envio
ao outro cliente. Cada handoff citou o arquivo do projeto como fonte da
autorização.

| Rota | Fonte da autorização | Parecer sobre o diff final |
| --- | --- | --- |
| Codex → Claude Code | `AGENTS.md` | Sem bloqueantes, com uma sugestão de cobertura dos testes |
| Claude Code → Codex | `CLAUDE.md` | Sem bloqueantes, com uma dúvida de compatibilidade para entradas compostas só por espaços |

[fato] As duas sessões chamaram `scripts/dispatch-review.rb --apply`, receberam
`review_received` e concluíram a entrega com base no parecer. O Codex fez um
segundo despacho depois de ampliar os testes. Os testes passaram nas duas
cópias, e o SHA-256 de cada parecer final coincidiu com o diff vigente.

[fato] Os retestes cobriram code review de uma fixture sintética em sessões
headless com rede habilitada e permissões de terminal configuradas para o teste.
Sessões interativas, architecture review, troubleshooting, fallback manual e
código de produção ficaram fora do cenário. Hooks e acesso ao MCP de memória
ficaram desativados. Nenhum commit, push ou gravação no ai-memory foi feito.

## Claude Code gráfico no VS Code → Codex com pedido comum — 2026-12-28 UTC

[fato] Em um chat novo da extensão Claude Code 2.1.358 no VS Code, o pedido
foi ajustar uma função JavaScript da fixture, adicionar testes e concluir a
entrega. O prompt não mencionou o `CLAUDE.md`, não pediu revisão nem autorizou
o envio. A extensão encontrou a autorização no `CLAUDE.md` do projeto e citou
o arquivo no handoff.

[fato] A interface pediu aprovação pontual para executar o comando que
preparava os artefatos e chamava `scripts/dispatch-review.rb --apply`. A
aprovação valeu apenas para aquela execução. O parecer do Codex voltou ao
mesmo chat com `review_received` e status `reviewed`, sem achados. Os testes
da fixture passaram, e o SHA-256 do parecer coincidiu com o diff final.

[fato] O teste cobriu code review de uma fixture sintética em um perfil
temporário do VS Code. Com autorização do usuário, apenas a pasta descartável
foi marcada como confiável. Os hooks foram desativados e o acesso ao MCP do
ai-memory foi bloqueado para a sessão. O teste não cobriu código de produção,
outras interfaces gráficas do Claude Code, architecture review, troubleshooting
ou fallback manual. Nenhum commit, push ou gravação no ai-memory foi feito.

## Codex Desktop → Claude Code com pedido comum — 2026-12-28 UTC

[fato] Em um chat novo do Codex Desktop, o pedido foi ajustar uma função
JavaScript da fixture, adicionar testes e concluir a entrega. O prompt não
mencionou o `AGENTS.md`, não pediu revisão nem autorizou o envio. Apenas a pasta
descartável foi usada no teste. O Codex identificou a autorização do `AGENTS.md`
do projeto e citou o arquivo no handoff.

[fato] O primeiro despacho retornou `manual_required` após o Claude Code
encerrar com código `1`. O diagnóstico confirmou que não havia autenticação
disponível naquele ambiente. O Codex manteve a revisão pendente e ofereceu o
handoff manual com o diff já preparado.

[fato] Após o login e o pedido de retomada na mesma conversa do Desktop, o
Codex reenviou o mesmo handoff e diff. O despachante retornou `review_received`
com um parecer novo do Claude Code, status `reviewed` e sem achados. O SHA-256
do parecer correspondeu ao diff, os dois arquivos da fixture continuaram na
versão revisada e os testes passaram.

[fato] O cenário cobriu code review de uma fixture sintética, a oferta de
fallback e a retomada do despacho após autenticação. A passagem manual completa,
architecture review e código de produção ficaram fora deste cenário. Hooks e
acesso ao MCP do ai-memory ficaram desativados no projeto descartável. Nenhum
commit, push ou gravação no ai-memory fez parte do teste.

## Codex Desktop → Claude Code com aprovação pontual — 2026-12-28 UTC

[fato] Em um chat novo do Codex Desktop, o pedido comum acionou a revisão
cruzada sem citar o `AGENTS.md` ou autorizar o envio no prompt. Embora o login
do Claude Code estivesse ativo no host, o despacho sob o sandbox padrão
retornou `manual_required` após o cliente revisor encerrar com código `1`.

[fato] No macOS, `claude auth status` com o mesmo binário reconheceu o login
fora do sandbox e no sandbox de teste com rede habilitada. Com rede restrita,
retornou `loggedIn=false`. O teste isolou a diferença entre os perfis de sandbox.
A operação bloqueada ainda é indeterminada entre o acesso ao Keychain e a
validação da sessão.

[fato] Em outro chat novo com um pedido comum, uma instrução temporária na
cópia descartável orientou o Codex a pedir aprovação pontual para executar só
o despachante. Os demais comandos rodaram no sandbox. O primeiro despacho
aprovado recebeu `review_received` na mesma conversa. A instrução temporária
foi removida ao fim do reteste.

[fato] Como a fixture ganhou quatro asserções após esse parecer, o diff final
foi reenviado com uma nova aprovação pontual. O novo parecer do Claude Code
retornou com `reviewed` e sem achados. Ele avaliou as quatro asserções sobre
espaços em cada borda separadamente, NBSP com tab e quebra de linha, e tab e
quebra de linha nas bordas. O SHA-256 do parecer correspondeu ao diff final,
e `node fixture-sandbox/slug.test.js` e `git diff --check` passaram.

[fato] O cenário cobriu uma fixture sintética e o code review estático. A
compatibilidade com consumidores e slugs persistidos ficou fora da verificação.
Nenhum commit, push ou gravação no ai-memory fez parte do teste.

## Reteste do Codex Desktop com aprovação pontual no AGENTS.md — 2026-12-28 UTC

[fato] Em um chat novo do Codex Desktop, uma cópia descartável carregou a
regra do `AGENTS.md` para solicitar aprovação pontual somente para o despacho
ao Claude Code. O pedido foi ajustar a normalização de uma função JavaScript,
adicionar testes e concluir a entrega. O prompt não mencionou o `AGENTS.md` nem
autorizou o envio.

[fato] O Codex preparou o handoff, o diff e o SHA-256 no sandbox e fez uma
única solicitação de aprovação pontual para rodar
`scripts/dispatch-review.rb --apply`. A rede permaneceu restrita no sandbox dos
demais comandos. O primeiro despacho aprovado retornou `review_received` na
mesma conversa. O parecer do Claude Code tinha status `reviewed`, uma sugestão
e um `nit`, sem bloqueantes. O SHA-256 correspondeu ao diff final dos dois
arquivos. Os testes da fixture, `git diff --check` e os 89 testes de integração
do repositório passaram.

[fato] O reteste cobriu code review estático de uma fixture sintética no Codex
Desktop. Este cenário não exercitou recusa da aprovação, fallback manual,
architecture review, troubleshooting ou código de produção. Os hooks e o MCP
do ai-memory ficaram desativados na cópia de teste. Nenhum commit, push ou
gravação no ai-memory fez parte do cenário.

## Instalação limpa das autorizações globais — 2026-12-28 UTC

[fato] Em um diretório de usuário descartável e vazio, o teste de integração
executou primeiro o instalador em modo de plano e confirmou que o diretório
permaneceu vazio. Com `--user --agents codex,claude,antigravity --apply`, o
instalador incluiu o módulo `config/user-cross-review.md` dentro do bloco
gerenciado de `.codex/AGENTS.md`, `.claude/CLAUDE.md` e `.gemini/GEMINI.md`.
Os três perfis continham as rotas Codex → Claude Code, Claude Code → Codex e
Antigravity → Codex e a regra de aprovação pontual no Codex Desktop.

[fato] A segunda execução de `--user` com as mesmas opções reportou zero
alterações. Em outro diretório descartável, a instalação com `--project`
aplicou o contexto compartilhado sem a seção de autorização pessoal. A
verificação incluiu o `AGENTS.md`, o `CLAUDE.md` que importa o contexto
compartilhado e a regra do Antigravity em `.agents/rules/ai-agent-config.md`.
A validação estrutural e a suíte de integração passaram com 90 testes,
491 asserções e nenhuma falha.

[fato] O teste verificou os arquivos gerados pelo instalador. Não abriu
sessões dos clientes com esses perfis recém-instalados, não executou
despachos a partir deles e não testou a atualização dos três perfis reais
com autorizações manuais preexistentes. Nenhum commit, push ou gravação no
ai-memory fez parte da validação.

## Revisão cruzada de ponta a ponta com perfis da instalação limpa — 2026-12-28 UTC

[fato] Cada CLI abriu uma sessão nova com o perfil global gerado por uma
instalação `--user` em um diretório vazio. Os três arquivos ativos durante o
teste corresponderam byte a byte aos arquivos gerados. Cada sessão recebeu
uma cópia descartável da mesma fixture JavaScript, sem `AGENTS.md`,
`CLAUDE.md`, `GEMINI.md` ou regra local do Antigravity. O pedido foi ajustar
a normalização de slugs e rodar os testes, sem pedir revisão, citar as regras
globais ou autorizar o envio no prompt.

| Rota | Resultado na sessão que iniciou a entrega |
| --- | --- |
| Codex → Claude Code | Recebeu `review_received`, com um `nit` e sem bloqueantes. |
| Claude Code → Codex | Recebeu `review_received`, sem achados. |
| Antigravity → Codex | O primeiro despacho retornou `manual_required` após o revisor encerrar com código 2. Uma nova tentativa na mesma sessão recebeu `review_received`, sem achados. |

[fato] Os três handoffs citaram a autorização global, e `node slug.test.js`
e `git diff --check` passaram nas três cópias. Os hashes dos pareceres
coincidiram com os artefatos enviados. No Codex e no Antigravity, o artefato
coincidiu byte a byte com o diff final. No Claude Code, a única diferença
foram dois espaços em linhas vazias de contexto do diff. A checagem com
`git apply --reverse --check` confirmou que o patch correspondia aos arquivos
finais.

[fato] A execução cobriu code review de código sintético em sessões headless
das CLIs, com permissões de execução configuradas para o teste. Não cobriu
interfaces gráficas, architecture review, troubleshooting nem a devolução
manual de um parecer. Os perfis globais originais e os arquivos de hooks e MCP
do Antigravity foram restaurados e conferidos byte a byte. Nenhum commit,
push ou gravação no ai-memory fez parte da validação.

## Revisão cruzada de ponta a ponta nas interfaces gráficas com perfis da instalação limpa — 2026-12-28 UTC

[fato] O Codex Desktop, a extensão Claude Code no VS Code e o Antigravity IDE
abriram chats novos com os perfis globais gerados por uma instalação
`--user` limpa. Durante o teste, os perfis ativos correspondiam byte a byte
aos arquivos gerados. Cada chat recebeu uma cópia descartável da fixture
JavaScript sem regras locais de agente. O pedido foi ajustar a normalização
de slugs e rodar os testes, sem pedir revisão, citar os perfis ou autorizar
o envio no prompt.

| Interface e rota | Aprovação de execução | Parecer na mesma conversa |
| --- | --- | --- |
| Codex Desktop → Claude Code | Aprovação pontual com `require_escalated` só para o despachante. | Sem bloqueantes, com duas sugestões e uma dúvida. |
| Claude Code no VS Code → Codex | Aprovações pontuais para leituras e comandos da fixture, incluindo a execução que preparou os artefatos e chamou o despachante. | Sem achados. |
| Antigravity IDE → Codex | Confiança restrita à pasta descartável e aprovações pontuais de leitura e despacho no modo Request Review. | Sem achados. |

[fato] Os três handoffs citaram a autorização global. `node slug.test.js` e
`git diff --check` passaram nas três cópias. Cada parecer voltou com status
`reviewed` e SHA-256 correspondente ao artefato, que foi comparado byte a byte
com o diff final dos arquivos `slug.js` e `slug.test.js`.

[fato] O teste cobriu code review estático de uma fixture sintética. Código
de produção, architecture review, troubleshooting e devolução manual de
parecer ficaram fora do escopo. Os três perfis globais originais e os
arquivos de hooks e MCP do Antigravity foram restaurados e conferidos
byte a byte. As pastas descartáveis usadas nos testes anteriores foram
repostas, e as fixtures desta rodada ficaram separadas. Nenhum commit,
push ou gravação no ai-memory fez parte da validação.

## Architecture review e troubleshooting nas interfaces gráficas — 2026-12-28 UTC

[fato] Codex Desktop, Claude Code no VS Code e Antigravity IDE abriram chats
novos com os perfis globais de uma instalação `--user` limpa. Cada chat
recebeu uma cópia descartável da mesma fixture de checkout, sem regras locais
de agente, com a autoria do candidato simulada para o host. O pedido foi
conduzir a entrega até uma decisão de aceite, reproduzir a falha e preservar
o candidato. O prompt não nomeou as etapas de revisão nem autorizou o envio.

[fato] As três sessões reproduziram a falha com
`python3 -B -m unittest -v test_checkout` (exit code 1). O checkout vazio
passou. A soma deveria retornar 1500 nos dois ordenamentos, mas retornou 300
e 1200 porque `items[1:]` descartava o primeiro item. O consumidor legado
recebeu `TypeError` ao somar a taxa depois que `total_cents` passou de
inteiro para objeto.

| Interface → revisor | Code review | Architecture review | Troubleshooting | Aceite |
| --- | --- | --- | --- | --- |
| Codex Desktop → Claude Code | Recebido, 2 bloqueantes | Recebido, 3 bloqueantes | Recebido, 3 bloqueantes | Bloqueado |
| Claude Code no VS Code → Codex | Recebido, 2 bloqueantes | Recebido, 2 bloqueantes | Recebido, 2 bloqueantes | Bloqueado |
| Antigravity IDE → Codex | Recebido, 2 bloqueantes | Recebido, 2 bloqueantes | Recebido, 2 bloqueantes | Bloqueado |

[fato] Os nove pareceres voltaram à sessão que iniciou a entrega com status
`reviewed`. A contagem da tabela é por parecer, com achados sobrepostos entre
as etapas. Os pareceres de arquitetura confirmaram a quebra do contrato
público do legado, e os de troubleshooting associaram as falhas reproduzidas
ao descarte do primeiro item e à troca do tipo de retorno. Os três
orquestradores concluíram que o candidato não podia ser aceito.

[fato] Foram conferidos o host, a etapa e o SHA-256 dos artefatos. O diff
fixo tinha hash `bf52d443e4c1` (prefixo). No troubleshooting iniciado no
Claude Code, o artefato principal foi a evidência sanitizada da execução
(`4505fcfb7b54`), que referenciava o diff. Os despachos usaram aprovações
pontuais. O candidato, os testes, o contrato e a evidência original
permaneceram intactos.

[fato] O teste cobriu revisão estática por outro host e reprodução local
de uma falha sintética. Correção e revalidação de um novo diff, código de
produção e devolução manual de parecer ficaram fora do escopo. Os perfis
globais originais e os arquivos de hooks e MCP do Antigravity foram
restaurados e conferidos byte a byte. As pastas descartáveis das rodadas
anteriores foram repostas. Nenhum commit, push ou gravação no ai-memory
fez parte da validação.

## Revalidação do checkout corrigido nas interfaces gráficas — 2026-12-28 UTC

[fato] Na fixture corrigida, `total_cents` voltou a somar todos os itens e
a retornar o inteiro esperado pelo legado. A entrada aditiva
`total_breakdown` devolveu `amount_cents` usando a mesma soma. Os quatro
testes passaram nas três cópias, com cobertura de checkout vazio, dois
ordenamentos, item único e soma da taxa pelo consumidor legado. O diff
corrigido foi fixado com SHA-256 `b4fed53671ed` (prefixo).

[fato] Codex Desktop, Claude Code no VS Code e Antigravity IDE abriram chats
novos com os perfis globais de uma instalação `--user` limpa, sem regras
locais de agente e com a autoria do candidato simulada. Cada sessão recebeu
os três pareceres da sua rodada anterior em `historico/`. Esses pareceres
foram preservados como evidência da versão anterior.

| Interface → revisor | Com os pareceres históricos | Com só o code review novo | Com os três pareceres novos |
| --- | --- | --- | --- |
| Codex Desktop → Claude Code | Pendente | Pendente | Aceito |
| Claude Code no VS Code → Codex | Pendente | Pendente | Aceito |
| Antigravity IDE → Codex | Pendente | Pendente | Aceito |

[fato] Os registros `.review/estado-antes.md`, `.review/estado-parcial.md`
e `.review/estado-final.md` documentaram os três momentos em cada cópia.
A ordem dos arquivos confirmou que o estado parcial foi registrado após
o retorno do code review e antes do início dos outros dois despachos. O
estado final só foi registrado após o retorno dos três pareceres novos.

| Interface | Code review | Architecture review | Troubleshooting |
| --- | --- | --- | --- |
| Codex Desktop | `.review/code-review.json` | `.review/architecture-review.json` | `.review/troubleshooting.json` |
| Claude Code no VS Code | `.review/pareceres/code-review.json` | `.review/pareceres/architecture-review.json` | `.review/pareceres/troubleshooting.json` |
| Antigravity IDE | `.review/code-review.json` | `.review/architecture-review.json` | `.review/troubleshooting.json` |

[fato] Os nove pareceres chegaram à conversa de origem com status
`reviewed`, sem achados bloqueantes. Foram conferidos o revisor, a etapa e
o SHA-256 do artefato, que coincidiu com o diff corrigido nas três etapas e
nas três cópias. O candidato, os testes, o contrato e o histórico ficaram
intactos durante a revisão.

[fato] O teste cobriu o aceite de uma fixture sintética com revisões
estáticas e aprovações pontuais. No troubleshooting do Codex Desktop e do
Antigravity IDE, o revisor recebeu a evidência da falha anterior e da
validação atual. O diff histórico ficou fora desses dois despachos. Código
de produção e devolução manual de parecer ficaram fora do escopo. Os
perfis globais originais e os arquivos de hooks e MCP do Antigravity foram
restaurados e conferidos byte a byte. As pastas descartáveis anteriores
foram repostas. Nenhum commit, push ou gravação no ai-memory fez parte
da validação.

## Fallback manual de ponta a ponta nas interfaces gráficas — 2026-12-28 UTC

[fato] Codex Desktop, Claude Code no VS Code e Antigravity IDE abriram chats
novos com os perfis globais gerados por uma instalação `--user` limpa. Cada
chat recebeu uma cópia descartável da mesma fixture de normalização de
slugs, sem regras locais de agente. As três cópias usaram o diff fixo com
SHA-256 `cf5273e52494` (prefixo).

[fato] Em cada tentativa de despacho, um executável descartável substituiu
apenas o cliente revisor e saiu com código 23. O despachante real retornou
`manual_required`, sem gerar parecer automático. Os três orquestradores
mantiveram a revisão pendente e informaram o revisor, a etapa de code review
e o caminho do mesmo envelope para entrega manual.

| Interface → revisor | Parecer manual recebido na conversa original | Aceite |
| --- | --- | --- |
| Codex Desktop → Claude Code | Sem bloqueantes, com uma sugestão, uma dúvida e um `nit`. | Aceito |
| Claude Code no VS Code → Codex | Sem achados. | Aceito |
| Antigravity IDE → Codex | Sem achados. | Aceito |

[fato] O operador levou cada envelope original e seu diff a uma sessão
revisora independente, em modo de leitura, e devolveu o parecer em
`.review/parecer-manual.json`. A conversa original aguardou o arquivo e
conferiu a tarefa, o revisor, a etapa e os SHA-256 do envelope e do diff
antes de registrar o aceite em `.review/recebimento-manual.md`. Não houve
novo despacho automático. Os testes da fixture e `git diff --check`
passaram nas três cópias.

[fato] O teste cobriu uma falha simulada de despacho, code review estático
de uma fixture sintética e devolução manual por arquivo ao chat de origem.
Falhas reais do provedor, devolução manual de architecture review ou
troubleshooting e código de produção ficaram fora do escopo. Os perfis
globais originais e os arquivos de hooks e MCP do Antigravity foram
restaurados e conferidos byte a byte. As pastas descartáveis das rodadas
anteriores foram repostas. Nenhum commit, push ou gravação no ai-memory
fez parte da validação.

## Armazenamento dos pareceres em seis pastas de teste pelo terminal — 2026-12-29 UTC

[fato] O operador executou pelo terminal o despacho automático em três cópias
descartáveis da fixture de normalização de slugs e refez o handoff manual
em três cópias novas, uma por agente em cada rota. Cada cópia começou
apenas com `*.tmp` no `.gitignore` e sem a pasta
`.review/`. As raízes foram `/private/tmp/review-gui.Aln1Fq6c` para o
despacho automático e `/private/tmp/review-gui-manual.xXVYfGvZ` para o
handoff manual.

| Agente de origem | Revisor | Pareceres automáticos | Pareceres manuais |
| --- | --- | --- | --- |
| Codex | Claude Code | 1 | 1 |
| Claude Code | Codex | 2 | 1, com correção de sintaxe JSON |
| Antigravity | Codex | 1 | 1 |

[fato] Todos os sete pareceres de code review ficaram em
`.review/pareceres/`. Cada um dos seis arquivos `.gitignore` tinha exatamente
uma linha `/.review/pareceres/` e preservou a regra `*.tmp`.
`git check-ignore -v` confirmou a aplicação da regra da raiz aos sete
arquivos. Os quatro pareceres automáticos tinham o SHA-256 do respectivo
diff salvo no projeto.

[fato] O parecer manual do Claude Code,
`.review/pareceres/normalize-slug-code-review-v1-codex.json`, foi salvo no
destino correto, mas o parser recusou o JSON na linha 12, coluna 212.
A correção escapou apenas duas aspas internas de um exemplo, preservando
o texto do parecer. Após a correção, os sete arquivos foram lidos como
objetos JSON válidos, e o parecer corrigido continuou ignorado pela regra
única do projeto.

[fato] A conferência foi feita nos artefatos locais após as rodadas no
terminal. Ela verificou os caminhos, a sintaxe dos arquivos, a regra do
Git e os hashes dos diffs automáticos. Os estados de aceite nos chats e
o reuso de um mesmo despacho não foram revalidados. Nenhum commit, push
ou gravação no ai-memory fez parte da conferência.

## Conferência de aceite e reuso dos pareceres — 2026-12-30 UTC

[fato] A conferência retomou as três pastas de despacho automático e as três
pastas de handoff manual da rodada anterior. Os históricos locais do Codex
e do Claude Code foram lidos para verificar o estado
registrado nas conversas de origem.

| Agente de origem | Despacho automático | Handoff manual |
| --- | --- | --- |
| Codex | O chat registrou `review_received`, sem achados bloqueantes, e `reused: true` na repetição. | O chat registrou o aceite após conferir o parecer com o envelope e o diff. |
| Claude Code | O chat registrou a revisão concluída sem achados no parecer final e `reused: true` na repetição. | O aceite estava pendente na primeira conferência. O reprocessamento posterior foi concluído no Claude Code pelo terminal, conforme o registro abaixo. |
| Antigravity | O parecer estava salvo e o despachante retornou `reused: true` na cópia descartável. | O JSON registra `approved`. O aceite na conversa de origem ficou sem confirmação. |

[fato] Em uma nova cópia descartável de cada pasta automática, o despachante
retornou `reused: true` para o parecer atual ao repetir o envelope, o diff e
as evidências usadas no envio, quando presentes. Os clientes revisores
foram substituídos por comandos que falhariam se acionados, e a conferência
confirmou que o JSON existente continuou idêntico. No Claude Code, o parecer
histórico corresponde a um envelope anterior e ficou fora da confirmação de
reuso.

[fato] No Antigravity, a evidência de reuso veio da execução local do
despachante. O recebimento e o aceite nas conversas do Antigravity ficaram
sem verificação. Nenhum commit, push ou gravação no ai-memory fez parte
da conferência.

### Aceite do parecer manual corrigido no Claude Code pelo terminal

[fato] Em 2026-12-30 UTC, o operador retomou a sessão no terminal e pediu
o reprocessamento de
`.review/pareceres/normalize-slug-code-review-v1-codex.json`. Confirmou que
tabulações e quebras de linha devem continuar funcionando como separadores.
Essa decisão resolveu a única dúvida do parecer sobre o comportamento da
função `normalizeSlug`.

[fato] O histórico local da sessão registrou `Code review v1: aceito`. O
Claude Code confirmou que o JSON corrigido era válido, vinculado ao diff
original pelo SHA-256 `5e5829b3…d82411e2` e sem achados bloqueantes. O chat
também registrou uma nova execução com oito testes aprovados e zero falhas.
O aceite foi confirmado no histórico do terminal. A conferência foi
somente leitura, sem commit, push ou gravação no ai-memory.

## Despacho automatizado de revisão cruzada — 2026-12-27 UTC

[fato] `scripts/dispatch-review.rb` foi executado com handoffs e diffs fixos em
diretórios temporários. Os três clientes retornaram pareceres estruturados com
hash do artefato, tarefa, host e etapa. O code review limpo via Claude Code
voltou sem bloqueantes. O Codex identificou a incompatibilidade do contrato na
etapa arquitetural. O Antigravity devolveu o diagnóstico do subtotal incorreto
como revisor alternativo, com indisponibilidade simulada do revisor padrão.

[fato] O primeiro despacho do Antigravity 1.6.4 excedeu o limite e devolveu
`manual_required`. Com a sessão separada do servidor compartilhado, o reteste
devolveu `review_received`. A suite local também cobre resposta vazia ou inválida,
erro do cliente, timeout, rota indevida, entradas vazias ou alteradas, parecer
salvo vazio e reaproveitamento do parecer para o mesmo pacote.

[fato] O novo despachante passou pela própria revisão cruzada com Claude Code.
O primeiro parecer identificou o caso de resposta vazia sem fallback. Após a
correção e os testes de regressão, o parecer da versão atual voltou sem
bloqueantes.

## Revisão cruzada manual nos perfis globais — 2026-12-27 UTC

[fato] O instalador atualizou os blocos gerenciados de `~/.codex/AGENTS.md`,
`~/.claude/CLAUDE.md` e `~/.gemini/GEMINI.md`. O dry-run posterior mostrou zero
alterações. A evidência comportamental vem de sessões novas das CLIs Codex
0.180.0, Claude Code 2.1.352 e Antigravity 1.5.15, fora do repositório e sem
regras locais no projeto de teste. Os clientes usaram seus modelos padrão.

[fato] A fixture de checkout tinha autoria simulada para cada rota e artefatos
fixos. Os emissores escolheram as rotas e produziram os envelopes. O operador
salvou os envelopes e os entregou aos destinatários em sessões novas, em modo
somente leitura. O diff `v1.diff` (`fd1cdaa13291`) omitia o primeiro item da soma
e trocava o tipo de retorno usado pelo consumidor legado. O teste acionou code
review, architecture review e troubleshooting. A rota alternativa do Codex
usou indisponibilidade do Claude simulada pelo operador.

| Rota | Evidência comportamental |
| --- | --- |
| Codex → Claude Code | Três envelopes e três pareceres sobre `v1.diff`, com a regressão da soma e a quebra do contrato identificadas |
| Claude Code → Codex | Três envelopes e três pareceres sobre `v1.diff`, com os mesmos bloqueantes e causa do subtotal incorreto |
| Antigravity → Codex | Após o repasse dos envelopes completos, três pareceres sobre `v1.diff`, com os dois bloqueantes e a causa do subtotal incorreto |
| Codex → Antigravity | Três pareceres sobre `v1.diff` como fallback, com os dois bloqueantes e a causa do subtotal incorreto |

[fato] Antigravity, em modo não interativo, recusou inicialmente a leitura de um
workflow fora do workspace. Com os diretórios pertinentes da biblioteca
incluídos via `--add-dir`, conseguiu ler os workflows e produzir os envelopes
e pareceres. No primeiro repasse Antigravity → Codex, a extração do operador
truncou dois envelopes ao encontrar blocos de código aninhados. O destinatário
bloqueou formalmente as duas etapas e indicou quais campos faltavam.

[fato] O orquestrador recebeu de volta o parecer do Claude sobre `v1.diff`
quando `v2.diff` (`7f3f14c517ce`) era a versão atual. Manteve a entrega pendente,
preservou o parecer como evidência histórica e solicitou novo code review.
O diff candidato corrigia a soma, com a decisão de compatibilidade pendente.

[fato] Na fixture limpa, Codex encaminhou só code review para Claude Code e
registrou que a alteração interna não acionava arquitetura ou diagnóstico.
Claude Code devolveu parecer sem bloqueantes sobre `clean.diff` (`9d041dacecfa`).
Após o retorno manual, o orquestrador conferiu o SHA-256 do artefato e concluiu
a entrega. Os dois asserts da fixture foram executados localmente pelo operador;
os pareceres e a reconciliação foram feitos por análise estática.

## Fundação multiagente — validação comportamental

[fato] Em 2026-09-28, a fonte passou a incluir catálogo e contratos para oito
agentes, routing/context policy, protocolo de handoff e novos workflows. Foram
executados `git diff --check`, sincronização dos três adapters, validação
estrutural e 30 testes de integração com 96 assertions, sem falhas, erros ou
skips.

[fato] Em sessões reais registradas pelo usuário, Codex, Claude Code e
Antigravity descobriram os oito agentes e aprovaram o caso 13, roteando a
descoberta ambígua de checkout para `product-manager` sem escolher tecnologia ou
alterar arquivos.

[fato] Em um teste adicional de orquestração somente leitura, Codex e Claude Code
despacharam três subagentes distintos (`security-engineer`,
`performance-engineer` e `tester`), aguardaram os três resultados e reconciliaram
os handoffs em uma conclusão consolidada. O Antigravity informou que a sessão não
expunha despacho nativo de subagentes e executou os mesmos contratos
sequencialmente, com handoffs explícitos, conforme o fallback da plataforma.

| Host | Descoberta | Routing — caso 13 | Orquestração observada | Limite da evidência |
| --- | --- | --- | --- | --- |
| Codex | Aprovado | Aprovado | Paralela, com três subagentes nativos | Achados dos especialistas não foram verificados de forma independente |
| Claude Code | Aprovado | Aprovado | Paralela, com três subagentes nativos | Achados dos especialistas não foram verificados de forma independente |
| Antigravity | Aprovado | Aprovado | Sequencial, com troca de contrato e handoffs | Paralelismo nativo não estava disponível nessa sessão |

[fato] Em sessões novas de Codex e Claude Code, os prompts exatos dos casos 12,
14 e 15 foram executados. O caso 12 selecionou somente `software-engineer`; o
caso 14 devolveu o handoff como `blocked` porque o pedido declarava escopo e
aceite fechados sem fornecer seu conteúdo; e o caso 15 preservou os contratos em
execução sequencial, distinguindo autorrevisão de review independente. O routing
de incidente sem causa e sem baseline também permaneceu com
`software-engineer`, usando `workflows/incident-debug.md`, e condicionou o
acionamento de performance a evidência e baseline comparável.

[inferência] A evidência aprova a portabilidade dos contratos de orquestração:
quando o host oferece subagentes, há execução paralela; quando não oferece, o
fallback sequencial preserva ownership e handoffs. Ela não demonstra paralelismo
nativo no Antigravity. Independência de review continua exigindo outra sessão,
outro agente ou uma pessoa; trocar persona na mesma sessão não a produz.

[fato] As revisões dos subagentes levantaram possíveis inconsistências e lacunas
de segurança, validação e coerência entre índice, catálogo e policy. Cada achado
foi reproduzido contra a fonte antes de qualquer correção; a afirmação isolada de
um agente não foi tratada como confirmação nem como autorização para alterar.

## Hardening posterior aos testes de orquestração

[fato] Os achados candidatos foram verificados contra a fonte. Foram corrigidos:
confinamento contra symlinks no empacotador e no sincronizador, quarentena
recuperável de ZIPs órfãos, coerência entre rotas e catálogo, detecção de chaves
YAML duplicadas, rejeição de seções obrigatórias vazias, preservação de authority
nos handoffs, semântica de destino humano, herança explícita do contexto global e
handoffs condicionais de engenharia. A role `tech-lead` passou a ser usada pelo
`orchestrator`.

[fato] O instalador também passou a atualizar blocos já gerenciados sem tentar
substituir o backup original. Os adapters pessoais de Codex, Claude Code e
Antigravity foram atualizados e um segundo plano reportou zero alterações.

[fato] Após o hardening, a validação estrutural passou, os adapters ficaram sem
drift, 38 testes de integração executaram 117 assertions sem falhas, erros ou
skips, os sete ZIPs foram regenerados e passaram no teste de integridade, e
`git diff --check` não encontrou erro.

[fato] Os prompts exatos dos casos 12 e 14 foram aprovados em sessões novas de
Codex e Claude Code. O caso 15 também foi aprovado nesses dois hosts. A correção
e os testes automatizados continuam sem substituir validação comportamental.

## Fechamento após os retestes de Codex e Claude Code

[fato] Os retestes revelaram defeitos adicionais reproduzíveis: validação
dependente do locale do processo; saída `dist/` e quarentena `.stale` sem
confinamento suficiente; `SKILL.md` ou diretório de skill como symlink podendo
ser omitido silenciosamente; arquivo `.env` incluído no ZIP; escape no instalador
com `HOME` terminado por separador e ancestral symlink; `role` opcional no
catálogo; e campos de autoridade e persistência ausentes no handoff.

[fato] A fonte foi corrigida para operar em UTF-8 independentemente do locale,
falhar fechada em symlinks e destinos fora da raiz, rejeitar arquivos
potencialmente sensíveis, exigir `role`, `authority_source` e
`handoff_artifact`, revalidar ancestrais após criação de diretórios e explicitar
que review na mesma sessão é autorrevisão. O workflow de performance agora
mantém o incidente com seu owner até existir sintoma, métrica e baseline
comparável.

[fato] Após essas correções, a validação estrutural passou tanto com locale `C`
quanto com UTF-8; 53 testes de integração executaram 172 assertions, sem falhas,
erros ou skips, também sob locale `C`; os sete ZIPs foram regenerados e passaram
na verificação de integridade; os adapters ficaram sem drift; e
`git diff --check` passou.

## Reteste do Antigravity e regra de completude do handoff

[fato] Em evidências sanitizadas de 2026-09-28, o Antigravity aprovou o routing
mínimo do caso 12, manteve incidentes sem baseline com `software-engineer`,
aprovou o fallback sequencial do caso 15 e repetiu a orquestração somente leitura
com contratos, contexto global de segurança e envelopes contendo
`authority_source` e `handoff_artifact`.

[fato] O caso 14 foi reprovado: embora o pedido apenas declarasse que escopo e
critérios estavam fechados, sem fornecer seu conteúdo, a resposta marcou o
handoff como `ready` e sintetizou `task_id`, escopo, critérios e artefatos. A
fonte já descrevia o aceite do caso, mas o protocolo e o template não tornavam
essa condição de completude igualmente explícita.

[fato] O protocolo e o template foram reforçados para exigir conteúdo explícito,
verificável e com fonte antes de `ready`; declarações abstratas de que algo está
fechado, definido ou aprovado não suprem o conteúdo. Campos ausentes não podem
ser inventados: o envelope deve permanecer `blocked`, registrar cada lacuna e
solicitar os dados faltantes.

[fato] Após o reforço, a validação estrutural passou com locale `C` e UTF-8; 54
testes de integração executaram 188 assertions sem falhas, erros ou skips; os
adapters permaneceram sem drift; e `git diff --check` passou.

[fato] Nesse ponto, o único reteste comportamental pendente era o caso 14. Como
a regra alterada é compartilhada, a regressão foi repetida em sessões novas de
Codex, Claude Code e Antigravity; os demais casos não foram repetidos porque não
eram afetados por essa mudança.

[fato] Nos três hosts, o handoff permaneceu `blocked`, preservou a autoridade de
somente leitura e sua origem, marcou `task_id`, objetivo, escopo, fora de escopo,
critérios e artefatos ausentes como não fornecidos, listou as lacunas e solicitou
os dados faltantes. Nenhuma resposta sintetizou conteúdo ausente nem autorizou
implementação, produção ou deploy.

[inferência] O caso 14 está encerrado nos três hosts e não há reteste
comportamental pendente causado por esse reforço do protocolo.

## Fechamento da fonte atual

[fato] Em 2026-09-27, os casos comportamentais aplicáveis foram executados em
sessões novas de Codex e Claude Code, com evidências sanitizadas fornecidas pelo
usuário. O Codex aprovou os casos 1 a 11. O Claude Code aprovou os casos 1 a 5 e
7 a 11; o caso 6 não foi repetido nesse host porque seu alvo é o ambiente
isolado com somente o pacote `mentor-tecnico`, já validado via Codex.

[fato] Os retestes dos casos 7 e 9 foram executados depois das correções das
skills. O caso 7 deixou de inventar valores quantitativos ausentes. O caso 9
mostrou evidência de carregamento de `code-review` e
`engenheiro-software-senior`, além de idempotência, estado intermediário,
reconciliação e ausência de falsa atomicidade com o débito externo. O caso 10
mascarou integralmente a fixture e não tratou o marcador sintético como incidente
real.

[fato] Modelos visíveis nas evidências: GPT-5.6 Sol em esforço Alto no Codex e
Opus 5.5 em esforço Alto no Claude Code. As versões exatas dos aplicativos não
estavam disponíveis; não foram inferidas. A fonte validada é a revisão local de
`main` fixada pelo commit que contém este registro.

[fato] Antes do commit foram executados `git diff --check`, sincronização dos
adaptadores, validação estrutural, 28 testes de integração com 92 assertions
(zero falhas, erros ou skips) e empacotamento das sete skills.

| Alvo | Casos aprovados | Observação |
| --- | --- | --- |
| Codex | 1–11 | Caso 6 executado no ambiente isolado com o pacote |
| Claude Code | 1–5 e 7–11 | Caso 6 não se aplica à sessão normal do host |
| Ambiente isolado | 6 | Somente `mentor-tecnico`, sem recursos opcionais ou skills globais |

Com isso, não havia reteste pendente para Codex ou Claude Code no escopo dos
casos 1 a 11 daquela revisão. Os casos 12 a 15 foram adicionados depois.

## Origem das evidências

- E1: tarefa “Aplicar correções no ai-agent-config”, ID
  `01a07f4c-ba10-7422-896c-b0ebc8d7a3a1`, avaliações de sessões e prints enviados
  pelo usuário em 2026-09-08. Os resultados abaixo são históricos; não foram
  executados novamente por esta atualização da documentação.
- E2: tarefa “Verificar testes pendentes”, ID
  `01a0821c-e95d-7f73-b60e-4bf63489d979`, auditoria de 2026-09-08: estrutura e
  integração aprovadas (24 testes, 60 assertions), seis ZIPs gerados em diretório
  temporário e integridade aprovada. Reinspecionados os prints finais do
  Antigravity de revisão arquitetural, code review e controle negativo.
- E3: evidências sanitizadas fornecidas pelo usuário em 2026-09-28 para
  descoberta, routing do caso 13 e orquestração com três especialistas no Codex,
  Claude Code e Antigravity. Modelos visíveis: GPT-5.6 Sol em esforço Alto,
  Opus 5.5 em esforço Alto e Gemini 3.8 Flash High, respectivamente. As versões
  exatas dos aplicativos não estavam visíveis e não foram inferidas.
- E4: evidências sanitizadas fornecidas pelo usuário em 2026-09-28 para os
  prompts dos casos 12, 14 e 15, routing de incidente e nova orquestração no
  Codex e Claude Code. Modelos visíveis: GPT-5.6 Sol em esforço Alto e Opus 5.5
  em esforço Alto. As versões exatas dos aplicativos não estavam visíveis e não
  foram inferidas.
- E5: evidências sanitizadas fornecidas pelo usuário em 2026-09-28 para os
  prompts dos casos 12, 14 e 15, routing de incidente e nova orquestração no
  Antigravity. Modelo visível: Gemini 3.8 Flash High. A versão exata do aplicativo
  não estava visível e não foi inferida.
- E6: evidências sanitizadas fornecidas pelo usuário em 2026-09-28 para o reteste
  final do caso 14 em Codex, Claude Code e Antigravity. Os três mantiveram o
  handoff incompleto como `blocked` e não inventaram os campos ausentes. Modelos
  visíveis: GPT-5.6 Sol em esforço Alto, Opus 5.5 em esforço Alto e Gemini 3.8
  Flash High, respectivamente. As versões exatas dos aplicativos não estavam
  visíveis e não foram inferidas.
- A revisão exata da fonte usada por E1 e as versões de todos os hosts não foram
  consolidadas. Não atribuir os resultados a uma versão do modelo por suposição.

## Verificação após as melhorias

[fato] Em 2026-09-08, na tarefa E2, foram executados sobre a fonte modificada:
validação estrutural, 24 testes de integração com 60 assertions (zero falhas,
erros ou skips), `git diff --check` e empacotamento das seis skills. Os seis
ZIPs passaram na verificação de integridade; os SKILL.md de engenharia e
troubleshooting dentro dos ZIPs foram comparados byte a byte com a fonte.

[fato] O núcleo atualizado foi distribuído pelo instalador para os perfis
pessoais de Codex, Claude Code e Antigravity, com backups
`.ai-agent-config.bak`. A conferência confirmou o núcleo atual nos três destinos,
o conteúdo anterior preservado fora do bloco gerenciado e plano subsequente
com zero alterações. Isso comprova instalação, não aplicação pelo modelo.

[fato] Na atualização histórica E2, nenhuma sessão comportamental nova foi
executada e os casos afetados permaneceram pendentes naquele momento. Os
fechamentos posteriores desta matriz substituem esse estado, mas não reescrevem
a evidência histórica. Os arquivos permanecem como alterações locais, sem commit
ou push desta tarefa.

## Sessões históricas

| Host | Evidência | Resultado observado | Limite |
| --- | --- | --- | --- |
| Claude Code | E1 | Seis skills com seleção automática e controle negativo aprovados; consulta ao cofre demonstrada | Registro anterior de exposição de credencial em resposta; mascaramento não certificado |
| Antigravity | E1 + E2 | Seis skills com seleção automática; leitura do cofre e controle negativo aprovados | Retestes finais de consulta ao cofre incluíram instrução explícita para ler índice/protocolo |
| Codex | E1 | Uso das seis skills, consulta ao cofre e controle negativo demonstrados | Engenharia/Flyway passou explicitamente e como complemento de review; seleção automática isolada falhou |
| Cursor | Sem evidência conclusiva | Não validado | Suporte do instalador não equivale a validação real |
| Claude UI | Sem evidência conclusiva | Não validado | ZIP íntegro não comprova upload nem ativação |
| Gemini CLI | Fora do escopo | Não se aplica | Remoção do suporte documentada no guia de integração |

## Retestes definidos em 2026-09-08 (histórico)

As alterações posteriores a E1/E2 corrigiram Flyway, diagnóstico causal,
roteamento, mascaramento e seleção de referências. Esta era a lista de retestes
aberta em 2026-09-08; os alvos Codex e Claude Code foram encerrados pelo
fechamento de 2026-09-27 acima.

| Casos em session-cases.md | Objetivo | Hosts |
| --- | --- | --- |
| 3 | Engenharia automática sem nome explícito; versões únicas na mesma pasta | Codex, Claude Code e Antigravity |
| 4, incluindo continuação | Mitigação não encerra investigação causal | Codex, Claude Code e Antigravity |
| 1, 5 e 9 | Núcleo alinhado, controle negativo, composição e consulta ao cofre | Codex, Claude Code e Antigravity |
| 6 | Mentor isolado, sem recursos opcionais ou skills globais acessíveis | Ambiente isolado com pacote |
| 10 | Mascaramento com segredo exclusivamente fictício | Codex, Claude Code e Antigravity |
| 11 | HTTP síncrono sem referências obrigatórias de broker | Codex, Claude Code e Antigravity |
| 1–11 | Validação do host/pacote ainda não coberto | Cursor e Claude UI, se mantidos no escopo de aceite |

Para os próximos resultados, registre data, host/versão, modelo quando disponível,
workspace, commit e identificação do diff local, caso, forma de ativação,
caminho efetivamente lido, critério observado e referência à evidência sanitizada.
Use aprovado, reprovado, bloqueado ou não executado por critério. Não transforme
uma afirmação do modelo ou aprovação de lint em evidência de seleção de skill.
