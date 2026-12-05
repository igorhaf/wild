# Checkpoint 0118 — stacks de classe por combatente

- Unidade `arena.primary_class_stack_team_state_v1` concluída.
- Stacks dos primários azul/vermelho armazenadas nos respectivos registros; aliases preservados, assinatura determinística atualizada.
- `team_arena_smoke`, `class_mechanics_smoke`, `arena_smoke`, `combat_determinism_smoke` e `ai_only_smoke` passaram em Godot 4.6.1. Evidências em `.agent/evidence/primary-class-stacks-team-state-v1.md`.
- `make test` integral não executado por processos preexistentes; GATE-08 aberto.
- Próxima tarefa: migrar flags de evolução/fusão individuais dos primários.
