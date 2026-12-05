# Checkpoint 0114 — dash e projéteis por combatente

- Unidade `arena.primary_movement_projectile_team_state_v1` concluída.
- Dash primário azul e cooldowns de projéteis por lado são armazenados nos registros; aliases preservados e assinatura determinística atualizada.
- `team_arena_smoke`, `arena_smoke`, `class_mechanics_smoke`, `combat_determinism_smoke` e `ai_only_smoke` passaram em Godot 4.6.1, incluindo dash/evasão e colisões de projéteis. Evidência `.agent/evidence/primary-movement-projectile-team-state-v1.md`.
- `make test` integral não executado por processos Godot preexistentes; GATE-08 aberto.
- Próxima tarefa: migrar estado primário de locomoção e salto.
