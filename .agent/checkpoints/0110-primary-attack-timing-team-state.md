# Checkpoint 0110 — fase temporal de ataque por combatente

- Subunidade `arena.primary_attack_timing_team_state_v1` concluída.
- Ataque elapsed/duration está nos registros primários; startup/active azul também. Aliases antigos continuam compatíveis, e a assinatura determinística por equipe inclui os novos valores.
- `team_arena_smoke`, `arena_smoke`, `combat_determinism_smoke` e `ai_only_smoke` passaram por `tools/run-godot-check.sh` em Godot 4.6.1; logs e hashes em `.agent/evidence/primary-attack-timing-team-state-v1.md`.
- `make test` integral permanece sem execução enquanto os processos Godot preexistentes de RPG balance e cliente de rede seguem ativos. Nenhum gate global foi aprovado.
- Próxima ação: migrar estados de fase de ataque restantes (pendente/resolvido/conectado, tipo e escala) e depois defesa/hitstun, sem alterar critérios de aceitação da matriz completa.
