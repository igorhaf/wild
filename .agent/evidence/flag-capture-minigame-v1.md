# Evidência — Captura da Bandeira v1

- Data: 2026-12-04.
- Unidade: minigame obrigatório 9/12 do catálogo, oitavo entregue; implementação focal e fluxo integrados. GATE-14 continua `IN_PROGRESS` (8/12), sem aprovação.
- Godot 4.6.1 stable; implementação exclusivamente 2D.
- Acesso `C` no Bosque; `Escape` retorna. Equipes animais 2×2: criatura selecionada e texugo aliado contra lontra e besouro NPC.
- Campo de bandeiras com movimentação, corrida autônoma do portador, guarda/perseguição, recuperação por aliado, contato que marca e solta bandeira, dash, interação `E`, placar à melhor de 3 e empate por tempo. Dificuldade altera a IA rival.
- Recorde por criatura/dificuldade, replay `R`, recompensas diárias idempotentes de XP/Grove Tokens e sons originais de largada/ponto.
- Captura OpenGL 1280×720: `.agent/evidence/flag-capture-1280x720.png`, SHA-256 `768fea2f9bfc3599c094de01f0456bdc954b8a7fef115a446bd691ec5f65f80b`; duas gerações anteriores idênticas conforme verificação da unidade, sprites dos quatro animais e sons ativos revisados.

## Verificações reproduzíveis

1. `make test` — PASS: suite completa, incluindo `flag_capture_smoke`, oito cenas no `scene_flow_smoke`, validadores de assets/conteúdo e unitário do agregador do laboratório.
2. `GODOT_BIN=godot tools/run-godot-check.sh .agent/logs/flag-capture-smoke.log --headless --path . --script res://tests/flag_capture_smoke.gd` — PASS: equipes animais, IA de corrida/guarda, roubo/recuperação, dash, pontuação, empate, recorde, claim idempotente e replay.
3. `GODOT_BIN=godot tools/run-godot-check.sh .agent/logs/scene-flow-smoke.log --headless --path . --script res://tests/scene_flow_smoke.gd` — PASS: arena, bosque, oito minigames, seleção compartilhada e portal da arena.
4. `python3 tools/validate_assets.py` — PASS: 16 recursos de áudio, hashes/procedência e assets.
5. `python3 tools/validate_content.py` — PASS.
6. `git diff --check` — PASS antes da atualização documental.
7. Geração de áudio duplicada: largada SHA-256 `fecb5c7d31a5e7f1f6cc21ea7ff2bd2621dfc035152a2b1a152830d65260759c`; ponto SHA-256 `cd34d8d15cc96bf8e875017351a2b803db1119c6fe0a0d8d8f18d53f38cd62e2`; manifesto determinístico SHA-256 `bff547f52b0acb2d423e145abf4d3bf7edd91a2aaf1d76ad7bcecee3d2c3c60e`.

## Limites

A modalidade é uma implementação local 2×2, não multiplayer online; acessibilidade ampliada, balanceamento de dificuldades e integração dos 12 minigames ao gate final continuam pendentes. Restam: Sobrevivência por Ondas, Futebol de Criaturas, Arena Knock-out e Expedição Cooperativa Temporizada. Não aprova GATE-14 nem critérios globais.
