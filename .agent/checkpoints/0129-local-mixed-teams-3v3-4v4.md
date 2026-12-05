# Checkpoint 0129 — equipes locais mistas 3v3/4v4

- Objetivo: expandir o modo local de P1/P2 com IA nas vagas restantes, incluindo 3v3 e 4v4, sem alegar conclusão da matriz da seção 14.
- Dependência: `arena.local_mixed_player_bot_teams_v1`; tarefa de matriz `arena.multifighter_modes` permanece em andamento.
- Implementação: o seletor local percorre 1v1 → 2v2 → 3v3 → 4v4 → arena padrão. P1/P2 controlam os primários; `_populate_team_supports` preenche os demais combatentes com agentes existentes. Os rótulos de modalidade refletem o tamanho atual.
- Critérios validados: transições; slots de suporte preenchidos; controle independente dos primários em 4v4; retorno à arena padrão; replay determinístico repetido com hashes por tick e final em 3v3 e 4v4.
- Evidências PASS: `.agent/evidence/local-mixed-player-bot-teams-3v3-4v4-smoke-v2.txt`; `.agent/evidence/local-mixed-player-bot-teams-3v3-4v4-determinism-v3.txt`.
- Limites: dois jogadores locais; seleção arbitrária de slots e P3/P4 não cobertos; online não coberto. GATE-08/GATE-09 abertos.
- `make test` integral adiado: PID preexistente 273373 executa `rpg_battle_balance_smoke.gd`; processo preservado.
- Incidente corrigido: primeira verificação apontou rótulo 2v2 obsoleto; ao ampliar o replay, chamada de transição insuficiente foi corrigida. Versões finais dos dois smokes passaram.
