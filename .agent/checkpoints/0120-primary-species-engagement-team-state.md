# Checkpoint 0120 — espécie ativa e participação do primário

- Unidade `arena.primary_species_engagement_team_state_v1` implementada e verificada nos smokes focados.
- `player_species_index` é alias do `fighter_index` do primário, com fallback pré-equipe. `player_has_engaged` é alias do campo `engaged` do primário. Seleção/engajamento compõem a assinatura determinística da equipe.
- Cinco smokes passaram: `team_arena_smoke`, `arena_smoke`, `combat_determinism_smoke`, `class_mechanics_smoke` e `ai_only_smoke` (Godot 4.6.1). Logs e incidente corrigido estão no relatório de evidência.
- `make test` integral não executado por dois processos Godot preexistentes ativos; GATE-08 continua aberto.
- Próximo passo: inspecionar o conjunto restante de estado de combate mantido em variáveis globais por lado e selecionar a próxima migração pequena com dependências claras.
