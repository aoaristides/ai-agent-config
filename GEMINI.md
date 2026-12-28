# Contexto para Antigravity

Ao trabalhar neste repositório, leia `AGENTS.md`, `core/kernel.md` e
`context-index.md`; carregue somente os módulos pertinentes à tarefa.
Este arquivo não configura o Gemini CLI, que está fora do escopo suportado.

A configuração pessoal do Antigravity está em `~/.gemini/GEMINI.md`, e suas
skills em `~/.gemini/config/skills/`. Não exclua esses caminhos ao remover
integrações antigas do Gemini CLI. Este arquivo local não substitui a regra
global nem certifica seu carregamento; confira as leituras na sessão real.

## Autorização de revisão cruzada

Neste repositório, o Antigravity está autorizado a enviar automaticamente ao
Codex o diff das mudanças que implementar e as evidências sanitizadas
necessárias à revisão cruzada, conforme `workflows/delivery-orchestration.md`.
Limite o envio aos arquivos e trechos pertinentes à tarefa. Exclua segredos,
dados pessoais e logs brutos.

Se o despacho falhar, ofereça o handoff manual e mantenha a revisão pendente.
