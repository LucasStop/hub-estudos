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

## Riscos
- App Group e widget com a assinatura gratuita: validar no iPhone antes das telas.
- Instalação direta pelo Xcode, que expira em 7 dias. TestFlight fica para depois, se o app entrar em uso.
