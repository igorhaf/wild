# Evidência — Expedição Cooperativa Cronometrada v1

- Data: 2026-12-04.
- Unidade: 12º e último minigame da lista da seção 33; GATE-14 recebe fatias individuais para 12/12 e permanece `IN_PROGRESS` até revisão integral.
- Expedição 2D em Mosslight com rota diária de três santuários, espelhada deterministicamente por data/dificuldade. Objetivos sazonais variam entre fragmento de Rootglass, cache Dewseed, selo Windroot e broto Moonfern. Pontos ligam as áreas e os três santuários devem ser restaurados antes do cronômetro.
- Dois modos: um jogador acompanhado pelo Moss Badger autônomo; ou coop local para dois jogadores no mesmo teclado (P1: WASD + E; P2: setas + Enter). Ambos precisam estar próximos e cooperar para encher a barra do santuário. No modo individual, o parceiro segue o animal selecionado e a interação solo avança lentamente. River Otter tem mobilidade de exploração superior.
- Três dificuldades ajustam o tempo (115/95/78 s) e o tempo de interação cooperativa (1,7/2,25/2,8 s). Tutorial, score, recorde por criatura/dificuldade, sucesso/retirada por timeout, replay, estatística de perfil e recompensas diárias idempotentes de XP/Grove Tokens. `J` entra a partir do bosque; `Escape` retorna.
- Arte usa o cenário Mosslight e sprites existentes de River Otter/Ember Fox e Moss Badger. Áudio original local de início, progresso de cooperação e conclusão de santuário.
- Captura OpenGL `.agent/evidence/cooperative-expedition-1280x720.png`, SHA-256 `43511842b39476f45a77214b401277314a9fbf3708f8b7a36d4c68498ed755c6`; duas capturas idênticas e inspecionadas, mostrando dupla de animais, santuário, rota e HUD.
- `make regenerate-audio` repetido duas vezes: `expedition_start.wav` `ed4e34fcb22e982d9d5d2091829cf20992702cfd69c576171b9f07c48ba64ba1`; `expedition_pulse.wav` `062949904160c0cbfc0495d04c259b4ecbd7cc220a47b714d83d26473e3b3763`; `expedition_clear.wav` `51dd991eae22850488b39fc0c4e215162b18fc67d56f26b62dfd321df03e2f58`; manifesto `6443c0c3de6810d0c8d8a69f198363106d9ae2674cbe085a73d1523a9d6d886a`.

## Verificações reproduzíveis

1. `GODOT_BIN=godot tools/run-godot-check.sh .agent/logs/cooperative-expedition-smoke.log --headless --path . --script res://tests/cooperative_expedition_smoke.gd` — PASS: animais, rota determinística, dificuldade, cooperação lenta solo, modo local P1/P2, três santuários, vitória, timeout, recorde, XP/moeda diária idempotente e replay.
2. `GODOT_BIN=godot tools/run-godot-check.sh .agent/logs/scene-flow-smoke.log --headless --path . --script res://tests/scene_flow_smoke.gd` — PASS: entrada `J`, saída Escape e doze modalidades integradas.
3. `timeout 30s xvfb-run -a godot --path . --resolution 1280x720 --script res://tools/capture_cooperative_expedition.gd` — PASS duas vezes, SHA-256 idêntico e cues de áudio ativos.
4. `make regenerate-audio` — duas execuções byte-idênticas (hashes acima); `make import` — PASS.
5. `make test` — PASS com exit code 0 após incluir os smokes de todos os doze minigames, fluxo de cenas, validadores de assets/conteúdo e unit tests do laboratório de combate.

## Limitações e aceitação

O modo cooperativo humano é local, com duas criaturas no mesmo teclado; a variante solo usa um parceiro controlado por IA. O modo não oferece lobby, rede, servidor ou matchmaking. Isso não satisfaz o gate de multiplayer online. GATE-14 registra 12/12 fatias com teste individual e regressão integral, mas permanece `IN_PROGRESS` até auditar as exigências transversais de competitividade, qualidade e balanceamento. Nenhum gate global foi aprovado.
