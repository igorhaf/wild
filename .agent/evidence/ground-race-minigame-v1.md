# Corrida terrestre Sementes no Vento v1

Data: 2026-12-04. Fatia de minigame implementada e testada; GATE-14 permanece em andamento.

## Funcionalidade entregue

- Entrada pelo bosque com M; Escape retorna à exploração preservando a criatura selecionada.
- Corrida 2D em três faixas contra um rival animal, 4.800 m, obstáculos e frutos em sequência fixa, fôlego de sprint, esquiva temporizada, três velocidades de rival, placar e colisões.
- Tutorial de controles, largada, chegada, vitória/derrota, reinício rápido e recorde local por criatura/dificuldade. Uma recompensa diária por criatura e dificuldade concede XP e Grove Tokens; a chave idempotente da bolsa impede crédito repetido.
- Sprites existentes de criaturas animais são usados pelos corredores. Sinal original de largada é sintetizado localmente e toca no runtime com janela.

## Verificações e artefatos

- `ground_race_smoke`: sprites animais, três velocidades, corrida simulada, vitória e derrota, pontuação, persistência de recorde, replay, recompensa XP/moeda e idempotência diária — PASS. Log `.agent/logs/ground-race-smoke.log`.
- `scene_flow_smoke`: arena → exploração → corrida → exploração → arena, com seleção compartilhada — PASS. Log `.agent/logs/scene-flow-minigame-smoke.log`.
- `exploration_smoke` e `exploration_shop_smoke` — PASS após integrar M e incluir atalho na HUD; logs `.agent/logs/exploration-after-minigame-smoke.log` e `.agent/logs/exploration-shop-after-minigame-smoke.log`.
- `xvfb-run -a bash tools/run-godot-check.sh .agent/logs/ground-race-capture.log --path . --script res://tools/capture_ground_race.gd` — PASS; teste confirma playback do sinal e encerra sem vazamento de recurso. Inspeção OpenGL da captura `.agent/evidence/ground-race-1280x720.png`, SHA-256 `bc608a3deebe5b3dd0b65ce3d10e0f007c36dcf0608b6ff349e28b1edcb0c67a`. Duas capturas consecutivas produziram o mesmo hash; Xvfb reporta apenas avisos do driver X11/V-Sync.
- `python3 tools/validate_assets.py` e `python3 tools/validate_content.py` — PASS.
- `make regenerate-audio` duas vezes: `assets/audio/ground_race_start.wav` SHA-256 idêntico `908f2289aaf793b360f0e1b90f09b0d0ee388449d044cb9bc68473b9777cc030`.

## Limites

Esta é uma das 12 modalidades exigidas. Corridas aquáticas, aéreas, obstáculos, tesouro e as outras sete ainda faltam. Não há fantasma, multiplayer nem placar online. O áudio desta fatia tem sinal de largada; mixagem, controles independentes de volume e revisão auditiva seguem pendentes. A economia é local/offline e não deve ser tratada como recompensa autoritativa de multiplayer. Nenhum gate foi aprovado.
