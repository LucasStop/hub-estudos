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
| T06 | Cartões: baralhos | US-09, US-11 | padrão, nada para hoje, vazio | [claro](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=16-1151), [escuro](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=16-2633), [claro nada para hoje](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=16-1312), [escuro nada para hoje](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=16-2735), [claro vazio](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=16-1471), [escuro vazio](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=16-2838) | implementada | | código pronto, aguarda aprovação |
| T07 | Sessão de estudo | US-10 | frente, verso | [claro frente](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=16-1565), [escuro frente](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=16-2892), [claro verso](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=16-1665), [escuro verso](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=16-2932) | implementada | | tela cheia, sem abas; código pronto, aguarda aprovação |
| T08 | Fim da sessão | US-10 | padrão | [claro](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=16-1783), [escuro](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=16-2990) | implementada | | código pronto, aguarda aprovação |
| T09 | Resultado da importação | US-07, US-08 | padrão | [claro](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=16-1878), [escuro](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=16-3023) | implementada | | escolha do arquivo usa o seletor do sistema, sem protótipo; código pronto, aguarda aprovação |
| T10 | Erro de arquivo | US-11 | erro (ID repetido) | [claro](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=16-2047), [escuro](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=16-3100) | implementada | | os demais erros de [API.md](../docs/API.md) mudam só o texto; código pronto, aguarda aprovação |
| T11 | Excluir disciplina com cartões | US-09 | com entregas e cartões, só cartões | [claro](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=16-2228), [escuro](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=16-3181), [claro só cartões](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=16-2339), [escuro só cartões](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=16-3292) | implementada | | acrescenta estados à T03; código pronto, aguarda aprovação |
| T12 | Prazos: entregas concluídas | US-03 | recolhida, aberta, só concluídas | [claro](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=37-1150), [escuro](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=37-1424) | implementada | 2026-12-22 | ordem pela data de entrega; o calendário segue só com as abertas |
| T13 | Widget interativo | US-05 | padrão | [claro](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=37-1407), [escuro](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=37-1681) | aprovada | 2026-12-22 | área de toque 44x36, abaixo de 44x44 para caberem três linhas; falta conferir no iPhone |

Capturas da implementação em [screenshots/](screenshots/). Diferenças do protótipo em T03: linhas sem seta (renomear disciplina não está no PRD). T02 ganhou o atalho "Gerenciar disciplinas", para o primeiro cadastro não travar.

Protótipos de T06 a T11 na página "Cartões - telas (claro e escuro)" do Figma, com capturas `proto-t*.png` em [screenshots/](screenshots/) (as demais capturas são da implementação). O código existe antes da aprovação, a pedido do pacote de trabalho; o status só muda com a revisão do Lucas.

Estados: padrão, vazio, carregando, erro (marcar os que se aplicam e foram prototipados).
Status: rascunho, em revisão, aprovada, implementada.

## Fluxos

| Fluxo | Telas | Protótipo navegável | Status |
|---|---|---|---|
| Cadastrar e acompanhar prazos | T01, T02, T03, T05 | [Figma](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=6-1698) | aprovada |
| Importar e estudar cartões | T06 a T11 | sem protótipo navegável; [seção clara](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=16-1150), [seção escura](https://www.figma.com/design/RYB6BIonY9mpivgmOJ0Qs0?node-id=16-2632) | implementada |
