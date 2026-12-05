# Checkpoint 0117 — acumuladores de burn por combatente

- Unidade `arena.primary_status_damage_ticks_team_state_v1` concluída.
- Acumuladores de dano contínuo ficam nos registros azuis/vermelhos; aliases preservados; assinatura de equipe existente os cobre.
- `team_arena_smoke` verificou sync/hash/reset e cadência de 2 HP por segundo nos dois lados. `arena_smoke`, `class_mechanics_smoke`, `combat_determinism_smoke` e `ai_only_smoke` passaram. Evidência `.agent/evidence/primary-status-damage-ticks-team-state-v1.md`.
- A primeira execução do teste focal falhou na inferência de tipo de duas variáveis de HP; corrigido e repetido com PASS. `make test` integral não executado por processos preexistentes; GATE-08 aberto.
- Próxima ação: inventariar e migrar os últimos estados globais de classe/equipe quando representarem estado de combate individual.
