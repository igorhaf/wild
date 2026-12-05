# Evidência — rate limit de mensagens por sessão 0102

## Política implementada

- Cada sessão possui token bucket próprio. Configuração do protótipo: burst de 180 mensagens e reposição de 120 mensagens por segundo; cota contínua suficiente para o cliente atual de até 60 inputs/s.
- Controle roda depois da validação do framing e sequência da sessão e antes de despachar Ping, lobby ou comandos de jogo.
- Ao exceder: o servidor emite `Error` com código `rate_limited` e encerra a sessão. O idle read timeout permanece 30 s; limites globais existentes de conexão/sala e o bind loopback não mudaram.
- Os valores são configuráveis no construtor interno para testar de forma determinística. Os defaults usados pelo servidor empacotado são 180/120.

## Verificações

- `make network-session-rate-limit-smoke GO=<Go 1.27.4>` — PASS, repetido 10 vezes. Cobre burst, refill de 250 ms, teto de burst, isolamento entre sessões, erro explícito após excesso e fechamento da conexão.
- `cd server && go test ./...` — PASS.
- `cd server && go test -race ./...` — PASS.
- `make network-lobby-smoke GO=<Go 1.27.4>` — PASS com dois clientes Godot e servidor atualizado; ambos completaram o co-op, hash final compartilhado `1adaf4984c3a460a5ef4d2d1717acd94a3509154ba777baf998f8d17417bf469`.
- `make test GO=<Go 1.27.4> GODOT=<Godot 4.6.1>` — PASS integral após as unidades 0101/0102: importação, rate-limit/resiliência, lobby de dois clientes, gameplay/RPG/menu/minigames, fluxo de cenas, validadores de assets/áudio/conteúdo e teste unitário de benchmark.
- `make package-local-servers GO=<Go 1.27.4>` — PASS. SHA-256 Linux amd64 `fee3edbf6e90be27c0f5930cb26ec48a8e02641962aa757e86de7b26cba5d577`; Windows amd64 `50733523976ce4225dce3d62f3995a1e3bedd90ec5ddd9c7b2e1489655926726` (cross-build; sem execução nativa).

## Limites

O rate limit é local e por conexão. Não existe identidade de conta, autenticação do usuário, TLS, quota global por IP, persistência de sessão ou proteção contra ataque distribuído. Mantém o protótipo limitado a loopback e não aprova GATE-07.
