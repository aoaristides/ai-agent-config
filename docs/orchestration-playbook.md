# Coordenação prática: Codex, Claude Code e Antigravity

Este roteiro descreve a configuração atual da biblioteca e um fluxo manual de
trabalho entre hosts. Os três hosts compartilham contratos, regras e skills
instalados por `scripts/install-agents.rb`. A revisão cruzada pode ser despachada
por CLI e continua usando um handoff explícito, salvo no projeto consumidor.
O operador pode fazer a passagem manual quando precisar.

## Preparar e conferir

Na raiz de `ai-agent-config`, confira o plano e o estado da fonte:

```bash
ruby scripts/install-agents.rb --user --agents codex,claude,antigravity
ruby scripts/check-context-drift.rb
./scripts/validate-structure.sh
ruby scripts/test-integration.rb
```

O primeiro comando é dry-run. `--apply` instala ou atualiza regras e links de
skills; faça isso somente depois de revisar os destinos. Para um projeto
consumidor, use `ruby scripts/install-agents.rb --project /caminho/absoluto/do/projeto`
e acrescente `--apply` depois de revisar o plano. Abra sessões novas e confira
se cada host leu as regras. No Antigravity, confirme a regra no painel Rules.

Execute o resolver de memória a partir do projeto atendido, pelo caminho
absoluto do script. Na instalação desta máquina:

```bash
ruby /Users/andersonorione/ai-agent-config/scripts/resolve-memory.rb --format json
```

O backend padrão versionado é `ai-memory`; o cofre local só fica efetivo após a
troca descrita em [seleção de memória](persistent-memory.md). O resolver não
concede acesso ao MCP nem ao filesystem. Confira a conexão no host utilizado.

## Escolher o owner da etapa

