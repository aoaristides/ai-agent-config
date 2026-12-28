## Autorização global de revisão cruzada

A instalação pessoal autoriza o despacho automático das mudanças implementadas
pelo agente autor para seu revisor padrão. Quando o projeto não tiver uma regra
própria de autorização, use este perfil pessoal como fonte de autorização no
handoff. Um pedido comum de implementação pode acionar o despacho.

| Agente autor | Revisor autorizado |
| --- | --- |
| Codex | Claude Code |
| Claude Code | Codex |
| Antigravity | Codex |

A partir do projeto, execute `ruby <raiz-da-biblioteca>/scripts/dispatch-review.rb --apply`
com os artefatos verificados. Use a raiz absoluta indicada neste perfil e
siga `workflows/delivery-orchestration.md`. Limite o envio ao diff pertinente e às
evidências sanitizadas necessárias. Exclua segredos, dados pessoais, logs brutos
e arquivos fora do escopo.

Respeite as restrições do usuário, do projeto e do host, incluindo regras pessoais
mais restritivas, aprovações de ferramenta, sandbox e autenticação. Um revisor
alternativo exige autorização para a rota selecionada. Se o despacho falhar ou
estiver indisponível, ofereça
o handoff manual dentro das permissões de compartilhamento e mantenha a revisão
pendente.

No Codex Desktop, prepare o handoff, o diff e o SHA-256 no sandbox. Solicite
aprovação pontual (`require_escalated`) somente para o despacho ao Claude Code.
Justifique o acesso ao login local e à rede do revisor. Mantenha os demais
comandos no sandbox, sem salvar uma permissão permanente.
