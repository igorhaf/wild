# Evidência — Trilha de Obstáculos v1

- Data: 2026-12-04.
- Unidade: sétimo minigame obrigatório; implementação verificada parcialmente, GATE-14 não aprovado.
- Godot 4.6.1 stable, exclusivamente 2D.
- Entrada `O` no bosque; `Escape` retorna. Corredor é a criatura selecionada e enfrenta um NPC texugo.
- Curso diário procedural determinístico com três faixas, troncos/vãos (salto), galhos baixos (abaixar/rolar), rochas (desviar ou saltar) e frutas silvestres (pontos). Sprint em `W` gasta fôlego; corrida normal recupera. `A/D` troca de faixa, `Espaço` salta e `Shift` abaixa/rola.
- Três dificuldades alteram a velocidade rival. River Otter tem salto ágil ampliado; Moss Badger sofre menos perda em colisões por cavar/romper obstáculos naturais. As demais espécies usam os parâmetros de referência.
- Tutorial/HUD, fôlego, score, colisões, placar, vitória/derrota, recorde por criatura/dificuldade, repetição e XP/Grove Tokens diários idempotentes.
- Cenário 2D de trilha florestal, obstáculos em perspectiva simulada, sprites animais. Sinais originais locais para largada e coleta de frutos.

## Verificações executadas

1. `make import` — PASS; Godot importou os dois WAVs.
2. `GODOT_BIN=godot tools/run-godot-check.sh .agent/logs/obstacle-course-smoke.log --headless --path . --script res://tests/obstacle_course_smoke.gd` — PASS. Verifica animal, curso diário, dificuldade, velocidade/fôlego, salto seguro, abaixar seguro, vão, frutos, colisão de rocha, bônus anatômicos de lontra/texugo, NPC, vitória/derrota, recorde, claim idempotente e replay.
3. `GODOT_BIN=godot tools/run-godot-check.sh .agent/logs/scene-flow-smoke.log --headless --path . --script res://tests/scene_flow_smoke.gd` — PASS com sete minigames, bosque, arena e seleção persistente.
4. `xvfb-run -a godot --path . --resolution 1280x720 --script res://tools/capture_obstacle_course.gd` — PASS em duas execuções, PNG idêntico SHA-256 `8a2687b3cbdcca156fde816127859bbe83b755c08ec58b93b397ca76f6163105`. Confirma os dois sons ativos e os corredores visíveis; captura revisada.
5. Geração de áudio executada duas vezes; `obstacle_course_start.wav` SHA-256 `606da106a9a7507d9876a18da192df0664eba2e146f3333fe14a62a0e19e7cbb`; `obstacle_clear.wav` SHA-256 `ce8dc13c8bc1be2fb89ea143318a3ab5fdd457e8d7dc3ee3fbc3fa92cad830d2`.
6. `python3 tools/validate_assets.py` — PASS com 14 recursos WAV; `python3 tools/validate_content.py` — PASS; `git diff --check` — PASS.

Captura: `.agent/evidence/obstacle-course-1280x720.png`.

## Limitações e estado

- Dificuldade, recompensas e acessibilidade ampliada (remapeamento, alto contraste, temporização ajustável) ainda não foram balanceadas nem aceitas.
- Habilidades anatômicas cobrem os animais atualmente disponíveis, não as 12 famílias obrigatórias do jogo completo.
- GATE-14 permanece `IN_PROGRESS`, 7/12; faltam cinco minigames e a validação do gate completo. Nenhum gate foi aprovado.
