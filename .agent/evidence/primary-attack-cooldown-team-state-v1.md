# Cooldown de ataque primário autoritativo por combatente

- Tarefa: `arena.primary_attack_cooldown_team_state_v1`, subunidade de `arena.multifighter_modes`.
- `player_attack_cd` e `rival_attack_cd` agora são propriedades de compatibilidade que consultam e atualizam `attack_cooldown` no registro primário de cada equipe. `_team_state_signature()` já serializa esse campo, portanto a fonte genérica da equipe e o replay permanecem alinhados.
- Smoke de equipe verifica escrita/leitura nos dois sentidos, reset e que alteração no cooldown primário altera o hash de simulação. Smokes de determinismo e AI-only cobrem ataques reais, seleção de intenção, recargas e replay.
- `team_arena_smoke` passou por `tools/run-godot-check.sh` em Godot 4.6.1; log SHA-256 `a94cd6c7083c419d3e2ea20dcec4e79a8c9a3a34d93120827f00871d8d0ec47f`.
- `combat_determinism_smoke` passou com replay de 90 ticks de 1v1, equipes, FFA, sobrevivência, chefe, treino e coop; SHA-256 `337ae897e2d090bd057ea3cfe951f4d29371f81c317eb54cb2e74ac9782c3e31`.
- `ai_only_smoke` passou; SHA-256 `75fa8718c6d4de29932bcade13f8c5cdddf53f84ca730ed6b7d48bc569f4a01c`.
- Não foi executado `make test` integral. Os processos Godot de RPG balance e network client seguem ativos no mesmo workspace e foram preservados. Nenhuma aceitação global é alegada.
- Limite: elapsed, duration, pending/resolved/connected, escala do combo, hitstun, estados defensivos e demais aliases ainda estão fora dos registros primários. A matriz de modos e GATE-08 permanecem abertos.
