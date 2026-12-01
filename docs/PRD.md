# PRD — Hub de Estudos

App iOS único com três abas (Prazos, Cartões e Inglês) e banco compartilhado em SwiftData.

## Problem Statement
Gerenciar prazos acadêmicos, estudar cartões e treinar pitch em inglês em ferramentas separadas fragmenta a rotina de estudo no iPhone.

## Solution
App iOS em SwiftUI com SwiftData compartilhado reunindo Prazos (com WidgetKit e notificações 48h e 24h antes), Cartões (SM-2 a partir de JSON) e Inglês (gravação e transcrição com Speech e AVFoundation).

## User Stories
Cada história tem critério de aceite, que vira teste (ver [TESTING.md](TESTING.md), seção Rastreabilidade).
Se a história envolve tela, ela aparece em [../design/telas.md](../design/telas.md).

| ID | História | Critério de aceite (dado / quando / então) |
|---|---|---|
| US-01 | Como <papel>, quero <ação>, para <benefício> | Dado <contexto>, quando <ação>, então <resultado> |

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
- Marcos: Semana 3 (aba de prazos no iPhone com widget), Semana 5 (cartões com notas reais), Semana 7 (inglês com gravação e transcrição). Pronto quando: Hub no iPhone via TestFlight com widget; flashcards gerados de notas reais; coach grava, transcreve e corrige.
