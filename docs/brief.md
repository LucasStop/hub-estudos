# Hub de Estudos: brief

## Objetivo
App iOS único com três abas (Prazos, Cartões e Inglês) e banco compartilhado em SwiftData. O teleprompter não entra aqui (fica no repo separado já existente `teleprompter-meta`).

## Stack
SwiftUI, SwiftData, WidgetKit, repetição espaçada (SM-2), Speech e AVFoundation (iOS 17+).

## Escopo do MVP
- Aba Prazos: cadastro de disciplinas e entregas, widget com os próximos prazos, notificação 48h e 24h antes
- Aba Cartões: estudar cartões com repetição espaçada (SM-2) a partir de um arquivo JSON
- Aba Inglês: gravar um pitch, transcrever e mostrar palavras que o reconhecimento errou

## Depois (v2)
- Prazos: importar de calendário ou texto colado, Live Activity no dia da entrega
- Cartões: gerar os cartões das notas em lote
- Inglês: feedback de gramática e vocabulário, histórico de evolução

## Decisões já tomadas
- Prazos, cartões e inglês viram um único app iOS com três abas e um banco compartilhado (SwiftData), em vez de três apps soltos.
- O teleprompter fica à parte no repositório separado já existente `teleprompter-meta`.
- Os cartões são gerados fora do app, por um script na máquina que lê as notas e chama o Claude Code em modo headless (`claude -p`). O app só estuda, sem custo de API.
- iOS: testar sempre em dispositivo físico antes de fechar uma tarefa.

## Marcos
- Semana 3: aba de prazos no iPhone com widget.
- Semana 5: cartões com notas reais.
- Semana 7: inglês com gravação e transcrição.

## Definição de pronto
- Hub no iPhone via TestFlight com widget; flashcards gerados de notas reais; coach grava, transcreve e corrige.
