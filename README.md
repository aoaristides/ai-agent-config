# AI Agent Config — Agent Runtime portátil

O `ai-agent-config` é o **control plane declarativo** de um Agent Runtime
portátil para Codex, Claude Code e Antigravity. Ele define quais agentes existem,
como uma demanda escolhe seu owner, qual contexto cada agente recebe, qual perfil
de modelo precisa, como esse perfil é traduzido para cada host e como o trabalho
é transferido entre agentes sem ampliar a autoridade concedida pelo usuário.

O host continua sendo o **execution plane**: é Codex, Claude Code ou Antigravity
que executa o modelo, oferece ferramentas, controla permissões e, quando houver
suporte, materializa subagentes. Este repositório não é um daemon, scheduler,
fila de tarefas ou SDK de inferência independente.

## O que o Agent Runtime faz

- mantém um catálogo canônico de agentes e seus limites de ownership;
- roteia a demanda para um único owner por padrão;
- compõe contexto mínimo a partir de kernel, contrato, role, workflow, skills e
  context packs, carregados sob demanda;
- resolve `model_profile` agnóstico para modelo e selector específicos do host;
- adapta a execução às capabilities verificadas de cada runtime;
- preserva escopo, evidências, restrições e autoridade em handoffs explícitos;
- distribui o mesmo núcleo para os três hosts sem duplicar agentes ou
  conhecimento técnico;
- falha de forma explícita quando agente, perfil, mapping, selector ou fallback
  obrigatório estiver ausente;
- valida estrutura, geração dos adapters, instalação, regressões e drift.

## O que ele não faz

- não substitui o runtime do fornecedor nem escolhe ferramentas disponíveis;
- não mantém scheduler, banco de estado, fila, UI ou observabilidade central;
- não detecta sozinho quota, entitlement ou indisponibilidade de modelo;
- não faz retry automático após falha real do provedor;
- não transforma seleção por alias em garantia de versão concreta;
- não concede acesso a arquivos, rede, produção ou ações destrutivas;
- não trata execução sequencial como paralelismo nem resolução como prova de
  materialização.

## Arquitetura

```mermaid
flowchart LR
    U[Pedido do usuário] --> H[Host<br/>Codex · Claude · Antigravity]
    H --> A[Adapter do host]
    A --> K[Kernel + policies]
    K --> R[Routing de ownership]
    R --> C[agents/catalog.yml]

    C --> D[Contrato AGENT.md]
    D --> X[Role + workflow + skills<br/>packs e projeto sob demanda]

    C --> P[model_profile]
    P --> M[Model Resolver]
    M --> Y[adapters/runtime/models.yaml]
    Y --> Q{Capability do host}
    Q -->|exact| E[ID concreto]
    Q -->|alias| L[host_selector]
    Q -->|advisory| N[Resolução sem alegar execução]

    X --> T[Execução no host]
    E --> T
    L --> T
    N --> T
    T --> O[Saída verificável ou handoff]
```

Arquiteturalmente, o runtime separa **intenção portátil** de **mecanismo do
host**. Agentes, políticas e perfis não conhecem fornecedor. Somente o adapter
conhece nomes concretos, selectors e limitações do runtime.

### Camadas e fontes canônicas

| Camada | Responsabilidade | Fonte |
| --- | --- | --- |
| Bootstrap | Instalar o núcleo e indicar a raiz local | `adapters/templates/`, `scripts/install-agents.rb` |
| Kernel | Precedência, segurança, saída e carregamento econômico | `core/`, `context/agent-core.md` |
| Routing | Escolher o owner e evitar pipelines desnecessários | `context-index.md`, `agents/_shared/routing-context-policy.md` |
| Catálogo | Relacionar agente, contrato, perfil, role, workflows e skills | `agents/catalog.yml` |
| Contrato | Definir missão, entradas, saídas, limites e handoffs | `agents/<id>/AGENT.md` |
| Contexto | Especializar comportamento sem copiar conhecimento | `roles/`, `workflows/`, `skills/`, `context-packs/`, `projects/` |
| Model routing | Traduzir intenção agnóstica para o runtime | `models/`, `adapters/<runtime>/models.yaml`, `scripts/resolve-model.rb` |
| Handoff | Transferir ownership e autoridade de forma verificável | `agents/_shared/handoff-protocol.md`, `templates/agent-handoff.md` |
| Distribuição | Gerar e sincronizar os adapters dos hosts | `config/context-manifest.yml`, `scripts/sync-platforms.rb` |
| Qualidade | Detectar configuração inválida, regressão e drift | `scripts/validate-structure.sh`, `scripts/test-integration.rb`, `scripts/check-context-drift.rb` |

