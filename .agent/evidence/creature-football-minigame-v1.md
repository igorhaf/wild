# Evidência — Futebol de Criaturas v1

- Data: 2026-12-04.
- Unidade: décimo minigame implementado; GATE-14 permanece parcial (10/12).
- Godot 4.6.1 stable, exclusivamente 2D. Partida local 2×2 no Bosque, selecionado + Texugo contra Lontra e Besouro.
- Campo com gols laterais, linhas, bola com atrito e quique, posse, passe `E`, chute `Space`, goleiro autônomo, defensor corredor, interceptações, três dificuldades, vitória ao marcar três gols, cronômetro/empate, replay `R`, recorde por criatura/dificuldade e XP/Grove Tokens idempotentes por dia.
- Vantagens anatômicas: River Otter corre 10% mais rápido; Moss Badger é 5% mais lento, porém chuta 12% mais forte. Rival acelera com a dificuldade.
- Acesso `Y`; `Escape` retorna. Três sons originais sintetizados: apito inicial, impacto de bola e acorde de gol.
- Captura OpenGL 1280×720: `.agent/evidence/creature-football-1280x720.png`, SHA-256 `91bdf5e797742f9833448957e9f748efe00742d89ea8e4b20f7a7d6fed2b501e`; duas capturas idênticas, revisadas, mostrando times animais e placar 1–0. Os três cues estavam ativos durante a captura.

## Verificações reproduzíveis

1. `make test` — PASS: regressão integral, smoke focal, fluxo de dez minigames, validação de assets/conteúdo e testes unitários do laboratório.
2. `GODOT_BIN=godot tools/run-godot-check.sh .agent/logs/creature-football-smoke.log --headless --path . --script res://tests/creature_football_smoke.gd` — PASS: animais, saída, seleção de dificuldade, bônus anatômicos, passe, chute rival, gol/vitória, empate, recorde, recompensa diária idempotente e replay.
3. `GODOT_BIN=godot tools/run-godot-check.sh .agent/logs/scene-flow-smoke.log --headless --path . --script res://tests/scene_flow_smoke.gd` — PASS: arena, exploração, dez minigames e retorno.
4. `xvfb-run -a godot --path . --resolution 1280x720 --script res://tools/capture_creature_football.gd` — PASS duas vezes, PNG de SHA idêntico e cues ativos.
5. `make regenerate-audio` foi executado duas vezes; resultados repetidos: `football_start.wav` `fa42c899aa5cda70ec072c4a41de71b9feb1cfad0bffeebdd731b3e78ef86fdf`; `football_kick.wav` `05bfa94e961d4130a52e15a4f415c545cf6af06402cc4469dd9bfc7921279456`; `football_goal.wav` `691590243412e2e1fe093585e1006416f4b91e90c0b4da1af52bfa158877e7a3`; manifesto `9768637f78262b08b20f96cfb6bea826c4c70cd17f7cd6b5e4ed56544260b0e9`.
6. `python3 tools/validate_assets.py` — PASS (21 WAVs); `python3 tools/validate_content.py` — PASS.

## Limites

É um modo local, não multiplayer online. Os três níveis, velocidades, potência e recompensas ainda precisam de avaliação de balanceamento por jogadores. Faltam Arena de Expulsão, Expedição Cooperativa Temporizada e os critérios integrais de GATE-14.
