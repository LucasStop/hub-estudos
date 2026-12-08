# Hub de Estudos

Contexto do projeto para a CLI de IA. Regras globais em `~/.claude/CLAUDE.md` valem; aqui só o específico do repo. `CLAUDE.md` e `GEMINI.md` são symlinks para este arquivo.

## O que é
App iOS com três abas (Prazos, Cartões e Inglês) e banco compartilhado em SwiftData. O teleprompter não entra aqui (fica no repo separado `teleprompter-meta`).
Perfil: monolito · Stack: Swift (SwiftUI, XcodeGen) (ver `.projeto.yml`)

## Documentação (ler antes de mexer)
- [docs/PRD.md](docs/PRD.md): problema, histórias e critérios de aceite
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md): partes do sistema e decisões (ADR em docs/adr/)
- [docs/TESTING.md](docs/TESTING.md): quais testes valem para cada parte e como rodar
- [DESIGN.md](DESIGN.md): design system
- [design/telas.md](design/telas.md): inventário de telas e aprovação
- [docs/API.md](docs/API.md): contrato da API (OpenAPI), convenções de erro e versionamento
- [docs/DATA.md](docs/DATA.md): entidades, migrações, retenção e backup

## Regras de fluxo
- Mudança de comportamento atualiza PRD/ARCHITECTURE/TESTING no mesmo PR.
- Teste no nível certo conforme `docs/TESTING.md`; bug corrigido ganha teste de regressão.
- Estratégia de testes e arquitetura precisam de "aprovado em AAAA-MM-DD" (Lucas) antes da implementação.
- Perfil monólito: tela só é implementada com protótipo `aprovada` em `design/telas.md`. Sem aprovação, parar e pedir.
- Componente ou token novo entra no `DESIGN.md` antes ou junto da tela.
- Contrato e dados: endpoints em `docs/API.md` (mesmo que só a própria UI consuma), migrações reversíveis e `docs/DATA.md` atualizado.
- Mantenha fronteiras por módulo (domínio, persistência, web) mesmo no mesmo deploy; regra de negócio não mora em controller nem em componente.

## Comandos
- Instalar: `brew install xcodegen swiftlint && xcodegen generate`
- Assinar no aparelho: criar `Config/Local.xcconfig` com `DEVELOPMENT_TEAM = <id>` e marcar o App Group uma vez no Xcode, nos dois targets
- Testes: `xcodebuild test -scheme HubEstudos -destination 'platform=iOS Simulator,name=<iPhone>'`
- E2E: `xcodebuild test -scheme HubEstudosUITests -destination 'platform=iOS Simulator,name=<iPhone>'`
- Lint: `swiftlint --strict`

## Convenções
- Swift 6, SwiftUI, alvo iOS 17+; `project.yml` é a fonte e `.xcodeproj` não se edita à mão.
- Regra pura em `Shared/Planner.swift`; escrita só por `Library`; efeito de sistema atrás de protocolo.
- Toda `View` tem `#Preview`; dados de exemplo em `HubEstudos/PreviewData.swift`.
- Depois de build ou instalação, apagar `build.noindex/`.

## Notas do projeto
- Brief do projeto: [docs/brief.md](docs/brief.md).
- Decisões registradas: [docs/decisoes.md](docs/decisoes.md).
- Alvo: iOS 17+.
- Testar em dispositivo físico antes de fechar tarefa.
- Teleprompter não entra neste repo (fica em `teleprompter-meta`).
