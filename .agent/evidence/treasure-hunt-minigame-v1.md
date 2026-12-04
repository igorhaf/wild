# Minigame Caça às Sementes v1

Data: 2026-12-04. Segunda modalidade implementada; GATE-14 segue `IN_PROGRESS` com 2/12 jogos.

## Funcionalidade

- Entrada pelo bosque com N; mapa ilustrado do bosque, câmera centralizada e sprite da criatura selecionada. WASD move o animal por uma área delimitada; Escape retorna ao bosque.
- Cada data local gera um mapa determinístico de 3, 4 ou 5 caches conforme a dificuldade. Pistas de temperatura, direção e distância aproximada ajudam a encontrar sementes escondidas; Espaço/E escava dentro do alcance.
- Temporizador, pontos por cache/tempo, vitória/derrota, recorde local por criatura/dificuldade, replay e recompensa diária idempotente de XP/Grove Tokens.
- Sinal original de descoberta sintetizado e tocado ao encontrar cada cache.

## Verificações

- `treasure_hunt_smoke`: seed reproduzível, quantidade por dificuldade, sprite animal, conclusão após escavação, pontos, recorde, recompensa única, timeout e replay — PASS. Log `.agent/logs/treasure-hunt-smoke.log`.
- `scene_flow_smoke`: arena → bosque → corrida → bosque → caça → bosque → arena, seleção compartilhada — PASS. Log `.agent/logs/scene-flow-minigames-smoke.log`.
- `exploration_smoke` e `exploration_shop_smoke` passaram após integração do atalho N; logs `.agent/logs/exploration-after-minigames-smoke.log` e `.agent/logs/exploration-shop-after-minigames-smoke.log`.
- `xvfb-run -a bash tools/run-godot-check.sh .agent/logs/treasure-hunt-capture.log --path . --script res://tools/capture_treasure_hunt.gd` confirmou o chime gráfico e encerrou sem vazamento; captura `.agent/evidence/treasure-hunt-1280x720.png`, revisada, SHA-256 `4703ace262d6c62a4b210cf019a77f6bbf06cd541fc09c7b8122890fa06e13ef`. Duas capturas tiveram hash idêntico. Avisos X11/V-Sync são do driver Xvfb.
- `make regenerate-audio` executado duas vezes: `assets/audio/treasure_found.wav` SHA-256 idêntico `7f833089945a38923201395556ab05e0d55f5f3375c9bc4d1686133c75efe6ae`. `validate_assets.py` e `validate_content.py` — PASS.

## Limites

Este é o segundo de 12 minigames. Os outros dez permanecem obrigatórios. Não há ranking online, multiplayer, áudio por categoria ou prova de mixagem; licença global de redistribuição segue pendente. Nenhum gate foi aprovado.
