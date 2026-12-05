# Checkpoint — espectadores em arenas ativas

- Unidade: `network.live_arena_spectators_v1`
- Data: 2026-12-05
- Dependências: `network.authoritative_arena_lobby_integration_v1`, `network.active_arena_reconnect_v1`
- Estado: implementação e verificações focadas concluídas; GATE-09 continua `IN_PROGRESS`.

## Critérios

1. Um cliente entra em arena AW v3 ativa por ID de sala sem ocupar slot de jogador.
2. O servidor transmite snapshot inicial, snapshots seguintes, pausa por desconexão/reconexão e resultado terminal.
3. Espectador não recebe token de retomada, não controla fighters e sua saída não altera a partida; máximo de seis espectadores.
4. UI oferece Watch e renderiza ambos os animais sem permitir input local.
5. Demonstrar por Go, protocolo Godot e jornada E2E com jogadores e espectador.

## Implementação

AW v1 kinds 13/14 fazem o join de espectador e respondem a contagem/papel; em seguida, o servidor envia o snapshot atual AW v3 kind 15. A arena envia aos observadores os mesmos snapshots/results que aos fighters, mais aviso de pausa e snapshot sincronizado no retorno. `room.spectators` é separado de `room.order`; limite total de oito membros permite os dois lutadores e até seis espectadores. `queueArenaInput` continua aceitando apenas IDs atribuídos aos dois fighters. O disconnect do observador só o remove da lista; não pausa nem aborta o duelo. A cena permite inserir o room ID e assistir ao vivo.

## Evidências e comandos

- `.agent/evidence/network-live-arena-spectators-v1.txt`
- `.agent/logs/network-spectator-smoke.log`
- `.agent/logs/network-spectator-protocol-smoke.log`
- `.agent/logs/network-lobby-smoke.log`
- `.agent/evidence/network-arena-client-smoke-v1.txt`
- `.agent/evidence/network-arena-scene-smoke-v1.txt`
- `.agent/evidence/network-arena-packaged-client-smoke.txt`
- `make GO=/home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go network-spectator-smoke` — PASS, dois testes Go repetidos 10× e E2E Godot de três cenas.
- `make GODOT=godot network-protocol-smoke` — PASS.
- `make GO=/home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go package-local-servers` — PASS (Linux amd64 e cross-compile Windows amd64).
- `make GO=/home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go local-lobby-server-smoke` — PASS (import Godot e ciclo de vida do servidor Linux empacotado).
- `GO_BIN=/home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go GODOT_BIN=godot bash tools/run_network_arena_smoke.sh` — PASS (cliente, cena com reconexão e servidor Linux empacotado).
- `git diff --check` — PASS.

## Limites

Este recorte cobre apenas espectador ao vivo de arena 1v1 num servidor conectado. Entrar por room ID não constitui discovery de partidas ativas. Não há espectador de times/RPG, replay pós-partida, chat/moderação, hospedagem remota ou teste de escala. Windows foi apenas cross-compiled. GATE-09 não está aprovado.
