# Workflow: orquestração de entrega

1. Defina objetivo, escopo, restrições, autoridade e critério de conclusão.
2. Selecione o owner inicial pela policy de routing; não monte pipeline completo.
3. Decomponha apenas nas fronteiras de ownership que realmente existirem.
4. Para cada fronteira, produza handoff mínimo e verificável.
5. Acompanhe estados `ready`, `blocked` e `review_requested` sem substituir o
   trabalho do especialista.
6. Exija evidência proporcional ao risco antes de avançar ou encerrar.
7. Consolide resultado, decisões humanas pendentes e riscos restantes.

## Revisão cruzada

### Escolha do host

Use uma sessão nova no host revisor. Registre quem efetivamente produziu a
mudança, mesmo que o orquestrador ou o operador esteja em outro host.

| Host autor | Host revisor padrão | Alternativa |
| --- | --- | --- |
| `codex` | `claude` | `antigravity` |
| `claude` | `codex` | `antigravity` |
| `antigravity` | `codex` | `claude` |

Se a mudança tiver mais de um host autor, use um que não tenha contribuído.
Registre a alternativa usada e o motivo quando o padrão estiver indisponível
ou impedido pela política do projeto. Se não houver host elegível com acesso
autorizado, publique o estado `blocked`. Se a autoria for desconhecida, confirme
com o operador antes de escolher o revisor.

### Escolha das etapas

| Gatilho | Owner e workflow | Evidência para o parecer |
| --- | --- | --- |
| Toda mudança de código, inclusive testes, migrations e configuração que afete comportamento | `code-reviewer` — `workflows/code-review.md` | Diff completo, objetivo, contratos, critérios de aceite e validações disponíveis |
| Mudança que afete o desenho, como fronteiras, contratos públicos, integrações, modelo de dados, consistência ou operação | `architect` — `workflows/architecture-review.md` | Desenho atual e proposto, decisões afetadas, restrições e NFRs conhecidos |
| Falha concreta na implementação, em teste, na execução ou em operação | `software-engineer` — `workflows/incident-debug.md` | Sintoma, impacto conhecido, comportamento esperado, ambiente, reprodução ou evidências sanitizadas |

Faça a triagem de arquitetura para toda mudança e registre a justificativa.
O code reviewer pode identificar um impacto que exija abrir essa etapa depois.
Troubleshooting pode começar antes de existir um diff final. Preserve o code
review como etapa obrigatória da mudança que resultar do diagnóstico. Os
workflows e as skills aplicáveis vêm do catálogo e do contrato de cada owner.

### Passagem e conclusão

1. Prepare o envelope de `templates/agent-handoff.md` para cada etapa acionada.
   Use `review_requested` quando o envelope estiver completo e `blocked` se
   faltar contexto, acesso autorizado ou host elegível. Registre a rota e o
   estado de cada etapa separadamente.
2. Confirme host, autoridade e artefato antes da passagem. Se o envio ao
   provedor estiver autorizado, use `scripts/dispatch-review.rb --apply` a partir
   da raiz do projeto consumidor com o envelope, o artefato fixo e as evidências
   necessárias, sem segredos, dados pessoais ou logs brutos. Use a passagem
   manual quando faltar autorização, a etapa exigir ferramentas adicionais ou
   o despacho retornar `manual_required`. Entregue ao operador o host, o
   owner, o caminho do mesmo handoff e o motivo. O operador abre uma sessão
   revisora e entrega o envelope. Revise e diagnostique em modo somente leitura,
   com as verificações autorizadas pelo projeto e pelo host.
3. Guarde os pareceres em `.review/pareceres/` na raiz do projeto consumidor.
   Ao preparar o destino, garanta a regra `/.review/pareceres/` no
   `.gitignore` da raiz. Preserve as demais regras, crie o arquivo se faltar
   e evite duplicar a entrada. O dispatcher faz isso no modo `--apply`.
   No despacho automático, deixe o script criar a pasta e escolher o nome do
   JSON por etapa, host revisor e hash da entrada. Use o campo `report` de
   `review_received` para localizar o arquivo. Se passar `--report`, o script
   usa apenas o nome do arquivo dentro da pasta padrão.
   No handoff manual, crie a mesma pasta se necessário e verifique que ela e
   `.review/` são diretórios da raiz do projeto, sem links simbólicos. Garanta
   a regra no `.gitignore` antes de gravar o parecer. Combine
   um nome JSON que identifique a tarefa, a etapa, o revisor e a versão do
   artefato, sem sobrescrever pareceres anteriores. Quem recebe o parecer o
   salva ali e informa o caminho ao orquestrador. Se o destino estiver
   indisponível, mantenha a etapa pendente e explique o impedimento.
   Confira o host, a etapa, a referência e o hash do artefato atual e leia os
   achados e a evidência. O estado `review_received` confirma o retorno do
   parecer automático. A decisão de aceite continua com o orquestrador
   e depende dos achados. Falha, timeout ou resultado inválido deixam a etapa
   pendente, sem tentar outro provedor
   silenciosamente. Para usar o host alternativo, registre a indisponibilidade
   e atualize o handoff conforme a matriz.
   Encaminhe os bloqueantes ao implementador autorizado e as decisões críticas
   ao responsável humano. Se a correção modificar o código, solicite novo code
   review do artefato atualizado. Reabra o architecture review ou o
   troubleshooting quando a correção afetar as conclusões dessas etapas.
4. Conclua com o parecer do code review referente à versão atual, as evidências
   das etapas acionadas e os bloqueantes resolvidos, incluindo falhas que
   impeçam o aceite. Enquanto a revisão aguarda passagem ou retorno, reporte
   implementação e validações feitas com a revisão ainda pendente. Um parecer
   sobre outra versão ou uma autorrevisão não satisfaz a etapa.

## Saída mínima

Rota, owners, dependências, handoffs, estado atual e evidência de conclusão.
