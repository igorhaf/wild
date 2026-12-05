# Checkpoint 0107 — HP primário em estado de equipe

- Subunidade `arena.primary_health_team_state_v1` concluída.
- HP no registro primário agora é a fonte de verdade para queries genéricas e totais de equipe. `player_hp`/`rival_hp` mantêm compatibilidade por propriedades sincronizadas nos dois sentidos.
- `team_arena_smoke`, `ai_only_smoke` e `arena_smoke` passaram por `tools/run-godot-check.sh` em Godot 4.6.1. Logs/hash e limites registrados em `.agent/evidence/primary-health-team-state-v1.md`.
- A refatoração integral para coleções continua aberta: ataques, energia, estados, animações e comandos ainda têm aliases primários; GATE-08 não foi aprovado.
- Próxima ação: continuar `arena.multifighter_modes` com a migração dos demais estados primários ou outra lacuna explícita da matriz, mantendo o resultado verificável por modo e sem alegação de aceitação global.
