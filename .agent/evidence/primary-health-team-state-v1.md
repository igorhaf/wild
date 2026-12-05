# Estado de vida primário autoritativo por combatente

- Tarefa: `arena.primary_health_team_state_v1`, subunidade de `arena.multifighter_modes`.
- Cada registro primário de `player_team`/`rival_team` agora armazena o HP autoritativo. `player_hp` e `rival_hp` permanecem como propriedades de compatibilidade: escritas refletem imediatamente no registro; leituras consultam o registro. `_combatant_hp()` lê o estado genérico do combatente e deixou de inferir vida comparando o nó com aliases Blue/Red.
- `team_arena_smoke` cobre sincronização em ambos sentidos, reset, tamanhos 1v1–4v4, suporte, nocaute parcial/final, revanche, FFA, ondas, chefe e coop local. Log SHA-256 `a94cd6c7083c419d3e2ea20dcec4e79a8c9a3a34d93120827f00871d8d0ec47f`.
- `ai_only_smoke` passou, SHA-256 `75fa8718c6d4de29932bcade13f8c5cdddf53f84ca730ed6b7d48bc569f4a01c`; `arena_smoke` passou, SHA-256 `e11b9987f9f80eb27525a250a76cf6ebf4ca3d424a3d78c080c55d3331f0bdf9`.
- Os três smokes foram executados com `tools/run-godot-check.sh` usando Godot 4.6.1. Não foi executado `make test` integral nesta subunidade; processos Godot preexistentes de RPG balance e cliente de rede continuam ativos no workspace.
- Limite: outros estados primários (ataques, especial, energia, hitstun, defesa e animação) ainda usam campos `player_*`/`rival_*`. Esta mudança reduz uma duplicação de autoridade e não completa a refatoração por coleções, a matriz de arena, balanceamento ou qualquer gate.
