# Checkpoint — matchmaking FIFO básico para arena

Data: 2026-12-05
Tarefa: `network.basic_fifo_matchmaking_v1`

## Implementação

- AW v1 kinds 10/11/12: entrar, status e cancelar fila de matchmaking.
- O servidor combina o jogador mais antigo com o próximo, cria sala privada 1v1 e atribui ao primeiro o papel de host. O host pode iniciar o duelo AW v3.
- Cancelamento só remove sessão ainda na fila. Desconexões também limpam entradas. Pedidos duplicados do mesmo cliente não duplicam posição.
- NetworkClient valida status `queued`/`cancelled`/`matched`, guarda o room ID, e a cena da arena expõe Quick Match/Cancel Queue, papel de host e sala encontrada.
- O servidor permaneceu limitado ao bind loopback do pacote local; não houve hosting remoto.

## Verificação

- `make GO=/home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go network-matchmaking-smoke`: PASS. Protocolo Go completo; duas provas Go de fila/cancelamento/desconexão repetidas 10 vezes; E2E Godot de duas cenas em servidor temporário comprova fila, sala privada, host oldest, início autoritativo e hash inicial compartilhado.
- `GODOT_BIN=/home/meada/.local/bin/godot tools/run-godot-check.sh ... tests/network_protocol_smoke.gd`: PASS, incluindo kinds v1 10/12 e rejeição de kind 13.
- `GO_BIN=... GODOT_BIN=... bash tools/run_network_arena_smoke.sh`: PASS nos clientes Godot e no servidor Linux empacotado.
- `GO_BIN=... GODOT_BIN=... bash tools/run_network_lobby_smoke.sh`: PASS no co-op ativo com reconexão.
- Smoke de processo do lobby Linux empacotado: PASS. Windows foi recompilado, sem runtime Windows.
- `git diff --check`: PASS.
- Logs Go/Godot em `.agent/logs/network-matchmaking-*.log`; saída da fila/cena também em `.agent/logs/network-lobby-smoke.log`.

## Limites

Matchmaking é FIFO dentro de um único servidor e para arena 1v1. Não existe rating, região/ping, cross-server, bot fill, times, espectadores, replay online ou hosting público validado. O host ainda confirma o início depois do pareamento. GATE-09 permanece aberto.

## Continuidade do benchmark

O runner AI v4 continua como processo paralelo. Sua contagem deve ser sincronizada com o manifesto no momento do checkpoint; todas as fontes registradas em `rules_sha256` permaneceram sem edição nesta unidade.

## Estado do benchmark no checkpoint

Runner Python PID 411820 segue ativo; manifesto v4 em 39,744/100.000, 92 batches, zero timeouts; seed mais recente 2117, média 63.341s/lote e ETA linear ~2h27m. Hashes da matriz e de todas as entradas de regra conferem.
