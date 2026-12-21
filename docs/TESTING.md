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
- Script de cartões: `python3 -m unittest discover -s scripts -v`

## Aba Cartões

Status: provisório, pendente de revisão (2026-12-21)

| Parte | Risco principal | Tipos | Ferramenta | Roda em |
|---|---|---|---|---|
| SM-2 | Intervalo ou EF errado, virada de dia, fuso | unitário | Swift Testing com relógio e calendário injetados | local, PR |
| Importação | Progresso perdido, gravação parcial, arquivo inválido aceito | unitário (validação) e integração | Swift Testing com `ModelContainer` em memória | local, PR |
| Persistência | Prazos perdidos na migração | migração em arquivo | Swift Testing com store em pasta temporária | local, PR |
| Telas | Jornada quebrada | jornada E2E (importar, estudar, ver o resultado), previews | XCUITest, `#Preview` | local |
| Aparelho | Migração real, escolher arquivo no app Arquivos | manual | iPhone | antes de fechar tarefa |
| Script gerador | Leitura fora da pasta, injeção via nota, ID perdido ou JSON fora do contrato | unitário e CLI com fake | `unittest` (Python stdlib) com fixtures fictícias e `claude` falso injetado | local |

A jornada usa `-importFile <caminho>` (só em DEBUG e com `-memoryStore`) no lugar do seletor de arquivos, que o XCUITest não controla. Escolher o arquivo no seletor é verificação manual no iPhone. As capturas saem como anexos do teste (`xcresulttool export attachments`).

### Casos obrigatórios
- SM-2, cartão novo: Bom, Bom, Bom, Fácil, Difícil, Errei resulta em intervalos 1, 6, 15, 39, 96, 1 e EF 250, 250, 250, 260, 246, 246.
- SM-2: EF não passa abaixo de 130; resposta às 23:59 e às 00:01 cai em dias diferentes; às 23:59 o cartão de amanhã ainda não está para hoje; mudar de fuso não altera o instante gravado em `nextReview`, só o dia calculado nas respostas seguintes.
- Importação: reimportar mantém EF, repetições, intervalo e próximo dia; cartão ausente permanece; troca de disciplina; disciplina com acento ou caixa diferente não duplica; cada erro da tabela de [API.md](API.md) deixa o banco intacto.
- Exclusão de disciplina remove cartões e entregas dela e de nenhuma outra.

### Migração V1 para V2
`Store.container` passa a aceitar a URL do arquivo para o teste. O teste cria o banco com `SchemaV1` em pasta temporária (duas disciplinas, entregas abertas e concluídas), fecha, reabre com `SchemaV2` e o plano, e confere contagens, `uuid`, título, data, `isDone`, nome, `colorIndex` e o vínculo entrega e disciplina. Depois insere um cartão e confere que a cópia em `backup-v1/` abre com `SchemaV1`. Outros casos: sem banco anterior, cria em V2 sem cópia; com banco V1 e cópia que falha, não migra.

No iPhone, antes de fechar a tarefa: anotar os prazos, instalar por cima da versão atual (sem desinstalar) e conferir a lista, o calendário e o widget, que deve sair de "Abra o app para carregar." logo após abrir o app.

## Rastreabilidade dos Cartões
US-07, US-08 e US-11: unitário e integração. US-09: integração e previews. US-10: unitário do SM-2 e da fila, mais a jornada E2E.
