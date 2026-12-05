# Checkpoint 0116 — facing e animação por combatente

- Unidade `arena.primary_orientation_animation_team_state_v1` concluída.
- Facing, attack flash, hit flash e estado/relógio de animação dos primários ficam nos registros; aliases preservados. Estado enum e timers de combate entram na assinatura. `animation_time` fica fora do hash porque depende de frames de renderização.
- `team_arena_smoke`, `arena_smoke`, `combat_determinism_smoke` e `ai_only_smoke` passaram em Godot 4.6.1. Evidências em `.agent/evidence/primary-orientation-animation-team-state-v1.md`.
- Uma divergência 60/144 Hz por hash do relógio visual foi corrigida; multirrate repetido passou. `make test` integral não executado por processos preexistentes; GATE-08 aberto.
- Próxima unidade: migrar contadores de tick de burn dos primários.
