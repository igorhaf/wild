# Evidência — lobby local AW v1

Data: 2026-12-05

Unidade: `network.local_lobby_server_v1` / checkpoint 0098

## Implementação

- Servidor Go: `server/cmd/lobby` e `server/internal/lobby/server.go`.
- Cliente Godot tipado: `scripts/network_client.gd` sobre `WebSocketPeer` com envio binário e polling.
- Contrato: `.agent/evidence/network-protocol-contract-v1.md`, kinds AW v1 e payloads JSON validados.
- Dependência: `github.com/coder/websocket v1.8.15`, fixada em `server/go.mod`/`server/go.sum`.

O servidor cria sessões efêmeras, responde Hello, cria `room-000001`, aceita Join, ecoa nonce de Ping/Pong e limpa sessões/salas vazias. O smoke ponta a ponta usa dois clientes Godot headless contra um processo Go real ligado a `127.0.0.1` em porta livre.

## Limites de protótipo

- Bind rejeita wildcard/IP público; o cliente aceita apenas localhost/loopback.
- Teto 32 conexões, 64 salas, 8 membros por sala e payload/frame de até 1034 bytes.
- Leitura limitada a 30 s e escrita a 5 s. IDs de sala sequenciais e determinísticos por processo; ID de sessão criptograficamente aleatório e efêmero.
- Nenhuma partida, input de gameplay, snapshot, ranking, progresso ou recompensa é transportado. Salas são voláteis e não há reconexão.
- Sem TLS, autenticação, identidade durável, rate limit por IP, moderação, autorização ou proteção anti-replay entre sessões. Não exponha este binário à rede; não é um servidor público nem aprova GATE-07.

## Verificações reproduzíveis

- `make network-lobby-smoke GO=/home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go` — PASS; dois clientes Godot completaram Hello, CreateRoom/JoinRoom, Ping/Pong e fechamento.
- `cd server && /home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go test -race -count=1 ./...` — PASS; protocolo, schemas, room create/join, sessão e replay, Hello inválido, sala inexistente, 33ª conexão recebe HTTP 503 e wildcard rejeitado.
- `make test GO=/home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go` — PASS após estabilizar a limpeza do `audio_effects_smoke` (liberação da arena e overlay de UI de teste).

Logs: `.agent/logs/network-lobby-smoke.log` e `.agent/logs/network-protocol-smoke.log`. O servidor de teste usa processo e porta efêmeros e o runner encerra o processo ao sair.
