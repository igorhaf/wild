# Checkpoint 0109 — cooldown de ataque no registro de equipe

- Subunidade `arena.primary_attack_cooldown_team_state_v1` concluída.
- Cooldown de ataques primários agora usa `attack_cooldown` no registro de combatente. Os aliases `player_attack_cd`/`rival_attack_cd` permanecem compatíveis e sincronizados.
- `team_arena_smoke`, `combat_determinism_smoke` e `ai_only_smoke` passaram por `tools/run-godot-check.sh` (Godot 4.6.1). Os logs e hashes estão em `.agent/evidence/primary-attack-cooldown-team-state-v1.md`.
- O cooldown já faz parte do hash determinístico por combatente. Não foi alegada execução de `make test` integral; processos de RPG/network já ativos foram preservados.
- Restam outros estados primários e a matriz integral de arena; GATE-08 segue aberto.
