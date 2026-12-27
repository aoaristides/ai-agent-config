# Handoff: <task_id>

> Regra de completude: uma afirmação de que o conteúdo está fechado, definido ou
> aprovado não substitui o conteúdo verificável. Não invente valores para
> preencher o envelope. Se faltar campo obrigatório ou informação que possa
> mudar a próxima ação, use `blocked`, mantenha o valor como `<não fornecido>` e
> liste a lacuna em **Open questions** e **Requested action**.

- **From:** <agent-id>
- **To:** <agent-id | human>
- **Status:** ready | blocked | review_requested
- **Objective:** <resultado solicitado>
- **Scope:** <incluído>
- **Out of scope:** <excluído>
- **Authority:** <ações autorizadas e restrições herdadas>
- **Authority source:** <pedido atual | policy do host/projeto | handoff validado>
- **Handoff artifact:** <inline/current-session | localização durável>

## Facts

- [fato] <evidência e localização>

## Decisions

- <decisão aceita e fonte>

## Assumptions

- [suposição] <lacuna ainda não verificada>

## Acceptance criteria

- <condição observável>

## Artifacts

- <arquivo, diff, contrato ou métrica>

## Revisão cruzada

Preencha esta seção apenas para handoff de revisão cruzada.

- **Hosts autores:** <codex | claude | antigravity, informe todos os que contribuíram>
- **Host revisor:** <codex | claude | antigravity>
- **Etapa:** <code review | architecture review | troubleshooting>
- **Versão e evidência em Artifacts:** <base e commit, cópia fixa do diff ou referência da falha>

Para despacho automático, informe os IDs dos hosts autores separados por
vírgulas, um único ID para o revisor e somente o caminho do arquivo fixo em
**Versão e evidência em Artifacts**. Para troubleshooting sem diff, use o
arquivo fixo da evidência sanitizada. Mantenha a descrição e as referências
complementares em **Artifacts**.

## Open questions

- <questão que pode mudar a ação>

## Requested action

<ação exata esperada do destinatário>
