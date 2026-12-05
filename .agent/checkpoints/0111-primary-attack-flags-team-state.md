# Checkpoint 0111 — flags e combo de ataque por combatente

- Unidade `arena.primary_attack_flags_team_state_v1` concluída.
- Registros primários guardam flags de fase do ataque, tipo/direção azul, escala e combo. Aliases legados seguem bidirecionais; assinatura determinística inclui os novos campos.
- `team_arena_smoke`, `arena_smoke`, `combat_determinism_smoke` e `ai_only_smoke` passaram em Godot 4.6.1. Logs e hashes em `.agent/evidence/primary-attack-flags-team-state-v1.md` e arquivos `.txt` associados.
- `make test` integral não executado devido aos processos preexistentes de RPG balance e cliente de rede ativos. Nenhum gate global aprovado; `arena.multifighter_modes` segue aberto.
- Próxima unidade: migrar estado primário de defesa, status e hitstun com reset/interrupção/replay; preservar critérios integrais de GATE-08.
