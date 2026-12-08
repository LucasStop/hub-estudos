# Inventário de telas — Hub de Estudos

Fluxo e regras em [README.md](README.md). Tela só vai para desenvolvimento com status `aprovada`.

| ID | Tela / fluxo | História (PRD) | Estados prototipados | Protótipo | Status | Aprovada em | Notas |
|---|---|---|---|---|---|---|---|
| B00 | Identidade visual: logo ou ícone, paleta e tipografia (`DESIGN.md` §1 e `brand/`) | todas | ícone do app | [brand/b00-opcoes.html](brand/b00-opcoes.html) | aprovada | 2026-12-08 | opção C (cartão marcado) entre 3 |
| T01 | Prazos: lista de entregas | US-03, US-04 | padrão, sem permissão de aviso, vazio | [Figma](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=6-3) | implementada | 2026-12-08 | |
| T02 | Nova entrega ou editar (sheet) | US-02 | padrão, erro | [Figma](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=6-593) | implementada | 2026-12-08 | |
| T03 | Disciplinas | US-01 | padrão, vazio, confirmação de exclusão | [Figma](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=6-631) | implementada | 2026-12-08 | |
| T04 | Widget de próximos prazos | US-05 | padrão, vazio | [Figma](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=6-681) | implementada | 2026-12-08 | |
| T05 | Prazos: calendário | US-06 | dia com entrega, claro e escuro | [Figma](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=6-336) | implementada | 2026-12-08 | alternador Lista/Calendário dentro de Prazos |

Capturas da implementação em [screenshots/](screenshots/). Diferenças do protótipo em T03: linhas sem seta (renomear disciplina não está no PRD). T02 ganhou o atalho "Gerenciar disciplinas", para o primeiro cadastro não travar.

Estados: padrão, vazio, carregando, erro (marcar os que se aplicam e foram prototipados).
Status: rascunho, em revisão, aprovada, implementada.

## Fluxos

| Fluxo | Telas | Protótipo navegável | Status |
|---|---|---|---|
| Cadastrar e acompanhar prazos | T01, T02, T03, T05 | [Figma](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=6-1698) | aprovada |
