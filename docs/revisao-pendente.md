# Revisão pendente — aba Cartões

Status: provisório, pendente de revisão (2026-12-21)

| # | Escolha | Alternativa | Custo de mudar |
|---|---|---|---|
| 1 | Baralho é a própria `Subject` | Entidade `Deck` separada, com vários baralhos por disciplina | Médio: nova migração e tela |
| 2 | Excluir disciplina apaga os cartões em cascata, com confirmação (acrescenta comportamento à US-01 e à T03 aprovadas) | Manter os cartões sem disciplina, ou impedir a exclusão | Baixo antes do código; depois, o que foi apagado não volta |
| 3 | Reimportar mantém cartões ausentes do arquivo e não há exclusão avulsa | Arquivo manda no baralho e remove ausentes; ou arquivar ou excluir cartão | Baixo para incluir exclusão; cartões obsoletos se acumulam até lá |
| 4 | Script reaproveita IDs do JSON anterior; novos são UUID | Âncora de ID escrita na própria nota | Alto depois de haver progresso: trocar IDs duplica cartões |
| 5 | Um arquivo pode ter vários baralhos; disciplina casada por nome | Um arquivo por disciplina, ou ID de disciplina | Médio: sobe `formatVersion` |
| 6 | Arquivo inválido é recusado inteiro | Importar os cartões válidos e listar os ruins | Baixo |
| 7 | Limites de 5 MB e 5000 cartões; só texto puro | Outros limites; renderizar Markdown | Baixo para limites; médio para Markdown |
| 8 | Quatro botões: Errei 2, Difícil 3, Bom 4, Fácil 5 | Três botões, ou notas 0 a 5 | Baixo |
| 9 | SM-2 original: intervalo com o EF novo, arredondado para cima, repetição na sessão abaixo de 4 | Variante do Anki, ou repetir só o Errei | Baixo; agendamentos já gravados não são recalculados |
| 10 | Sem limite diário de cartões novos | Limite fixo ou configurável (ex.: 20) | Baixo; a primeira importação grande vira uma sessão longa |
| 11 | Migração leve com cópia `backup-v1/`, sem caminho de volta automático (exceção à regra de migração reversível) | Sem cópia; ou exportar para JSON antes de migrar | Só dá para mudar antes da primeira instalação da V2 |
| 12 | Widget não abre o banco antes de o app migrar | Widget migrar também, com o risco de dois processos | Baixo |
| 13 | Sem tela de restauração da cópia | Restaurar pelo próprio app | Baixo; só é preciso se a migração falhar |
| 14 | EF guardado como inteiro em centésimos | `Double` com tolerância nos testes | Baixo antes do código; depois, nova migração |
| 15 | Só a primeira resposta do dia altera o estado | Cada repetição na sessão recalcula | Baixo |
| 16 | Disciplina inexistente é criada na importação | Recusar o arquivo, ou perguntar | Baixo |
| 17 | Nome casado sem caixa e acentos; entre homônimas o cartão fica onde está, senão menor `colorIndex` | Nome exato, ou ID de disciplina | Médio: ID exige mudar o formato |
| 18 | Reimportação move o cartão se o arquivo mudar a disciplina | Manter a disciplina original | Baixo |
| 19 | ID de 1 a 64 caracteres em `A-Z a-z 0-9 . _ -`; campos desconhecidos são ignorados | Só UUID; recusar campo extra | Apertar a regra sobe `formatVersion` |
| 20 | Migração bloqueada se a cópia do banco V1 falhar | Migrar mesmo sem cópia | Baixo antes da primeira instalação da V2 |
| 21 | `API.md` deixa de ser modelo de API HTTP e vira o contrato do arquivo | Contrato em arquivo próprio, `API.md` como não se aplica | Baixo: mover o texto |
| 22 | No resultado, "atualizado" é mudança de frente, verso ou disciplina; só posição conta como inalterado | Contar posição como atualização | Baixo |
| 23 | Posição é o índice no arquivo inteiro; importações diferentes podem empatar nos cartões novos | Posição global acumulada entre importações | Baixo |
| 24 | Código escrito com os docs desta aba ainda provisórios, a pedido do pacote de trabalho | Esperar a aprovação | Depende da mudança; o esquema muda sem custo até a primeira instalação da V2 |
| 25 | A confirmação de exclusão com cartões (US-09) fica para o pacote das telas; hoje nenhuma tela cria cartão | Ajustar a tela agora | Baixo, mas precisa entrar junto com a primeira tela que importa

## Antes de escrever código
- Aprovar PRD, arquitetura, testes, dados e contrato desta aba.
- Prototipar e aprovar as telas (baralhos, sessão, importação, vazio, erro, confirmação de exclusão) em [../design/telas.md](../design/telas.md).
