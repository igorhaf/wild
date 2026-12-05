# Evidência — trava de entrada de defesa no primário (unidade 0122)

- Data: 2026-12-05.
- Unidade: `arena.primary_guard_input_latch_team_state_v1`.
- Alteração: `guard_input_held` é alias compatível do campo `guard_input_held` no primário azul; fallback funciona antes da criação da equipe. O registro inicia falso, o hash da equipe representa o valor e o reset continua zerando a trava. A ordem do tick não foi alterada: a latch é gravada antes da saída antecipada por hitstop.
- Cobertura: `team_arena_smoke` verifica sync nos dois sentidos, mudança de hash e reset. `arena_smoke` verifica que segurar guarda através do hitstop não dispara novo contra; continuar segurando não cria borda; soltar e pressionar novamente abre uma nova janela. `combat_determinism_smoke`, `class_mechanics_smoke` e `ai_only_smoke` também passaram.
- Comando por teste: `GODOT_BIN=/home/meada/.local/bin/godot tools/run-godot-check.sh /tmp/anima-unit0122-<smoke>.log --headless --path . --script res://tests/<smoke>.gd`.
- Godot 4.6.1.stable.official.14d19694e. Resultado: cinco smokes PASS; saídas estão nos arquivos `.txt` desta pasta.
- O smoke `arena_smoke` foi estendido para a janela de hitstop/hold/release/repress. Nenhuma falha inicial nesta unidade.
- Limitação: `make test` integral não foi executado porque os processos Godot preexistentes PID 273373 (`rpg_battle_balance_smoke.gd`) e 296242 (`network_client.gd`) continuam ativos. GATE-08 continua aberto.