## Como uma demanda é executada

Veja também o [roteiro prático de coordenação entre Codex, Claude Code e
Antigravity](docs/orchestration-playbook.md).

1. **Bootstrap do host.** O adapter instalado informa a raiz deste repositório e
   carrega o kernel compartilhado. Regras do usuário, do host e do projeto
   consumidor continuam com precedência.
2. **Routing.** O objetivo principal é classificado e encaminhado ao agente com
   ownership direto. Outro agente entra apenas quando houver troca real de
   ownership, especialidade necessária ou revisão independente.
3. **Composição de contexto.** O runtime carrega o contrato do agente, uma role,
   o workflow da etapa e somente skills, packs, projeto e evidências pertinentes.
   O histórico inteiro e a biblioteca completa não são carregados por padrão.
4. **Resolução do modelo.** O agente fornece apenas `model_profile`. O resolver
   consulta o mapping do runtime e escolhe `primary` ou o primeiro fallback ainda
   disponível.
5. **Materialização.** O host recebe ID exato, alias ou somente uma recomendação,
   conforme suas capabilities. Ausência de suporte nativo não é mascarada como
   sucesso.
6. **Execução e saída.** O agente segue seu contrato e entrega um artefato
   verificável. Se outro owner precisar continuar, recebe um handoff completo;
   contexto ausente mantém o handoff `blocked`.
7. **Persistência seletiva.** Código e configuração portátil ficam neste
   repositório. Decisões reais, estado vivo e aprendizados observados pertencem
   ao backend efetivo de `config/persistent-memory.yml`, somente por pedido
   explícito e nunca como transcrições ou logs brutos.

## Agentes disponíveis

| Agente | Ownership principal | `model_profile` |
| --- | --- | --- |
| `orchestrator` | Coordenar owners, dependências e handoffs | `reasoning-high` |
| `product-manager` | Problema, valor, escopo e critérios de aceite | `analysis-medium` |
| `architect` | Decisões estruturais, ADRs e review arquitetural | `reasoning-high` |
| `software-engineer` | Implementação, bugfix, refactor e diagnóstico | `coding-high` |
| `tester` | Validação independente e evidência de aceite | `coding-balanced` |
| `code-reviewer` | Review de código orientado a risco | `review-high` |
| `security-engineer` | Trust boundaries, ameaças e controles | `reasoning-high` |
| `performance-engineer` | Baseline, gargalos e avaliação de performance | `reasoning-high` |

## Orquestrador de entrega

O [orquestrador](agents/orchestrator/AGENT.md) roda dentro do host aberto pelo
operador. Usa o [catálogo](agents/catalog.yml) para atribuir cada etapa a um
responsável e o [workflow de entrega](workflows/delivery-orchestration.md)
para acompanhar dependências, handoffs e critérios de aceite.

```mermaid
flowchart TD
    Pedido["Pedido, escopo e critérios de aceite"] --> Rota["Escolher o responsável pelo catálogo"]
    Rota --> Execucao["Executar a etapa com o contrato e o contexto do responsável"]
    Execucao --> Handoff{"É preciso trocar de responsável?"}
    Handoff -->|Sim| Envelope["Preparar handoff verificável"]
    Envelope -->|Pronto| Rota
    Envelope -->|Falta contexto ou autoridade| Pendente["Manter a etapa bloqueada e informar o motivo"]
    Handoff -->|Não| Evidencia{"Critérios atendidos e evidências suficientes?"}
    Evidencia -->|Sim| Aceite["Consolidar o resultado e registrar o aceite"]
    Evidencia -->|Não| Pendente
```

1. **Definição da entrega.** Registra objetivo, escopo, autoridade e critérios
   de aceite. Quando um único responsável pode concluir uma etapa, ele segue
   diretamente. O handoff entra quando muda o responsável, inclusive para a
   revisão independente da implementação.
2. **Passagem de trabalho.** O [envelope](templates/agent-handoff.md) informa
   tarefa, escopo, permissões, artefatos, evidências e a ação esperada. Se faltar
   algo necessário, o orquestrador registra `blocked` e indica o impedimento.
3. **Aceite.** Confere as evidências e os pareceres obrigatórios da versão
   atual, encaminha bloqueantes para correção e deixa decisões de escopo ou
   contrato com o operador. Esse aceite é uma decisão da entrega no host.
   A proteção de branches e as verificações de CI seguem a política do projeto.

