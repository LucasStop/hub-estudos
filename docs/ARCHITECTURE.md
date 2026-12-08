# Arquitetura — Hub de Estudos

Status: aprovada em 2026-12-08

Cobre a aba Prazos. Cartões e Inglês entram aqui antes de ganharem código.

## Partes

| Parte | Responsabilidade | Tecnologia | Depende de |
|---|---|---|---|
| Telas | Aba Prazos, formulários, estados | SwiftUI (iOS 17+) | Domínio, Persistência |
| Domínio | Ordenação, atraso, validação, plano de avisos | Swift puro | - |
| Persistência | Disciplina e Entrega | SwiftData com `VersionedSchema`, em App Group | - |
| Avisos | Agendar e cancelar notificações locais | `UNUserNotificationCenter` atrás de protocolo | Domínio |
| Widget | Próximas 3 entregas | WidgetKit | Persistência, Domínio |

## Fluxo
Salvar, editar, concluir ou excluir grava no SwiftData, recalcula os avisos e recarrega o widget.

## Decisões
- Sem rede, conta ou servidor: os dados ficam no aparelho.
- App e widget compartilham o banco por App Group.
- O iOS guarda no máximo 64 notificações pendentes: a cada mudança e abertura do app, reagenda só as 64 mais próximas.
- Projeto gerado por XcodeGen (`project.yml`).
- Toda escrita passa por `Library`, que salva, reagenda os avisos e recarrega o widget.
- O banco é o arquivo `Prazos.store` no App Group.
- O time de assinatura fica em `Config/Local.xcconfig`, fora do git.

## Riscos
- App Group e widget com a assinatura gratuita: validado no iPhone em 2026-12-08.
- Instalação direta pelo Xcode, que expira em 7 dias. TestFlight fica para depois, se o app entrar em uso.
