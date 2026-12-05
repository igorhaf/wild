# Checkpoint 0115 — locomoção e contra por combatente

- Unidade `arena.primary_locomotion_team_state_v1` concluída.
- Corrida ativa, jump/landing e counter timers do jogador são armazenados no registro primário; aliases compatíveis e assinatura determinística atualizada.
- `team_arena_smoke`, `arena_smoke`, `combat_determinism_smoke` e `ai_only_smoke` passaram em Godot 4.6.1. Evidência `.agent/evidence/primary-locomotion-team-state-v1.md`.
- `make test` integral não executado por processos Godot preexistentes; GATE-08 permanece aberto.
- Próxima tarefa: orientação/facing e estados visuais por combatente.
