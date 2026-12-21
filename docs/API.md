# Contrato do arquivo de cartões — Hub de Estudos

Status: provisório, pendente de revisão (2026-12-21)

O app não tem API de rede. O único contrato é o arquivo JSON que um script fora do app gera (lendo notas Markdown e chamando `claude -p`) e que o app importa. O script não faz parte do app. Mudança neste contrato atualiza este arquivo, o importador e os testes no mesmo PR.

## Arquivo
UTF-8, extensão `.json`, até 5 MB e 5000 cartões.

| Campo | Tipo | Regra |
|---|---|---|
| `formatVersion` | inteiro | obrigatório, hoje `1` |
| `decks` | lista | obrigatória, ao menos um item |
| `decks[].subject` | texto | nome da disciplina, obrigatório, não vazio |
| `decks[].cards` | lista | obrigatória, ao menos um item |
| `decks[].cards[].id` | texto | obrigatório, 1 a 64 caracteres em `A-Z a-z 0-9 . _ -`, único no arquivo inteiro |
| `decks[].cards[].front` | texto | obrigatório, não vazio, texto puro |
| `decks[].cards[].back` | texto | obrigatório, não vazio, texto puro |

Campos desconhecidos são ignorados. Textos têm espaços das pontas removidos.

## ID estável
O ID identifica o cartão para sempre e é a única chave do progresso.

- O mesmo cartão mantém o mesmo ID em toda geração, mesmo com texto reescrito ou outra disciplina.
- ID não é reutilizado para outro assunto e não é derivado do texto de `front` ou `back`, que o modelo reescreve a cada execução.
- O script guarda o JSON anterior, pede o reaproveitamento dos IDs e valida o resultado; cartão realmente novo recebe um UUID gerado pelo script, não pelo modelo. Cartão do JSON anterior que o modelo omitir continua no arquivo, para o ID não se perder.

## Como o app aplica
- Disciplina: comparada pelo nome sem diferenciar maiúsculas e acentos. Sem correspondência, é criada. Com mais de uma, o cartão que já está numa delas fica onde está; um cartão novo vai para a de menor `colorIndex`, e um empate é arbitrário. Dois `decks` com o mesmo nome são somados.
- ID existente: atualiza `front`, `back`, disciplina e posição; o progresso fica.
- ID ausente do arquivo: o cartão fica como está.

## Erros
Qualquer erro recusa o arquivo inteiro; nada é gravado.

| Situação | Mensagem (causa e próximo passo) |
|---|---|
| Não dá para ler o arquivo | Não foi possível abrir o arquivo. Baixe-o no app Arquivos e tente de novo. |
| Maior que 5 MB ou mais de 5000 cartões | Arquivo grande demais. Divida por disciplina. |
| Não é JSON ou falta campo | O arquivo não é um baralho válido. Gere de novo. |
| `formatVersion` diferente de `1` | Versão de formato não suportada. Atualize o app ou o script. |
| `decks` ou `cards` vazio | O arquivo não tem cartões. |
| Campo vazio ou ID fora da regra | Cartão inválido: informa disciplina, posição e campo (sem nome de disciplina: posição do baralho). |
| ID repetido | ID repetido: informa o ID. |

## Exemplo (fictício)
```json
{
  "formatVersion": 1,
  "decks": [
    {
      "subject": "Astronomia Fictícia",
      "cards": [
        {
          "id": "7c1f3a9e-0b2d-4c55-9f10-2a6d8e4b1c01",
          "front": "Quantas luas tem o planeta inventado Zorvan?",
          "back": "Três."
        },
        {
          "id": "7c1f3a9e-0b2d-4c55-9f10-2a6d8e4b1c02",
          "front": "Qual é a cor do céu em Zorvan?",
          "back": "Verde-claro."
        }
      ]
    }
  ]
}
```

## Versionamento
Campo opcional novo mantém a versão. Remover, renomear, mudar tipo ou apertar validação sobe `formatVersion`.

## Histórico
- 2026-12-21: versão 1, proposta.
