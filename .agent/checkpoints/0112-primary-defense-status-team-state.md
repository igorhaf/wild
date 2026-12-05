# Checkpoint 0112 — defesa, status e recuperação por combatente

- Unidade `arena.primary_defense_status_team_state_v1` concluída.
- Guarda azul, status, stagger, hitstun, knockdown e invulnerabilidade de recuperação dos primários são armazenados nos respectivos registros; aliases anteriores permanecem compatíveis e hash de equipe cobre estes estados.
- `team_arena_smoke`, `impact_state_smoke`, `arena_smoke`, `class_mechanics_smoke`, `combat_determinism_smoke` e `ai_only_smoke` passaram em Godot 4.6.1; logs e hashes em `.agent/evidence/primary-defense-status-team-state-v1.md`.
- Uma execução inicial encontrou erro de indentação e foi encerrada; código corrigido e smokes repetidos passaram. `make test` integral não executado por processos Godot preexistentes ativos; nenhum gate global aprovado.
- Próxima tarefa: inventariar e migrar estados restantes de especial/movimento dos primários; manter `arena.multifighter_modes` aberto.
