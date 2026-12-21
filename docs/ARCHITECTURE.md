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

## Aba Cartões

Status: provisório, pendente de revisão (2026-12-21)

As linhas desta seção se somam às partes acima; o status da aba Prazos não muda.

| Parte | Responsabilidade | Tecnologia | Depende de |
|---|---|---|---|
| SM-2 | Próximo agendamento a partir do estado e da resposta; fila de estudo | Swift puro em `Shared/`, relógio e calendário injetados | - |
| Importação | Ler, validar e aplicar o arquivo | `Codable`, `fileImporter` | Persistência, `Library` |
| Persistência | Cartão, `SchemaV2`, migração e cópia de segurança | SwiftData | - |
| Telas | Baralhos, sessão de estudo, resultado da importação | SwiftUI | SM-2, `Library` |

### SM-2
Regra do [SM-2 original](https://super-memory.org/english/ol/sm2.htm). Estado por cartão: fator de facilidade (EF), repetições seguidas, intervalo em dias e próximo dia.

- EF inicial 2,5 e mínimo 1,3, guardado como inteiro em centésimos (250 e 130) para não haver erro de ponto flutuante.
- Notas: "Errei" 2, "Difícil" 3, "Bom" 4, "Fácil" 5.
- Nota 3 ou maior: `EF' = max(1,3; EF + 0,1 - (5 - q) * (0,08 + (5 - q) * 0,02))`, ou seja, -0,14, 0 e +0,10. Repetições sobem 1. Intervalo: 1 dia na primeira, 6 na segunda, depois `intervalo anterior * EF'` arredondado para cima.
- Nota abaixo de 3: repetições voltam a 0, intervalo 1 dia, EF não muda.
- Próximo dia = início do dia de hoje + intervalo, pelo calendário injetado. O cartão está para hoje quando nunca foi estudado ou o próximo dia é menor ou igual a agora.
- Sessão: vencidos do mais antigo ao mais novo, depois os novos na ordem do arquivo. Só a primeira resposta do dia altera o estado; nota abaixo de 4 volta ao fim da fila até receber 4 ou 5.

### Importação
1. Ler o arquivo (acesso com escopo de segurança) e validar tudo conforme [API.md](API.md), sem gravar.
2. Aplicar por `Library` em um único `save`: busca por `cardID`, atualiza conteúdo de quem existe e insere o resto. Falha faz `rollback`. "Atualizado" no resultado é quem mudou frente, verso ou disciplina; só mudar de posição conta como inalterado. A posição é o índice do cartão no arquivo inteiro.

O upsert automático de atributo único do SwiftData não é usado, porque sobrescreveria o progresso. Cartão importado não reagenda avisos nem muda o widget.

### SchemaV2 e migração
- `SchemaV1` fica congelado. `SchemaV2` (2.0.0) declara `Subject`, `Deadline` e `Card`; `Subject` ganha a relação `cards`. Os `typealias` e a conformidade `Dated` passam a apontar para o V2.
- `SchemaMigrationPlan` com um estágio leve V1 para V2: só acrescenta entidade e relação vazia.
- O arquivo continua `Prazos.store` no mesmo App Group. Outro nome abriria um banco vazio.
- Antes da primeira abertura em V2, o app copia `Prazos.store`, `-wal` e `-shm` para `backup-v1/`, ao lado do banco no App Group (`-wal` e `-shm` só se existirem; copia para pasta temporária e renomeia; não sobrescreve cópia existente). Sem `Prazos.store` (instalação nova), não há cópia e o banco é criado direto em V2. A migração só é bloqueada quando há banco V1 e a cópia não se completa.
- Só o app migra. Depois de abrir em V2 ele grava a versão do esquema no `UserDefaults` do grupo; o widget só abre o banco quando essa versão for 2 e, antes disso, mostra "Abra o app para carregar.". Logo após gravar a versão, o app chama `WidgetCenter.shared.reloadAllTimelines()`, para o widget não ficar nessa mensagem até a virada do dia.
- Se abrir ou migrar falhar, o app mostra o erro atual e nunca apaga nem recria o banco.
- Não há migração de volta. Ver [DATA.md](DATA.md).

### Riscos
- Perder os prazos já no iPhone: coberto pela cópia, pelo teste de migração e pela verificação no aparelho. Não desinstalar o app: isso apaga o App Group.
- IDs trocados pelo script duplicam cartões e deixam o progresso nos antigos (ver [API.md](API.md)).
