# Dados — Hub de Estudos

Modelo de dados, migrações e ciclo de vida da informação. Ligado a [ARCHITECTURE.md](ARCHITECTURE.md) (parte Persistência) e a [TESTING.md](TESTING.md) (testes de integração e migração).

Status: provisório, pendente de revisão (2026-12-21)

`SchemaV1` é o que está instalado no iPhone. `SchemaV2`, da aba Cartões, tem telas no código e ainda não foi instalado no iPhone.

## 1. Armazenamento
- Banco: SwiftData (SQLite), arquivo `Prazos.store` no App Group `group.br.com.lucasstopinski.HubEstudos`, compartilhado por app e widget. Sem servidor e sem cache ou fila. O arquivo JSON importado não é guardado.
- Ambientes: desenvolvimento no simulador; testes com banco em memória (o de migração, em pasta temporária); uso real no iPhone, instalado pelo Xcode.

## 2. Entidades

| Entidade | Desde | Responsabilidade | Chave | Campos | Relações | Dado pessoal? |
|---|---|---|---|---|---|---|
| `Subject` | V1 | Disciplina e baralho | interna do SwiftData | `name`, `colorIndex` | tem várias `Deadline`; em V2, vários `Card` | indireto (rotina de estudo) |
| `Deadline` | V1 | Entrega | `uuid` | `title`, `due`, `isDone` | de uma `Subject` | indireto |
| `Card` | V2 | Cartão e progresso SM-2 | `cardID` (único) | `front`, `back`, `position`, `easeHundredths` (250), `repetitions` (0), `intervalDays` (0), `nextReview` (vazio = novo) | de uma `Subject` | pode conter trechos das notas |

```mermaid
erDiagram
  SUBJECT ||--o{ DEADLINE : tem
  SUBJECT ||--o{ CARD : tem
```

## 3. Regras de integridade
- No banco: `Card.cardID` único (V2). Na aplicação, em `Library` e na validação da importação: textos obrigatórios não vazios, disciplina obrigatória em entrega e cartão, `easeHundredths` no mínimo 130. O nome de disciplina não é único.
- Exclusão: definitiva. Excluir `Subject` apaga em cascata as entregas e, em V2, os cartões com o progresso, sempre com confirmação quando houver algum. Excluir `Deadline` é direto. Não há exclusão de cartão avulso.
- Concorrência: só o app escreve, por `Library` no contexto principal; o widget só lê. A importação grava em um único `save`, com `rollback` em caso de falha.

## 4. Migrações
- Ferramenta: `VersionedSchema` e `SchemaMigrationPlan` do SwiftData. V1 (1.0.0) para V2 (2.0.0) é um estágio leve, só com acréscimos.
- Reversão: o SwiftData não oferece `down`. No lugar dele, o app copia `Prazos.store`, `-wal` e `-shm` para `backup-v1/`, na mesma pasta do banco, antes de migrar. Restaurar exige uma versão do app que recoloque a cópia; o que foi criado depois da migração se perde. Isto é uma exceção à regra de migração reversível do projeto.
- No aparelho: instalar por cima, sem desinstalar. O app migra na primeira abertura; o widget só lê depois disso. Teste em [TESTING.md](TESTING.md).
- Mudança destrutiva futura: em duas etapas, acrescentar e migrar, depois remover.

## 5. Dados pessoais e LGPD
- Coletados: nomes de disciplinas, entregas e, em V2, texto dos cartões e histórico resumido de estudo. Uso pessoal do próprio titular, sem controlador terceiro, sem rede e sem compartilhamento pelo app.
- Geração dos cartões: acontece fora do app e envia o conteúdo das notas ao serviço do Claude; não inclua nas notas lidas pelo script dados de terceiros.
- Retenção e exclusão: os dados ficam até serem excluídos no app ou o app ser desinstalado. A cópia `backup-v1/` permanece até a desinstalação. O app não registra conteúdo em log.
- Fora do uso real (testes, previews, exemplos): só dados fictícios.

## 6. Backup e recuperação
- Sem backup próprio além da cópia única antes da migração. Fora isso, depende do backup do iOS (iCloud ou computador), cuja inclusão do App Group ainda não foi verificada. Sem RPO ou RTO definido.
- Cartões podem ser reimportados do JSON; o progresso e os prazos, não.
- Restauração testada em: nunca.

## 7. Dados de teste
- `HubEstudos/PreviewData.swift` para previews e `-sampleData`; os testes criam os próprios registros. O exemplo de cartões está em [API.md](API.md). Sem dado pessoal real.
