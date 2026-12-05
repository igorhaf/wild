# Checkpoint 0119 — evolução e fusões primárias

- Unidade `arena.primary_loadout_flags_team_state_v1` concluída.
- Forma evoluída azul e fusões por lado são armazenadas nos registros primários; aliases preservados, hash e reset atualizados.
- `team_arena_smoke`, `arena_smoke`, `class_mechanics_smoke`, `combat_determinism_smoke` e `ai_only_smoke` passaram em Godot 4.6.1. Evidências em `.agent/evidence/primary-loadout-flags-team-state-v1.md`.
- `make test` integral não executado por processos preexistentes; GATE-08 aberto.
- Próxima unidade: selecionar criatura ativa pelo registro primário e guardar o marcador de participação por combatente.
