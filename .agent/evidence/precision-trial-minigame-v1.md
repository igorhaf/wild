# Minigame Mira de Sementes v1

Data: 2026-12-04. Terceira modalidade implementada; GATE-14 continua `IN_PROGRESS`, com 3/12.

## Funcionalidade

- Entrada pelo bosque com P. Desafio exclusivamente 2D em clareira ilustrada, com criatura selecionada, doze sementes-alvo móveis, mira e cliques do mouse.
- Três dificuldades ajustam duração, movimento e tolerância de acerto. A meta é acertar oito alvos em até 16 disparos; 50/42/34 segundos também limitam a rodada. Pontos consideram proximidade do centro, com contagem de acertos, disparos e precisão.
- Vitória/derrota, melhor percentual local por criatura/dificuldade, reinício por R e retorno ao bosque com Escape. Recompensa diária idempotente concede XP e Grove Tokens. Sinal original sintetizado toca em cada acerto.

## Evidências

- `precision_trial_smoke`: animal, tolerâncias/tempos por dificuldade, alvo móvel reproduzível, oito acertos para vitória, score, recorde de 100%, recompensa diária, limite de 16 disparos para derrota e replay — PASS. Log `.agent/logs/precision-trial-smoke.log`.
- `scene_flow_smoke`: arena → bosque → corrida → bosque → caça → bosque → mira → bosque → arena; seleção compartilhada — PASS. Log `.agent/logs/scene-flow-minigames-smoke.log`.
- `exploration_smoke` e `exploration_shop_smoke` — PASS após integração da tecla P; logs em `.agent/logs/`.
- `xvfb-run -a bash tools/run-godot-check.sh .agent/logs/precision-trial-capture.log --path . --script res://tools/capture_precision_trial.gd` confirmou o chime de acerto e encerrou sem vazamento. Captura OpenGL revisada `.agent/evidence/precision-trial-1280x720.png`, SHA-256 `e4ca7f6d7886a696286a1ba8e5349de8a3b796d86abfeecaaa0e5574682109f4`; duas execuções tiveram hash idêntico. Avisos reportados são do driver X11/V-Sync do Xvfb.
- `make regenerate-audio` duas vezes: `assets/audio/precision_hit.wav` SHA-256 idêntico `96dc58db2e49b81d2db31324548f97dd9f904ee432146bf4c725fe918d9369ac`. `python3 tools/validate_assets.py` e `python3 tools/validate_content.py` — PASS.

## Limites

Três dos 12 minigames exigidos estão entregues. Os outros nove, rankings online, multiplayer, revisão auditiva, mixagem e controles de volume seguem pendentes. Licença global de redistribuição continua sem decisão. Nenhum gate foi aprovado.
