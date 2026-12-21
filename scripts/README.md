# Script gerador de cartões

Gera o arquivo JSON de baralhos no contrato v1 ([docs/API.md](../docs/API.md)) a partir de notas Markdown, usando `claude -p` sem ferramentas habilitadas.

## Requisitos
- Python 3 (apenas biblioteca padrão, sem dependências externas)
- `claude` CLI autenticado no PATH (ou `--claude-bin` / `CLAUDE_BIN`)

## Uso
```bash
python3 scripts/generate_cards.py /caminho/para/suas/notas
```

Opções principais:
- `-o, --output`: caminho do JSON de saída (padrão fora do repositório git: `~/Documents/HubEstudos/cartoes.json`)
- `-p, --previous`: JSON anterior para preservar IDs (padrão: reutiliza `--output` se já existir)
- `--model`: modelo opcional repassado para `claude -p --model`
- `--timeout`: timeout em segundos (padrão: `180`)

## Garantias
- Lê somente arquivos `.md` dentro da pasta informada, em modo somente leitura, sem seguir symlinks que apontem para fora dela.
- Passa o conteúdo das notas como dado passivo e executa `claude -p --tools "" --no-session-persistence`.
- Preserva IDs existentes no JSON anterior e gera `uuid4` no próprio script para cartões novos.
- Valida o contrato v1 (até 5 MB e 5000 cartões) antes de gravar de forma atômica.

## Testes
Usa apenas fixtures fictícias em `scripts/fixtures/` e um `claude` falso injetado (nunca chama o `claude` real nem lê notas reais):

```bash
python3 -m unittest discover -s scripts -v
```
