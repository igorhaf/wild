# Temporização do ataque primário autoritativa por combatente

- Tarefa: `arena.primary_attack_timing_team_state_v1`, subunidade de `arena.multifighter_modes`.
- Tempo decorrido e duração de ataques dos primários agora são lidos/escritos em seus registros. Startup e janela ativa do lado azul também estão no registro. Os nomes públicos anteriores continuam como propriedades de compatibilidade; nenhuma duração, limite de frame ou fórmula de dano foi alterada.
- `_team_state_signature()` agora inclui elapsed, duration, startup e janela ativa por combatente, além dos cooldowns já migrados. O smoke verifica escrita/leitura bidirecional nos dois lados, reset e mudança do hash após alteração do estado temporal.
- `team_arena_smoke`: PASS (1v1–4v4, FFA, ondas, chefe, treino, coop e 2v2), SHA-256 `a94cd6c7083c419d3e2ea20dcec4e79a8c9a3a34d93120827f00871d8d0ec47f`.
- `arena_smoke`: PASS (loop central, hitboxes, animações, counters, XP e rematch), SHA-256 `e11b9987f9f80eb27525a250a76cf6ebf4ca3d424a3d78c080c55d3331f0bdf9`.
- `combat_determinism_smoke`: PASS (replays 90 ticks em modos locais), SHA-256 `337ae897e2d090bd057ea3cfe951f4d29371f81c317eb54cb2e74ac9782c3e31`.
- `ai_only_smoke`: PASS, SHA-256 `75fa8718c6d4de29932bcade13f8c5cdddf53f84ca730ed6b7d48bc569f4a01c`.
- Todos rodaram via `tools/run-godot-check.sh` com Godot 4.6.1; logs versionados no diretório de evidências. `make test` integral não foi executado: continuam vivos no workspace PID 273373 (RPG balance, 3h27) e PID 296242 (network client, 2h34), preservados.
- Limite: pending/resolved/connected, heavy/vertical/combo, flash visual, hitstun, defesa e demais estados primários ainda não foram migrados. Sem alegação de matriz completa ou GATE-08.
