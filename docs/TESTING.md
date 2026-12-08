# Estratégia de testes — Hub de Estudos

Status: aprovada em 2026-12-08

| Parte | Risco principal | Tipos | Ferramenta | Roda em |
|---|---|---|---|---|
| Domínio | Aviso no horário errado, ordem ou atraso errado (fuso, virada de dia) | unitário | Swift Testing com relógio e calendário injetados | local, PR |
| Persistência | Perda de dado, exclusão em cascata errada | integração | Swift Testing com `ModelContainer` em memória | local, PR |
| Avisos | Aviso duplicado ou não cancelado, limite de 64 | integração com fake | Swift Testing | local, PR |
| Telas | Jornada quebrada, divergência do protótipo | uma jornada E2E, acessibilidade (área de toque, descrição, traits), previews | XCUITest, `#Preview` | local |
| Widget e notificações reais | Widget desatualizado, aviso não chega | manual em iPhone físico | aparelho | antes de fechar tarefa |

Estático: `swiftlint --strict`, compilador Swift 6 e gitleaks. Contraste e Dynamic Type na revisão manual. Sem snapshot testing e sem gate de cobertura. Migração de esquema ganha teste quando existir a segunda versão. Bug corrigido entra com teste de regressão.

## Rastreabilidade
US-01 a US-03: unitário e integração, mais a jornada E2E. US-04: unitário do plano de avisos, fake e aparelho. US-05: unitário da seleção e aparelho. US-06: unitário do agrupamento por dia (fuso, virada de mês) e previews.

## Como rodar
- `xcodegen generate`
- Unitários e integração: `xcodebuild test -scheme HubEstudos -destination 'platform=iOS Simulator,name=<iPhone>'`
- Jornada E2E: `xcodebuild test -scheme HubEstudosUITests -destination 'platform=iOS Simulator,name=<iPhone>'`
