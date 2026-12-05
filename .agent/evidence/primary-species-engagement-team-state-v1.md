# Evidência — estado primário de espécie e participação (unidade 0120)

- Data: 2026-12-05.
- Escopo: `arena.primary_species_engagement_team_state_v1`; GATE-08 permanece aberto.
- Implementação: `player_species_index` agora lê/escreve o `fighter_index` do primário azul, com armazenamento de fallback quando a equipe ainda não existe. `player_has_engaged` lê/escreve `engaged` no mesmo registro. O primário inicia com `engaged=false`; seleção e participação entram na assinatura determinística da equipe.
- Critérios verificados por `team_arena_smoke`: fallback anterior à criação da equipe; leitura e escrita do índice nos dois sentidos; hash muda com seleção/engajamento; engajamento começa falso e limpa no reset. A configuração normal de arena percorre o carregamento antes da criação da equipe.
- `arena_smoke` passou com troca/evolução, XP de combate, salvamento de progresso e registro de vitória após participação. `class_mechanics_smoke`, replay determinístico e AI-only também passaram.
- Comando usado em cada caso: `GODOT_BIN=/home/meada/.local/bin/godot tools/run-godot-check.sh /tmp/anima-unit0120-<smoke>.log --headless --path . --script res://tests/<smoke>.gd`.
- Godot: 4.6.1.stable.official.14d19694e. Resultado final: cinco smokes PASS; saídas preservadas nos arquivos `.txt` desta pasta.
- Tentativa inicial: `team_arena_smoke` falhou no parse por falta de tipo explícito para `original_species_index`. Corrigido para `int` e repetido com PASS. O incidente foi mantido no histórico de falhas.
- Hash SHA-256 do log team: `a94cd6c7083c419d3e2ea20dcec4e79a8c9a3a34d93120827f00871d8d0ec47f`.
- Limitação: `make test` integral não executado porque os processos Godot pré-existentes PID 273373 (`rpg_battle_balance_smoke.gd`) e 296242 (`network_client.gd`) continuam ativos. Isso não é aprovação integral nem gate.
