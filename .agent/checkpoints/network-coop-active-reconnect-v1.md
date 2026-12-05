# Checkpoint — reconexão de co-op ativo AW v2

Data: 2026-12-05
Tarefa: `network.active_coop_reconnect_v1`

## Critério e implementação

- Ao desconectar durante co-op ativo, o servidor mantém o slot e abre janela de 30 s; o tick para até a retomada ou expiração.
- Kind 13 solicita retomada com `room_id` e token. Kind 14 entrega slot, snapshot autoritativo e token rotacionado. O peer recebe o mesmo snapshot em kind 10.
- `cooperative.Game.RebindSession` preserva estado e input ID já aceito. O cliente restaura a sequência seguinte ao snapshot e o laboratório expõe reconexão manual.
- Após expirar a janela, a partida é abortada. A recuperação terminal existente em kind 12 continua disponível com o token original.

## Evidência reproduzível

- `go -C server test ./internal/protocol ./internal/simulation/cooperative -count=1`: PASS.
- `go -C server test ./internal/lobby -run 'Test(AuthoritativeCoop|CooperativeFaultSchedule)' -count=1`: PASS; cobre pausa, retomada same-slot, snapshot para os dois peers, sequência 1→2, rotação/replay e recuperação/aborto terminal.
- `GODOT_BIN=... tools/run-godot-check.sh ... tests/network_protocol_smoke.gd`: PASS.
- `GO_BIN=... GODOT_BIN=... bash tools/run_network_lobby_smoke.sh`: PASS; dois clientes Godot desconectam/reconectam durante partida e completam com hash terminal igual.
- `git diff --check`: PASS.

Comandos e saídas resumidos em `.agent/evidence/network-coop-active-reconnect-v1.txt`; log E2E em `.agent/logs/network-lobby-smoke.log`.

## Limites e estado do gate

- Estado é volátil e reside na memória do processo; o servidor empacotado permanece loopback-only.
- O grace expiry usa o relógio do servidor e é exercitado por grace zero no teste; a retomada válida cobre o percurso com janela positiva. Windows não foi runtime-tested.
- Uma suíte ampla do lobby executada junto ao benchmark teve timeout numa prova de arena existente ao aguardar inputs. As provas focadas de co-op repetidas passaram. Não afirmar suíte integral nem gate multiplayer aprovado.
- GATE-09 continua aberto: matchmaking, bot fill, equipes, espectadores, replays, operação remota e outros critérios da seção 36 faltam.

## Checkpoint operacional de benchmark

Runner oficial Python PID 411820 segue ativo. Manifesto v4: 34.992/100.000, 81 lotes, zero timeout; média observada agregada 63,246 s/lote e estimativa linear de ~2h39 restantes. Nenhuma fonte hashada foi alterada por esta unidade.