O [roteamento padrão](../core/agent-platform.md#roteamento-padrão) chega aos
três hosts pelas regras geradas. Em uma sessão com as regras atualizadas,
descreva a tarefa normalmente, com escopo, restrições e autorização. O host
seleciona o responsável e aplica o `orchestrator` quando houver etapas ou
responsabilidades para coordenar. Por exemplo: “Planeje, implemente localmente
e rode os testes de aceite da alteração descrita no ticket.”

| Etapa | Owner do catálogo | Entrega esperada |
| --- | --- | --- |
| Escopo e aceite ambíguos | `product-manager` | Problema, limites e critérios observáveis |
| Decisão estrutural | `architect` | Opções, trade-offs e ADR proposto quando necessário |
| Implementação ou diagnóstico | `software-engineer` | Mudança ou causa sustentada por evidências |
| Validação independente | `tester` | Resultado de testes e lacunas de aceite |
| Revisão independente | `code-reviewer` | Achados por risco, ligados ao diff e contrato |
| Risco específico | `security-engineer` ou `performance-engineer` | Avaliação focada, com evidências |
| Dependências entre owners | `orchestrator` | Sequência, handoffs e reconciliação |

Use um owner só quando ele puder concluir o trabalho. `orchestrator` coordena
uma entrega que cruza responsabilidades; ele não é um scheduler. O catálogo está
em [`agents/catalog.yml`](../agents/catalog.yml), e a regra de seleção em
[`routing-context-policy.md`](../agents/_shared/routing-context-policy.md).

Para inspecionar o perfil de modelo antes de materializar um especialista:

```bash
ruby scripts/resolve-model.rb --runtime codex --agent software-engineer --format json
ruby scripts/resolve-model.rb --runtime claude --agent code-reviewer --format json
ruby scripts/resolve-model.rb --runtime antigravity --agent tester --format json
```

Use o `host_selector` retornado quando `materializable` for `true` e o host
aceitar a seleção. No Antigravity, `selection_mode: advisory` e
`materializable: false` expressam preferência, sem provar que o modelo foi
aplicado a um subagente. O resultado do resolver não demonstra que a sessão
real carregou o modelo nem que o provedor está disponível.

## Escolher modelos por etapa

| Host | `--phase plan` | `--phase execute` | Alternativa de execução |
| --- | --- | --- | --- |
| Codex | GPT-6.2 Sol | GPT-6 Luna | GPT-6.2 Sol para uma implementação que exija mais raciocínio |
| Claude Code | Opus 5.5 | Sonnet 5.5 | Haiku 5.5 para tarefas bem delimitadas |
| Antigravity CLI | Gemini 4 Carbon (High) | Gemini 4 Hydrogen (Medium) | Gemini 3.8 Flash (Medium) |

Entre no diretório do projeto consumidor para que o cliente carregue seu
contexto. `--format command` mostra como a sessão será aberta. Substitua por
`--launch` para abri-la. O parâmetro `--model` permite escolher outro modelo
declarado para a etapa, só para aquela chamada.

```bash
ruby ~/ai-agent-config/scripts/resolve-model.rb --runtime codex --phase plan --format command
ruby ~/ai-agent-config/scripts/resolve-model.rb --runtime claude --phase execute --model claude-haiku-5-5 --launch
ruby ~/ai-agent-config/scripts/resolve-model.rb --runtime antigravity --phase execute --model gemini-3.8-flash-medium --launch
```

Para mudar o padrão das próximas chamadas, altere `primary` e `fallbacks`
de `planning` ou `execution` no `models.yaml` do host em `adapters/`. No Claude,
um modelo novo também precisa de uma entrada em `selectors` para o perfil de
subagente. Confira o ID no host antes de mudar o arquivo. `agy models` lista
os IDs acessíveis no Antigravity. O launcher passa o ID concreto para a sessão
principal. Exiba o comando ou consulte `--format json` para auditar a resolução.
Somente informe `--unavailable` quando o host confirmar a indisponibilidade
do modelo. Uma falha da sessão é devolvida ao operador.

Em `plan`, o launcher pede sandbox `read-only` ao Codex e o modo `plan` a
Claude Code e Antigravity. Preserve o plano aprovado em um artefato do projeto
por um caminho com permissão de escrita. Passe o link ou caminho à sessão de
`execute`, junto com escopo, critérios de aceite e autoridade. Se a execução
encontrar uma decisão em aberto que afete o contrato, retorne ao planejamento.
Para uma revisão crítica, use a passagem automatizada ou abra outra sessão com
`plan` e entregue o diff e os critérios.

`--agent` com `--phase` usa a mesma escolha para orientar o modelo do agente.
O campo `host_selector` mantém a semântica do adapter para subagentes. `--launch`
abre uma sessão principal da CLI e o operador fornece o contrato ou handoff.
No Antigravity, a CLI aceita o modelo da sessão, enquanto o resolver segue
reportando `advisory` para materialização de subagentes. O Antigravity também
oferece seu [Orchestrator nativo](https://antigravity.google/docs/models),
que pode combinar Carbon e Hydrogen dentro do mesmo host conforme a conta.

## Fazer uma revisão cruzada

Ao terminar uma mudança de código, o orquestrador prepara o handoff de code
review e indica o host revisor. Codex revisa Claude Code e Antigravity. Claude
Code revisa Codex, com Antigravity como alternativa. A matriz completa, as
alternativas e a triagem das etapas estão no
[workflow de entrega](../workflows/delivery-orchestration.md#revisão-cruzada).

### Despachar e receber o parecer

Execute na raiz do projeto consumidor, com a CLI do revisor instalada e autenticada.
Use somente artefatos e evidências autorizados para o provedor indicado no
envelope. O revisor automático recebe a cópia do handoff e desses arquivos e
faz análise estática em uma sessão separada. Para investigação que precise de
arquivos adicionais, ferramentas ou reprodução, use a passagem manual.

Para uma entrega com `review/handoff.md`, `review/change.diff` e
`review/contract.md`, use o formato automático descrito no template. O hash
deve vir do snapshot registrado no handoff.

```bash
ruby ~/ai-agent-config/scripts/dispatch-review.rb \
  --handoff review/handoff.md \
  --artifact review/change.diff --sha256 "$REVIEW_ARTIFACT_SHA256" \
  --evidence review/contract.md
```

Sem `--apply`, o comando valida o handoff e imprime a rota sem chamar o
provedor. Acrescente `--apply` quando a passagem estiver autorizada. Repita
`--evidence` para outros arquivos de texto em escopo. Os arquivos juntos têm
limite de 256 KiB. `--timeout` ajusta o limite operacional, em segundos, com
padrão de 180.

Com `--apply`, o script cria `.review/pareceres/` e adiciona a regra
`/.review/pareceres/` ao `.gitignore` da raiz se ela ainda não existir,
preservando as entradas existentes. O nome padrão combina etapa, revisor
e hash da entrada.
`--report` é opcional e personaliza apenas o nome do JSON dentro dessa pasta.
O script devolve `review_received` com o caminho no campo `report` e
sinaliza `reused: true` se envelope, artefato, evidências, modelo e políticas
coincidirem. Para uma nova versão do artefato, o nome padrão preserva o
parecer anterior em outro arquivo.

Se houver falha, o comando devolve `manual_required`, o caminho do handoff e
um motivo, sem publicar um parecer novo. Para uma alternativa autorizada,
registre o motivo no envelope e passe o host indisponível em `--unavailable`,
com o revisor atualizado. O parecer pode conter bloqueantes e precisa ser
reconciliado antes da conclusão.

### Fazer a passagem manual

1. Salve o envelope no destino acordado para o projeto consumidor. Inclua o
   diff fixado ou os commits base e final, o contrato e as validações. Se o
   desenho mudou, inclua o handoff de architecture review. Se houve falha,
   inclua o de troubleshooting com as evidências disponíveis.
2. Para uma mudança feita pelo Claude Code, abra uma sessão nova do Codex a
   partir do diretório do projeto consumidor com as regras instaladas:

   ```bash
   ruby ~/ai-agent-config/scripts/resolve-model.rb \
     --runtime codex --agent code-reviewer --phase plan --launch
   ```

   Use o `--runtime` do handoff. Para architecture review, use `--agent
   architect`. Para troubleshooting, use `--agent software-engineer` e peça
   o workflow de diagnóstico no handoff.
3. Passe o caminho do envelope à sessão revisora. Exemplo: “Retome o handoff
   em `<caminho>`. Execute a etapa indicada e devolva o parecer com a versão
   analisada e as evidências.”
4. Salve o parecer em `.review/pareceres/` na raiz do projeto e informe o
   caminho ao orquestrador. Crie o diretório se faltar e garanta a regra
   `/.review/pareceres/` no `.gitignore` da raiz sem duplicá-la. Use um nome
   que identifique tarefa, etapa, revisor e versão. O orquestrador confere o
   parecer contra o envelope e o hash do artefato atual. Se houver correção,
   passe o handoff atualizado de volta ao revisor. Enquanto faltar um parecer
   obrigatório ou houver bloqueante, a revisão fica pendente.

## Exemplo de ponta a ponta

**Cenário ilustrativo:** um projeto precisa alterar uma operação de checkout.
Os textos abaixo são prompts para os hosts, não comandos de shell. Escopo,
contratos e critérios reais devem vir do projeto; não os invente para completar
um handoff.

1. **Codex, coordenação.** Peça: “Use `orchestrator` para identificar os owners
   necessários para esta alteração. Leia `agents/catalog.yml`, a policy de
   routing e os contratos selecionados. Preserve as restrições deste pedido.
   Produza a sequência de trabalho e handoffs; não altere arquivos nesta etapa.”
2. **Codex, descoberta e decisão.** Se escopo ou aceite estiverem indefinidos,
   passe a `product-manager`. Se houver decisão estrutural, passe a `architect`.
   Cada etapa entrega critérios, decisão e fonte verificável antes da próxima.
3. **Claude Code, implementação.** Leve o handoff `ready` para uma sessão nova e
   peça: “Atue como `software-engineer` segundo o contrato da biblioteca. Use
   apenas o escopo e a autoridade deste handoff. Implemente e valide os critérios
   informados; devolva arquivos alterados, testes e riscos restantes.”
4. **Antigravity, validação.** Leve o diff, critérios e um novo handoff para
   `tester`. Peça validação independente somente se houver sessão ou agente
   independente; trocar de papel na mesma conversa é autorrevisão. Se não houver
   despacho nativo, execute os contratos em sequência e registre cada handoff.
5. **Codex, revisão e fechamento.** Entregue diff e contrato a
   `code-reviewer` em sessão nova. Se Codex estiver indisponível, use Antigravity.
   O `orchestrator` reconcilia implementação, teste e review e devolve ao usuário
   pendências, evidências e decisão que dependa dele.

Um handoff deve usar [`templates/agent-handoff.md`](../templates/agent-handoff.md)
e cumprir o [protocolo](../agents/_shared/handoff-protocol.md): `task_id`, origem,
destino, status, objetivo, escopo, fora de escopo, autoridade e fonte, localização
do artefato, fatos, decisões, premissas, critérios, artefatos, questões abertas e
ação pedida. Se qualquer conteúdo necessário faltar, marque `blocked`; a mera
frase “escopo aprovado” não substitui o escopo. Um handoff nunca cria permissão
para produção, deploy ou mudança destrutiva.

## Existente e proposta

**Existente:** catálogo de oito agentes, contratos, routing, skills, workflows,
model resolver, adapters dos três hosts, instalação por links/blocos gerenciados,
protocolo de handoff e testes estruturais. Há [evidência histórica de sessões](../tests/session-results.md)
com subagentes em Codex e Claude Code e execução sequencial no Antigravity.

**Papéis no exemplo:** Antigravity entra como `tester` quando houver
validação independente a fazer. A política de revisão cruzada exige um host
autor e um revisor elegível. O projeto consumidor escolhe onde salvar os
handoffs entre sessões. O backend persistente guarda apenas fatos duráveis
solicitados explicitamente.
