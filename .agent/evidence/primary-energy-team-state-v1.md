# Energia primária autoritativa por combatente

- Tarefa: `arena.primary_energy_team_state_v1`, subsequência de `arena.multifighter_modes`.
- Energia de cada lutador primário agora vive em `player_team[0].energy` / `rival_team[0].energy`. `player_energy` e `rival_energy` permanecem como propriedades sincronizadas para compatibilidade. `_team_state_signature()` inclui a reserva no estado determinístico por combatente.
- `_can_afford_special`, custo, gasto, regeneração, reset, HUD e telemetria conservam os comportamentos existentes ao passar pelas propriedades. O suporte autônomo ainda não possui especiais ou reserva individual; a regra de energia continua compartilhada por lado.
- Smokes executados via `tools/run-godot-check.sh` em Godot 4.6.1:
  - `team_arena_smoke`: sync bidirecional, reset e matriz local já coberta, SHA-256 `a94cd6c7083c419d3e2ea20dcec4e79a8c9a3a34d93120827f00871d8d0ec47f`.
  - `class_mechanics_smoke`: custo azul/vermelho, rejeição sem energia, regeneração e teto, com asserts no registro, SHA-256 `380e0d9b20b8027d8b38ae5c3e27f0743766a38009208e41d6b627e84532cb52`.
  - `combat_determinism_smoke`: replays de 90 ticks em 1v1, equipes, FFA, ondas, chefe, treino e coop, SHA-256 `337ae897e2d090bd057ea3cfe27f0743766a38009208e41d6b627e84532cb52`.
  - `ai_only_smoke`: políticas e especiais, SHA-256 `75fa8718c6d4de29932bcade13f8c5cdddf53f84ca730ed6b7d48bc569f4a01c`.
- Observação: o hash de replay contém a energia lida dos registros de equipe. `make test` integral não foi executado: continuam ativos no workspace os processos Godot PID 273373 (RPG balance, mais de 3 h) e 296242 (network client, mais de 2 h); foram preservados.
- Limite: cooldowns, ataques, hitstun, status, defesa, movimento e animação ainda usam campos primários por lado. Isso não conclui a arquitetura por coleções, a matriz de modos nem GATE-08.
