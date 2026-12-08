# PRD — Hub de Estudos

App iOS único com três abas (Prazos, Cartões e Inglês) e banco compartilhado em SwiftData.

## Problem Statement
Gerenciar prazos acadêmicos, estudar cartões e treinar pitch em inglês em ferramentas separadas fragmenta a rotina de estudo no iPhone.

## Solution
App iOS em SwiftUI com SwiftData compartilhado reunindo Prazos (com WidgetKit e notificações 48h e 24h antes), Cartões (SM-2 a partir de JSON) e Inglês (gravação e transcrição com Speech e AVFoundation).

## User Stories
Fatia da semana 3: aba Prazos. Cartões e Inglês ganham histórias no início das semanas 5 e 7.

| ID | História | Critério de aceite (dado / quando / então) |
|---|---|---|
| US-01 | Como estudante, quero cadastrar disciplinas, para agrupar entregas | Dado um nome não vazio, quando salvo, então a disciplina fica disponível no cadastro de entrega. Excluir uma disciplina com entregas pede confirmação e remove as entregas junto. |
| US-02 | Como estudante, quero cadastrar uma entrega | Dados título, disciplina, data e hora, quando salvo, então ela aparece na lista. Sem título ou disciplina, o formulário mostra o erro e não salva. |
| US-03 | Como estudante, quero ver o que vence primeiro | Dadas entregas abertas, quando abro a aba, então vejo ordenadas por data, com as atrasadas identificadas por texto e ícone. Posso concluir, editar e excluir. Sem entregas, há estado vazio com atalho para cadastrar. |
| US-04 | Como estudante, quero ser avisado 48h e 24h antes | Dada uma entrega futura e permissão concedida, quando salvo, então os avisos ainda no futuro são agendados. Editar reagenda; concluir ou excluir cancela. Sem permissão, a tela informa que não haverá aviso. |
| US-05 | Como estudante, quero um widget com os próximos prazos | Dado o widget na tela, quando altero uma entrega, então ele mostra as próximas 3 abertas; sem entregas, informa que não há prazos. |
| US-06 | Como estudante, quero ver os prazos num calendário | Dado o alternador Lista/Calendário, quando escolho Calendário, então vejo o mês com os dias que têm entrega marcados; ao tocar num dia, vejo as entregas dele, ou a informação de que não há nenhuma. |

## Implementation Decisions
- Plataforma e stack: iOS 17+, SwiftUI, SwiftData, WidgetKit, Speech, AVFoundation
- Partes do sistema: ver [ARCHITECTURE.md](ARCHITECTURE.md).
- Decisões técnicas e de produto: ver [decisoes.md](decisoes.md).

## Design Decisions
- Design system: [../DESIGN.md](../DESIGN.md). Telas e aprovação: [../design/telas.md](../design/telas.md).
- <PREENCHER: decisões de experiência: plataforma, tema claro/escuro, idiomas>

## Testing Decisions
- Estratégia e matriz por parte: [TESTING.md](TESTING.md).
- <PREENCHER: o que torna um bom teste aqui, módulos que merecem teste mais pesado>

## Out of Scope
- Teleprompter (repo separado `teleprompter-meta`); importar de calendário ou texto colado e Live Activity (v2); gerar cartões das notas em lote dentro do app (v2); feedback de gramática/vocabulário e histórico de evolução (v2).

## Further Notes
- Marcos: Semana 3 (aba de prazos no iPhone com widget), Semana 5 (cartões com notas reais), Semana 7 (inglês com gravação e transcrição). Pronto quando: Hub instalado no iPhone com widget; flashcards gerados de notas reais; coach grava, transcreve e corrige.
