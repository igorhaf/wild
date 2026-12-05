# Checkpoint 0113 — estados de especial por combatente

- Unidade `arena.primary_special_team_state_v1` concluída.
- Fases/cooldowns do especial nos registros primários de ambos os lados; aliases preservados e assinatura determinística atualizada.
- `team_arena_smoke`, `arena_smoke`, `combat_determinism_smoke` e `ai_only_smoke` passaram em Godot 4.6.1. Evidências/hashes em `.agent/evidence/primary-special-team-state-v1.md`.
- O primeiro teste revelou reset incompleto de startup/impacto azul. Os campos agora são limpos e o smoke passou na repetição. `make test` integral não executado por processos preexistentes; GATE-08 aberto.
- Próxima tarefa: migrar dash e projéteis primários ao estado por equipe.
