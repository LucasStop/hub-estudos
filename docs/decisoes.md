# Decisões

- 2026-11-30: Prazos, cartões e inglês viram um único app iOS com três abas e um banco compartilhado (SwiftData), em vez de três apps soltos.
- 2026-11-30: O teleprompter não entra neste app; fica no repositório separado já existente `teleprompter-meta`.
- 2026-11-30: Os cartões são gerados fora do app, por um script na máquina que lê as notas e chama o Claude Code em modo headless (`claude -p`). O app só estuda, sem custo de API.
- 2026-11-30: iOS: testar sempre em dispositivo físico antes de fechar uma tarefa.
- 2026-12-08: Instalação direta no iPhone, sem TestFlight por enquanto. Se o app ficar bom e entrar em uso, publicar pela conta de desenvolvedor de um amigo.
- 2026-12-08: Identidade aprovada: ícone C (cartão marcado), terracota #C2410C, fonte e cores semânticas do sistema.
- 2026-12-08: Telas T01 a T05 aprovadas em claro e escuro: lista com próxima entrega em destaque, calendário dentro da aba Prazos e componentes nativos do iOS.
- 2026-12-08: Spike no iPhone aprovado: app e widget compartilham o banco SwiftData pelo App Group com a assinatura gratuita, e o widget atualiza após cadastro. O grupo precisa ser marcado uma vez no Xcode (Signing & Capabilities) nos dois targets, porque o xcodebuild não o registra.
