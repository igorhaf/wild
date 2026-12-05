# Checkpoint — matchmaking com preenchimento por bot

- Unidade: `network.arena_matchmaking_bot_fill_v1`
- Data: 2026-12-05
- Dependências: `network.basic_fifo_matchmaking_v1`, `network.authoritative_arena_lobby_integration_v1`
- Estado: implementação e verificações focadas concluídas; GATE-09 continua `IN_PROGRESS`.

## Critérios

1. Após 15 s sem par humano, o primeiro jogador elegível no topo da fila FIFO recebe arena privada 1v1 preenchida por um bot autoritativo.
2. O servidor inicia AW v3 automaticamente, atribui jogador humano ao slot 0 e controla o slot 1 por entradas validadas na simulação existente.
3. Preservar ordem FIFO, cancelamento/desconexão, limite de salas e ausência de persistência/progresso online.
4. Demonstrar comportamento, estado e input IDs por testes Go, smoke Godot, pacote Linux e compilação Windows.

## Implementação

`TickOnce` preenche apenas o primeiro item elegível da fila depois do atraso configurável interno de 15 s; testes configuram zero para não depender de relógio real. A sala continua privada e tem um membro humano conectado; `member_count: 2` descreve os dois lugares da partida. O host recebe status matched, ArenaStart com token de reconexão e slot 0. O bot slot 1 escolhe movimento/avanço, dash, especial ou ataque pesado por estado/cooldowns, e submete cada ação pelo `QueueInput` da simulação AW v3. Não há concessão de XP.

## Evidências e comandos

- `.agent/evidence/network-arena-bot-fill-v1.txt`
- `.agent/logs/network-matchmaking-smoke.log`
- `.agent/logs/local-lobby-server-smoke.log`
- `make GO=/home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go network-matchmaking-smoke` — PASS (protocolo, três testes `TestMatchmaking` repetidos 10 vezes e E2E de duas cenas).
- Lobby Go focado `Test(Matchmaking|AuthoritativeCoopReconnect|CooperativeFaultSchedule)` — PASS.
- `make GO=/home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go package-local-servers` — PASS (Linux amd64 e cross-compile Windows amd64).
- `make GO=/home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go local-lobby-server-smoke` — PASS (binário Linux inicia, health/readiness e shutdown).
- `git diff --check` — PASS.

## Limites

O teste de bot usa relógio injetado via atraso zero; o atraso padrão de 15 s não foi aguardado por teste de parede. A política é uma heurística simples e não foi balanceada como adversário competitivo. Não há preferência de skill/dificuldade, busca cross-server, seleção de equipa, espectadores, replay online, hospedagem remota, ou prova de escala. Windows foi apenas cross-compiled. O benchmark v4 simultâneo permanece independente e seus inputs continuam hash-conferidos.
