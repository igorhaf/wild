# Evidência — arena local 2v2 com jogadores e bots (unidade 0124)

- Data: 2026-12-05.
- Tarefa: `arena.local_mixed_player_bot_teams_v1`, subunidade do parent aberto `arena.multifighter_modes`.
- Godot: 4.6.1.stable.official.14d19694e.

## Implementação

- O botão `LOCAL 2P` agora percorre o duelo local 1v1, a batalha local 2v2 e a saída para o modo padrão.
- Em 2v2, P1 continua controlando o combatente azul primário e P2 o vermelho. Um companheiro AI de cada lado preenche as outras vagas com a política determinística de suporte já existente, podendo apoiar e atacar.
- HUD distingue `LOCAL 1v1 · 2P` e `LOCAL 2v2`. O modo continua offline e não grava recompensas single-player. Reset/rematch mantém tamanho e controles da partida.

## Verificação

- `team_arena_smoke`: modo/transições, composição 2v2, dois agentes de suporte, movimento independente P1/P2 durante a batalha, engajamento de ambos os suportes, reset/rematch e não progressão single-player; PASS. Log: `.agent/evidence/local-mixed-team-team-smoke-v1.txt`.
- `combat_determinism_smoke`: duas execuções do replay local 2v2 com P1/P2 e suportes AI produziram logs por tick e hash final iguais; PASS. Log: `.agent/evidence/local-mixed-team-determinism-smoke-v1.txt`.
- Captura OpenGL em 1280×720 produzida por `tools/capture_local_mixed_arena.gd` e inspecionada: `.agent/evidence/arena-local-mixed-teams-1280x720.png`.

## Limitações e incidentes

- Apenas os dois combatentes primários recebem controle humano; companheiros usam AI fixa. Seleção de vagas e composição arbitrária humano/bot ainda não existe.
- O teste inicial teve colisão de nome local, corrigida renomeando as variáveis; uma asserção reteve o rótulo anterior depois de encurtar a UI, também corrigida. Smokes finais passaram.
- A primeira captura visual apresentou rótulos compridos nos botões; o rótulo foi encurtado e a captura final foi inspecionada.
- `make test` integral não foi executado porque o processo preexistente PID 273373 (`rpg_battle_balance_smoke.gd`) continua ativo. Entrada física/gamepad P2 e partida online mista não foram validadas. GATE-08 e os demais modos obrigatórios continuam abertos.
