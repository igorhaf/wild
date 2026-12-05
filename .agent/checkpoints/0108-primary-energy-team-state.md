# Checkpoint 0108 — energia primária nos registros de combatente

- Subunidade `arena.primary_energy_team_state_v1` concluída.
- Reservas de energia passaram aos registros primários; as propriedades antigas são compatibilidade sincronizada. Energia entra na assinatura determinística das equipes.
- `team_arena_smoke`, `class_mechanics_smoke`, `combat_determinism_smoke` e `ai_only_smoke` passaram via verificador Godot 4.6.1. Detalhes/hashes em `.agent/evidence/primary-energy-team-state-v1.md`.
- A suíte integral foi preservada/adiada porque os processos Godot PID 273373 e 296242 estão ativos no mesmo workspace. Não se declara `make test` ou GATE-08 aprovado.
- Próxima ação: seguir a migração dos estados primários restantes em `arena.multifighter_modes`, mantendo a matriz de modalidades integral como critério obrigatório.