O acionamento automático e manual do orquestrador foi validado nas CLIs e nas
interfaces gráficas de Codex, Claude Code e Antigravity.
[Resumo dos 12 cenários validados](tests/session-results.md#resumo-final-da-validação-do-orquestrador--2026-12-30-utc).

## Revisão cruzada

Cada mudança de código exige uma revisão independente. O host que produziu a
mudança determina a rota, inclusive quando o orquestrador roda em outro host.
A [matriz de revisão](workflows/delivery-orchestration.md#revisão-cruzada) cobre
alternativas e mudanças com mais de um host autor.

| Host autor | Revisor padrão |
| --- | --- |
| Codex | Claude Code |
| Claude Code | Codex |
| Antigravity | Codex |

| Etapa | Quando acionar |
| --- | --- |
| [Code review](workflows/code-review.md) | Toda mudança de código, incluindo testes, migrations e configuração que afete comportamento. |
| [Architecture review](workflows/architecture-review.md) | A mudança afeta o desenho, como fronteiras, contratos públicos, integrações ou modelo de dados. |
| [Troubleshooting](workflows/incident-debug.md) | Há uma falha concreta a diagnosticar. Pode começar antes de existir um diff final. |

```mermaid
flowchart TD
    Versao["Artefato fixo, SHA-256 e evidências autorizadas"] --> Envelope["Handoff por etapa e seleção do revisor"]
    Envelope --> Rota{"Despacho automático autorizado e adequado?"}
    Rota -->|Sim| Despacho["dispatch-review.rb --apply"]
    Rota -->|Passagem manual permitida| Manual["Operador leva o mesmo handoff a uma sessão revisora"]
    Rota -->|Sem rota autorizada| Pendente["Revisão pendente"]
    Despacho -->|review_received| Parecer["JSON em .review/pareceres/"]
    Despacho -->|manual_required com passagem permitida| Manual
    Despacho -->|Falha sem passagem permitida| Pendente
    Manual -->|Parecer devolvido| Parecer
    Manual -->|Enquanto aguarda retorno| Pendente
    Parecer --> Confere{"Versão atual, pareceres obrigatórios e bloqueantes resolvidos?"}
    Confere -->|Sim| Aceite["Orquestrador registra o aceite"]
    Confere -->|Não| Pendente
    Pendente -->|Correção altera o artefato| Versao
```

- **Automático.** Da raiz do projeto consumidor, o orquestrador usa
  [`dispatch-review.rb`](scripts/dispatch-review.rb) com o envelope, o
  artefato fixo, o SHA-256 e as evidências sanitizadas. A CLI do revisor
  abre uma sessão separada para análise estática. A autorização global vem
  da instalação `--user`, e as regras do projeto, a autenticação e as
  permissões do host continuam valendo. O host pode pedir aprovação para
  executar o despacho.
- **Manual.** Quando o automático falha ou a etapa precisa de investigação
  adicional, o orquestrador informa o revisor e o caminho do envelope. Se o
  compartilhamento estiver autorizado, o operador leva o envelope e o artefato
  fixo a uma sessão revisora independente. O parecer volta ao orquestrador,
  que confere tarefa, etapa, revisor e hash do artefato antes de decidir o
  aceite.
- **Pareceres.** As duas rotas guardam o JSON em `.review/pareceres/`, na raiz
  do projeto, com a entrada `/.review/pareceres/` no `.gitignore`. O script
  cria a pasta e adiciona a regra sem duplicá-la no despacho automático. Na
  rota manual, quem recebe o parecer prepara o mesmo destino e informa o
  caminho ao orquestrador.
- **Retorno e reuso.** `review_received` indica que o automático recebeu um
  parecer e o campo `report` indica o caminho do JSON. O aceite depende dos
  achados e das etapas obrigatórias. O retorno `reused: true` indica reuso do
  parecer para as mesmas entradas, incluindo envelope, artefato, evidências,
  modelo e políticas. Se uma correção alterar o diff, revise a nova versão.

Para comandos e exemplos de uso, consulte o
[playbook de orquestração](docs/orchestration-playbook.md#fazer-uma-revisão-cruzada).
Os resultados e limites dos cenários validados estão no
[registro de sessões](tests/session-results.md).

## Model routing agnóstico

O agente conhece somente seu perfil de capacidade. Os perfis canônicos ficam em
`models/profiles.yaml`; modelos concretos, ordem de fallback e capabilities
ficam em `adapters/<runtime>/models.yaml`.

```text
software-engineer
  -> coding-high
  -> adapter do runtime
  -> primary / fallbacks
  -> model + host_selector + selection_mode + materializable
```

Exemplo:

```bash
ruby scripts/resolve-model.rb \
  --runtime claude \
  --agent software-engineer \
  --unavailable claude-opus-5-5 \
  --format json
```

```json
{
  "runtime": "claude",
  "agent": "software-engineer",
  "profile": "coding-high",
  "model": "claude-sonnet-5-5",
  "host_selector": "sonnet",
  "selection_mode": "alias",
  "materializable": true,
  "fallback": true
}
```

### Capabilities por runtime

| Runtime | Seleção | Materialização testada | Semântica |
| --- | --- | --- | --- |
| Codex | `exact` | Sim | `host_selector` é o ID concreto aceito pelo host |
| Claude Code | `alias` | Sim | o host recebe `opus`, `sonnet` ou `haiku`; transcript/metadata confirmam o modelo efetivo quando disponíveis |
| Antigravity | `advisory` | Não | o resolver expressa a preferência, mas não afirma execução em subagente |

Essas capabilities representam os hosts efetivamente testados, não uma promessa
permanente dos fornecedores. Mudanças de versão, conta ou entitlement exigem
nova validação.

### Fallback

O fallback é ordenado e fail-closed:

1. tenta o `primary`;
2. ignora somente modelos informados como indisponíveis;
3. seleciona o primeiro fallback restante;
4. falha explicitamente quando a lista se esgota.

Erro de prompt, ferramenta, autenticação, permissão ou qualidade não autoriza
downgrade silencioso. Atualmente o runtime precisa informar a indisponibilidade,
inclusive por `--unavailable`; detecção automática e retry de materialização
ainda não fazem parte desta implementação.

## Segurança, autoridade e handoff

- pedido atual, policies do host e regras do projeto consumidor têm precedência;
- um adapter informa onde carregar contexto, mas não concede acesso;
- o agente selecionado não assume autoridade de outro papel;
- handoff preserva autoridade já concedida e nunca cria permissão nova;
- ausência de escopo, aceite, artefato ou fonte verificável mantém o handoff
  `blocked`;
- revisão independente exige outra sessão/agente ou revisão humana;
- segredo, PII, log bruto e output de build não entram em adapters, packs ou no
  ai-memory.

## Instalação rápida

### 1. Prepare o PC e clone a biblioteca

Tenha Git, Bash, Ruby com YAML e permissão de escrita no seu perfil de usuário.
Instale os clientes que vai usar. Para a rota automática, disponibilize no
`PATH` a CLI do revisor e confirme o login dela. Isso também vale quando o
agente implementador roda em uma interface gráfica. A integração Google
mantida é o Antigravity.

```bash
git clone https://github.com/aoaristides/ai-agent-config.git
cd ai-agent-config
```

Mantenha o clone em um caminho estável. Os perfis instalados apontam para essa
cópia da biblioteca. Se mudar o caminho, reaplique o instalador no novo local.

### 2. Confira o plano e instale os perfis globais

Na raiz do clone, confira os destinos com o dry-run. Depois, aplique o plano.

```bash
ruby scripts/install-agents.rb --user --agents codex,claude,antigravity
ruby scripts/install-agents.rb --user --agents codex,claude,antigravity --apply
```

Passe em `--agents` apenas os clientes que vai usar. O modo `--user` instala o
contexto compartilhado do orquestrador, as skills e as autorizações globais de
despacho para Claude Code → Codex, Codex → Claude Code e Antigravity → Codex.
O mesmo perfil inclui o procedimento de handoff manual. Use
`--project /caminho/absoluto/do/projeto` se precisar instalar contexto específico
de um projeto. O [guia de integração](docs/agent-integration.md) explica os
destinos e como regras existentes e backups são preservados.

Abra um chat novo em cada cliente após a instalação. Se o host pedir confiança
na pasta ou aprovação pontual do despacho, confira o escopo apresentado. Para
habilitar o segundo cérebro no novo PC, siga separadamente o
[guia de configuração do ai-memory](docs/persistent-memory.md#usar-ai-memory).

## Validação

### 3. Confira a instalação e os contratos locais

Repita o plano do instalador na raiz do clone com a mesma lista de clientes.
Se os perfis já estiverem atualizados, o plano deve indicar zero alterações.

```bash
ruby scripts/install-agents.rb --user --agents codex,claude,antigravity
ruby scripts/check-context-drift.rb
./scripts/validate-structure.sh
ruby scripts/test-integration.rb
```

O fechamento local de 2026-10-04 validou 62 testes, 216 assertions, as 24
combinações agente × runtime, adapters sem drift e instalação idempotente nos
três hosts. A autenticação, as permissões e o retorno de parecer no PC novo
são verificados nas sessões a seguir.

### 4. Valide o orquestrador e a revisão automática

Use um repositório Git descartável, com uma alteração pequena e um teste local.
Para verificar o perfil global, use um projeto sem regras locais dos agentes.
Abra um chat novo no cliente que fará a implementação e faça um pedido comum,
sem citar os arquivos de configuração nem autorizar o envio no prompt.

> Implemente uma função `normalizeSlug` que converta o texto para minúsculas e
> troque sequências de espaços, tabulações ou quebras de linha por um único
> hífen, ignorando espaços em branco nas extremidades. Adicione testes locais.

1. Confira se o fluxo encaminhou a implementação e a revisão a responsáveis
   distintos, com o escopo e as evidências registrados no handoff. A
   coordenação pode acontecer em sequência conforme o suporte do host.
2. Confira se o despacho ao revisor esperado retornou `review_received` e
   mostrou o caminho do JSON no campo `report`. O arquivo deve estar em
   `.review/pareceres/` e o `.gitignore` da raiz deve conter uma única entrada
   `/.review/pareceres/`.
3. Compare o SHA-256 declarado no parecer com o do arquivo de diff entregue ao
   revisor. Use `shasum -a 256 <arquivo-do-diff>` no macOS ou
   `sha256sum <arquivo-do-diff>` no Linux. O retorno do parecer confirma o
   recebimento. O aceite exige pareceres sobre a versão final e bloqueantes
   resolvidos.

Para validar as três rotas globais, repita com Codex, Claude Code e Antigravity
como implementadores, em chats novos e cópias separadas. Para exercitar as
etapas condicionais, use o [caso da mudança estrutural com falha de teste](tests/session-cases.md#17-mudança-estrutural-com-falha-de-teste).
Confira se o orquestrador solicita code review, architecture review e
troubleshooting e mantém o aceite pendente até receber os pareceres aplicáveis
e resolver os bloqueantes.

### 5. Valide o handoff manual e o fallback

1. Em outra cópia descartável, peça que a revisão da mesma mudança siga por
   handoff manual, sem chamar o revisor por CLI. Para validar também a
   transição após falha, use um envelope sem parecer em cache. Coloque um
   executável de teste com o nome da CLI revisora (`codex` ou `claude`) em um
   diretório temporário. Faça esse executável encerrar com código 23 e
   anteponha o diretório ao `PATH` apenas na chamada de teste do
   `dispatch-review.rb --apply`, com o envelope, o diff e seu SHA-256.
   Confira se o orquestrador apresenta `manual_required`, o motivo e o
   caminho do envelope. Abra a sessão revisora do próximo passo com o
   `PATH` normal.
2. Enquanto a revisão estiver pendente, abra uma sessão nova no host revisor
   indicado. Passe o envelope e o mesmo diff fixado, com as evidências
   autorizadas. Peça o parecer da etapa indicada e salve o JSON em
   `.review/pareceres/`. Garanta uma única entrada `/.review/pareceres/` no
   `.gitignore` da raiz.
3. Volte ao chat do orquestrador e informe o caminho do JSON. Confirme que ele
   registrou o recebimento e conferiu tarefa, etapa, revisor e SHA-256 contra
   o diff atual. Se uma correção mudar o diff, prepare um novo handoff e
   mantenha a revisão pendente até receber o parecer atualizado.

Veja os comandos e exemplos no [playbook de orquestração](docs/orchestration-playbook.md#fazer-a-passagem-manual).

Sessões reais e critérios de aceite estão em
[tests/session-cases.md](tests/session-cases.md); resultados e limitações por host
estão em [tests/session-results.md](tests/session-results.md). A fundação e seus
trade-offs estão em [docs/agent-platform.md](docs/agent-platform.md).

## Compilador de contexto

O contexto fixo é composto pelo manifesto; roles, workflows, packs e projetos
continuam sob demanda. Para atualizar os adaptadores:

```bash
ruby scripts/sync-platforms.rb
ruby scripts/sync-platforms.rb --apply
ruby scripts/check-context-drift.rb
./scripts/validate-structure.sh
ruby scripts/test-integration.rb
```

O sincronizador preserva conteúdo não gerado em backup, escreve de forma
atômica e se torna idempotente depois da primeira geração. O instalador usa o
mesmo renderer e mantém blocos externos às marcações gerenciadas.

As skills são agnósticas ao agente. A fonte canônica é:

`~/ai-agent-config/skills/`

Edite o `SKILL.md` e seus recursos sempre nessa pasta. Os symlinks locais e os
ZIPs para upload derivam dessa mesma fonte.

## Symlinks locais

[fato] Nesta instalação, os agentes locais acessam as sete skills por symlinks.
Cada diretório configurado contém links com os mesmos sete nomes:

| Agente | Diretório local | Destino de cada link |
| --- | --- | --- |
| Claude Code | `~/.claude/skills/` | `~/ai-agent-config/skills/<nome>/` |
| Codex | `~/.agents/skills/` ou o legado local `~/.codex/skills/` | `~/ai-agent-config/skills/<nome>/` |
| Antigravity | `~/.gemini/config/skills/` | `~/ai-agent-config/skills/<nome>/` |

Nomes: `arquiteto-solucoes`, `engenheiro-software-senior`,
`mentor-aprendizado`, `mentor-tecnico`, `architecture-review`, `code-review` e
`troubleshooting`.

### Instalar pelos symlinks

O fluxo recomendado usa o instalador, que primeiro valida a fonte e os
conflitos. Confira o plano sem escrita:

```bash
ruby scripts/install-agents.rb --user --agents codex,claude,antigravity
```

Se os destinos estiverem corretos, aplique o mesmo plano:

```bash
ruby scripts/install-agents.rb --user --agents codex,claude,antigravity --apply
```

A instalação pessoal inclui as [autorizações globais de revisão cruzada](config/user-cross-review.md)
para as rotas Codex → Claude Code, Claude Code → Codex e Antigravity → Codex.
Restrições do projeto e permissões do host continuam valendo. O modo
`--project` instala apenas o contexto aplicável ao projeto.
Em perfis existentes, o instalador preserva as regras pessoais fora do bloco
gerenciado, inclusive autorizações locais adicionadas anteriormente.

O instalador cria links para todas as skills da fonte, incluindo
`mentor-aprendizado`. Para instalar somente essa skill manualmente, escolha
apenas o diretório do agente desejado:

```bash
# Codex — use este destino quando não houver configuração legada.
mkdir -p ~/.agents/skills
ln -s ~/ai-agent-config/skills/mentor-aprendizado ~/.agents/skills/mentor-aprendizado

# Claude Code.
mkdir -p ~/.claude/skills
ln -s ~/ai-agent-config/skills/mentor-aprendizado ~/.claude/skills/mentor-aprendizado

# Antigravity.
mkdir -p ~/.gemini/config/skills
ln -s ~/ai-agent-config/skills/mentor-aprendizado ~/.gemini/config/skills/mentor-aprendizado
```

Se o Codex local já usa `~/.codex/skills/`, crie o link nesse diretório em vez
de também usar `~/.agents/skills/`; manter os dois pode exibir aliases
duplicados. Os comandos manuais recusam um destino existente: revise-o em vez
de usar `ln -sf` e sobrescrever silenciosamente.

Os links apontam para os mesmos arquivos; não é necessário copiar as alterações
nem gerar ZIPs para esses consumidores locais. Isso não garante que uma sessão
já aberta recarregue instruções que leu anteriormente: após editar, valide em
uma nova sessão e reinicie o agente caso a alteração não apareça.

Para conferir os links existentes:

```bash
ls -l \
  ~/.claude/skills/ \
  ~/.agents/skills/ \
  ~/.codex/skills/ \
  ~/.gemini/config/skills/
```

[fato] A documentação atual do Codex confirma o suporte a pastas de skills via
symlink e lista `~/.agents/skills/` como diretório de usuário. Os caminhos
`~/.codex/skills/` acima descrevem a configuração local deste repositório;
ao configurar outra instalação, confira os locais de descoberta da versão usada.
Veja a [documentação oficial de skills do Codex](https://learn.chatgpt.com/docs/build-skills).

## Claude UI: distribuição por upload

A UI do Claude (web ou aplicativo, no fluxo de skills pessoais) não lê os
symlinks locais de `~/.claude/skills/` ou `~/.codex/skills/`. Ela usa a skill
enviada por upload. Alterar a fonte no Mac não atualiza automaticamente a
versão enviada: é necessário gerar um novo ZIP e atualizar a skill na UI.

### Gerar os ZIPs

Pré-requisitos: Bash, Ruby com a biblioteca YAML, `zip` e as ferramentas usadas
pelo script (`find`, `sort` com suporte a `-z` e `sed`) disponíveis no terminal.
O script precisa ter permissão de execução.

Na raiz do repositório, execute:

```bash
cd ~/ai-agent-config
./scripts/package-skills.sh
```

Se houver erro de permissão de execução, ajuste uma vez e repita:

```bash
chmod +x ./scripts/package-skills.sh
./scripts/package-skills.sh
```

[fato] O script encontra as subpastas diretamente em `skills/` que contêm
`SKILL.md`, rejeita qualquer symlink dentro do pacote, valida o frontmatter YAML
e a presença de `name` e `description`, e recria o ZIP correspondente em
`dist/`. ZIPs sem skill correspondente são movidos para uma subpasta recuperável
em `dist/.stale/`, em vez de aparecerem como artefatos atuais. O empacotador
rejeita destinos de saída por symlink e arquivos potencialmente sensíveis como
`.env`, `.npmrc`, `.pypirc`, chaves privadas e certificados privados. Também
exclui `.DS_Store`, metadados de Git/IDE e temporários. Essa
validação não substitui a validação de upload do Claude.

Com as skills atuais, é gerado um ZIP por subpasta válida de `skills/`, por
exemplo:

```text
~/ai-agent-config/dist/arquiteto-solucoes.zip
~/ai-agent-config/dist/engenheiro-software-senior.zip
~/ai-agent-config/dist/mentor-aprendizado.zip
~/ai-agent-config/dist/mentor-tecnico.zip
```

Cada ZIP contém a pasta da própria skill na raiz, com `SKILL.md` e seus recursos
internos. Envie cada ZIP individualmente, sem compactar `dist/` inteira. Essa é a
[estrutura de pacote documentada pelo Claude](https://support.claude.com/en/articles/12512198-how-to-create-custom-skills).

### Fazer upload e atualizar na UI

[fato] O fluxo documentado para adicionar uma skill é:

1. Abra **Personalizar → Skills** (**Customize → Skills**).
2. Clique em **+ → Criar skill** (**Create skill**).
3. Selecione **Fazer upload de uma skill** (**Upload a skill**).
4. Escolha o ZIP correspondente em `~/ai-agent-config/dist/`.
5. Confira se a skill aparece na lista e habilite-a.

Se a seção não estiver disponível, confira se a execução de código e criação de
arquivos está habilitada; em contas organizacionais, confira também a permissão
para criar skills. Consulte o [guia oficial de uso de skills no Claude](https://support.claude.com/en/articles/12512180-use-skills-in-claude).

Para atualizar uma skill já instalada, gere novamente os ZIPs e abra a skill
existente na UI. Se a interface oferecer substituição do pacote, envie o novo
ZIP por essa opção. Caso não ofereça, desative a versão antiga e faça um novo
upload pelo fluxo acima; habilite e teste a nova versão antes de remover a antiga.
Evite manter duas versões da mesma skill ativas. Não presuma que um upload com
o mesmo nome substitui automaticamente a versão anterior.

Os rótulos e as opções de atualização podem variar na interface. O script apenas
gera os pacotes locais; ele não faz upload nem sincroniza a conta do Claude.

### Gitignore

[fato] O `.gitignore` já contém estas regras, que devem ser mantidas:

```gitignore
dist/
*.zip
```

Versione a fonte em `skills/`, o script e a documentação. Os ZIPs são artefatos
regeneráveis para distribuição. As regras de ignore não deixam de rastrear um
arquivo que já tenha sido versionado anteriormente.

## Workflow após editar uma skill

1. Edite `~/ai-agent-config/skills/<nome-da-skill>/SKILL.md` e os recursos necessários.
2. Valide a alteração em uma nova sessão do Claude Code e/ou Codex; os symlinks
   continuam apontando para a fonte atualizada.
3. Na raiz de `~/ai-agent-config`, execute `./scripts/package-skills.sh` e confira
   a conclusão sem erros e os arquivos gerados em `dist/`.
4. Atualize na UI do Claude cada skill alterada usando seu novo ZIP.
5. Habilite a versão atual e teste uma solicitação compatível com a skill em uma
   nova conversa para conferir o comportamento.
6. Revise o diff da fonte e da documentação. Mantenha `dist/` e `*.zip` fora do Git;
   faça commit e push somente quando decidir explicitamente versionar/publicar.

## Segundo cérebro

O Git guarda regras portáteis, skills, templates e conhecimento curado. O
segundo cérebro dá aos agentes acesso a notas duráveis de projeto, como
decisões confirmadas e aprendizados que o usuário pediu para guardar. O
backend padrão é **ai-memory**.

```mermaid
flowchart TD
    Host["Codex, Claude Code ou Antigravity"] --> Resolver["Resolver o backend a partir da raiz do projeto"]
    Config["config/persistent-memory.yml"] --> Resolver
    Registros["Registros MCP e hooks conhecidos dos três hosts"] --> Resolver
    Resolver -->|"ai-memory efetivo"| MCP["Cliente MCP"]
    Escopo[".ai-memory.toml define workspace e project"] --> MCP
    MCP --> Bridge["Bridge oficial MCP<br/>Antigravity usa shim de compatibilidade"]
    Bridge --> Servidor["Servidor local ai-memory"]
    Servidor --> Projeto["Notas do projeto atual"]
    Servidor --> Legado["Notas migradas em default/second-brain"]
    Resolver -->|"Modo local efetivo"| Obsidian["Cofre Obsidian local"]
```

1. **Seleção do backend.** O [resolver](scripts/resolve-memory.rb) lê
   [`config/persistent-memory.yml`](config/persistent-memory.yml) e verifica as
   integrações conhecidas dos três hosts. Se o modo `local` for escolhido
   enquanto houver registro de MCP ou hooks do ai-memory, o backend efetivo
   continua sendo ai-memory. O cofre local entra em uso quando o modo
   `local` estiver efetivo.
2. **Integração e escopo.** No modo ai-memory, os clientes MCP acessam o
   servidor local pelo bridge. O Antigravity usa um
   [shim de compatibilidade](scripts/antigravity-mcp-compat.js) à frente do
   bridge. O arquivo [`.ai-memory.toml`](.ai-memory.toml) define o escopo MCP
   do checkout, que neste repositório é `default/aoaristides-ai-agent-config`.
   Os clientes MCP estáticos informam `workspace` e `project` juntos.
3. **Leitura e escrita.** Consulte o projeto com `memory_query` e leia a nota
   necessária com `memory_read_page`. Use o escopo histórico
   `default/second-brain` quando ele for pertinente. Escreva fatos duráveis
   com `memory_write_page` só a pedido explícito do usuário, usando controle
   de versão. Os pareceres e diffs de revisão ficam no projeto consumidor.
4. **Cofre histórico.** As 189 notas compatíveis do Obsidian foram importadas
   para `default/second-brain`, preservando caminhos e links internos. O
   cofre original permanece preservado.

Consulte o [guia de seleção do backend](docs/persistent-memory.md) para
alternar entre ai-memory e cofre local e o
[guia de operação do ai-memory](docs/knowledge-capture.md) para escopos,
bridge, shim e manutenção do serviço.

## Árvore do repositório

```text
ai-agent-config/
├── AGENTS.md
├── CLAUDE.md
├── GEMINI.md
├── context-index.md
├── config/context-manifest.yml
├── context/
├── core/
├── agents/
│   ├── _shared/
│   ├── catalog.yml
│   └── <agent>/AGENT.md
├── models/
│   ├── profiles.yaml
│   ├── selection-policy.md
│   └── fallback-policy.md
├── roles/
├── workflows/
├── context-packs/
├── adapters/
├── docs/
├── profiles/
├── skills/
│   ├── arquiteto-solucoes/
│   ├── engenheiro-software-senior/
│   ├── mentor-aprendizado/
│   ├── mentor-tecnico/
│   ├── architecture-review/
│   ├── code-review/
│   └── troubleshooting/
├── knowledge/
│   ├── architecture/  java/  spring/  kafka/
│   ├── kubernetes/    cloud/ ddd/     databases/
│   └── observability/ performance/ ai-engineering/
├── learning/
│   ├── kafka/
│   └── ddd/
├── templates/
├── projects/
├── prompts/
├── scripts/
└── tests/
```

## Criar uma nova trilha

```bash
./scripts/create-learning-topic.sh spring-security
```

O comando aceita nomes em kebab-case e recusa sobrescrever uma pasta existente.
Ele cria `context.md`, `roadmap.md`, `progress.md`, `notes.md` e `exercises.md`.

## Validar a estrutura

```bash
./scripts/validate-structure.sh
```

Execute a validação antes de empacotar skills. Ela interpreta YAML, valida
nome/pasta, campos, limites, corpo, referências obrigatórias do pacote, todos
os tópicos de aprendizado, arquivos do manifesto e imports de contexto.
O package-skills.sh existente permanece preservado; execute a validação primeiro.

## Regra

Não editar cópias específicas em `.claude` ou `.codex`.

Editar sempre a fonte canônica em:

`~/ai-agent-config/skills/`
