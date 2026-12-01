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
- Dev: `xcodebuild -scheme <PREENCHER: scheme> -destination 'platform=macOS' build` (painel na porta 3000, site na 3001)
- Build: `xcodebuild -scheme <PREENCHER: scheme> -configuration Release build`
- Testes: `xcodebuild test -scheme <PREENCHER: scheme> -destination 'platform=macOS'` · E2E: `xcodebuild test -scheme <PREENCHER: scheme de UI tests> -destination 'platform=macOS'`
- Lint/typecheck: `swiftlint --strict`

## Convenções
- Swift <PREENCHER: versão> + SwiftUI (AppKit/UIKit onde preciso); projeto gerado por XcodeGen (`project.yml` é a fonte, `.xcodeproj` não se edita à mão); alvo <PREENCHER: macOS 14+ | iOS 17+>.
- Lógica em ViewModels/serviços testáveis, sem dependência de SwiftUI; efeitos de sistema (arquivo, processo, rede) atrás de protocolo para trocar por fake nos testes.
- Estrutura: `<App>/` (código), `<App>Tests/`, `<App>UITests/`, `project.yml`, `design/`.
- Depois de build/release, apagar `build.noindex/` e DerivedData; o app instalado fica só em `~/Applications/<App>.app`.
- Distribuição: <PREENCHER: sem assinatura (uso pessoal) | notarização>.
- <PREENCHER: convenções específicas deste projeto>

## Notas do projeto
- Brief do projeto: [docs/brief.md](docs/brief.md).
- Decisões registradas: [docs/decisoes.md](docs/decisoes.md).
- Alvo: iOS 17+.
- Testar em dispositivo físico antes de fechar tarefa.
- Teleprompter não entra neste repo (fica em `teleprompter-meta`).
