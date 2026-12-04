# Evidência — Arena de Expulsão v1

- Data: 2026-12-04.
- Unidade: 11º minigame com evidência individual; GATE-14 permanece parcial (11/12).
- Minigame 2D local de ring-out no Bosque: Ember Fox selecionada contra Moss Badger, River Otter e Amber Beetle. `K` abre tutorial e seleção entre três dificuldades; `Enter` inicia, `WASD` move, `Space` ataca, `E` avança e `Escape` retorna. Último animal no ring vence; menor dano resolve o cronômetro; `R` reinicia.
- Golpes acumulam dano e aumentam o impulso seguinte. River Otter tem mobilidade/dash mais rápido; Moss Badger aplica mais força e recebe menos knockback. Os sprites ficam dentro da geometria circular do viewport 640×360.
- Recorde por criatura/dificuldade, estatísticas de perfil, XP e Grove Tokens diários. Os tokens usam chave idempotente; a concessão de XP bônus ocorre somente quando a reivindicação diária é aceita. Sons originais sintetizados: início, impacto não gráfico e eliminação.
- Captura OpenGL `.agent/evidence/knockout-arena-1280x720.png`, SHA-256 `f2aa2b06eeb0a1f22f22fb09db770a665bc5013d6e876f1289e6ccdfd566dfca`; duas execuções produziram o mesmo hash. Inspeção visual confirmou quatro criaturas separadas, ring integral e HUD sem sprites sobrepostos.
- Regeneração de áudio duas vezes: SHA idêntico para todos os sons e manifesto. `knockout_start.wav`: `8c2967cc4d4e6603d9c3d64fe82cd37dceb0d81d90bdf21848ab913e6f8c90d9`; `knockout_hit.wav`: `97a739f681696fc0e1c6d26189456d65e1c028f4d651feab1dbf8bdf71ef78a4`; `ring_out.wav`: `631e15b903af18ee0fe7280e053399c3fd766ff43e713bcf5851c6c492d11864`; `manifest.json`: `18596c282bfb76d5925f47f666f383035286db72eb887295021a74bd180c0803`.

## Verificações reproduzíveis

1. `GODOT_BIN=godot tools/run-godot-check.sh .agent/logs/knockout-arena-smoke.log --headless --path . --script res://tests/knockout_arena_smoke.gd` — PASS: roster animal, tutorial, dificuldade, ataque, dano/impulso, ring-out do jogador, vitória/derrota/empate, recorde, recompensa diária, replay.
2. `GODOT_BIN=godot tools/run-godot-check.sh .agent/logs/scene-flow-smoke.log --headless --path . --script res://tests/scene_flow_smoke.gd` — PASS: entrada `K`, retorno Escape e onze minigames.
3. `timeout 30s xvfb-run -a godot --path . --resolution 1280x720 --script res://tools/capture_knockout_arena.gd` — PASS duas vezes; PNGs idênticos; reprodução dos três cues verificada.
4. `make regenerate-audio` executado duas vezes — PASS, hashes repetidos acima.
5. `make test` — PASS (exit code 0), suíte integral: smokes, cena, validadores de assets/conteúdo e unit tests do laboratório de combate.

## Limitações

O teste de automação verifica regras e integridade, não diversão nem calibração por jogadores. Força, velocidade e as três dificuldades precisam integrar a futura bateria de balanceamento. A expedição cooperativa temporizada, o 12º minigame, e os critérios integrais do GATE-14 ainda faltam; nenhum gate foi aprovado.
