# Evidência — duelo local P1/P2 na arena (unidade 0123)

- Data: 2026-12-05.
- Tarefa: `arena.local_two_player_duel_v1`, subunidade do parent aberto `arena.multifighter_modes`.
- Godot: 4.6.1.stable.official.14d19694e.

## Implementação

- Botão `LOCAL 2P` abre um duelo offline 1x1; o botão alterna a saída e o botão de modalidade também retorna ao 1v1 normal. Durante o duelo, a IA vermelha fica desativada.
- P1 usa WASD para movimento, layout de ação P1 existente para combate, e P2 usa setas, J (leve), K (pesado), L (especial), I (defesa) e U (dash). O HUD identifica as ações. A defesa reduz dano frontal; especiais bloqueados não aplicam status/efeitos de classe.
- O lado P2 usa seus próprios campos do registro primário para direção, defesa, dash, fases de ataque, especial e energia. Movimento/defesa/comandos P2 entram no command log; modo, comandos pendentes e estado de ambos os primários participam do hash.
- O resultado identifica Player 1 ou Player 2 e não concede XP nem altera a ficha single-player nesse duelo local. Rematch mantém o modo local.

## Verificação

- `team_arena_smoke`: modo acessível/saída, movimento independente, evento real de ataque leve/pesado/especial/dash P2, defesa frontal, hit resolution, log de comandos, resultado sem recompensa e reset; PASS. Log: `.agent/evidence/local-two-player-arena-team-smoke-v1.txt`.
- `combat_determinism_smoke`: cenário P1/P2 de 90 ticks executado duas vezes, com hashes por tick e hash final iguais; PASS. Log em `.agent/evidence/local-two-player-arena-determinism-smoke-v1.txt`.
- Também PASS: `arena_smoke`, `class_mechanics_smoke` (12 classes) e `ai_only_smoke`; saídas preservadas nesta pasta.
- Captura OpenGL a 1280×720: `.agent/evidence/arena-local-duel-1280x720.png`, SHA-256 `d71fbbd8687e525d745775b4f9d6b3ddde774e93090efce83cb3f1f834da0c6f`. Captura produzida por `xvfb-run -a /home/meada/.local/bin/godot --path . --script res://tools/capture_local_duel_arena.gd` e inspecionada. Mapeamento dos dois jogadores está legível.

## Limitações e incidentes

- O smoke exercita eventos P2 e snapshots de movimento no simulador, mas não valida teclado físico nem controle/gamepad P2 em hardware real. `Input.parse_input_event` não atualiza `Input.is_key_pressed` no ambiente headless; a tentativa de teste sintético foi removida e registrada no histórico.
- O layout P1 de movimento fica fixo em WASD neste modo para reservar setas para P2; P1 usa o layout default das ações de arena. Configurações arbitrárias/remapeamento conflitante e controles P2 por gamepad ainda não foram validados.
- Uma primeira compilação falhou por tipo inferido em `target_blocked`; a variável recebeu tipo explícito e os smokes finais passaram. Um teste inicial consultou apenas o último tick, depois do consumo da fila; foi corrigido para pesquisar o replay. Uma execução inicial ficou aberta após imprimir PASS devido a `quit(0)` fora da rotina principal; encerramento explícito foi movido para depois da limpeza e a repetição terminou com exit 0.
- `make test` integral não foi executado porque o processo Godot preexistente PID 273373 (`rpg_battle_balance_smoke.gd`) continua ativo. O processo de `network_client.gd` observado anteriormente já não aparece. GATE-08 continua aberto. Duelo local não entrega arena online, equipes locais mistas humano/bot, nem aprova a matriz de modalidades.
