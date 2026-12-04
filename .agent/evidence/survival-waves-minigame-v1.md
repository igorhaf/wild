# Evidência — Sobrevivência por Ondas v1

- Data: 2026-12-04.
- Unidade: nona fatia concluída do catálogo de 12 minigames; GATE-14 segue parcial, sem aprovação.
- Godot 4.6.1 stable, exclusivamente 2D; modo construído sobre o runtime real de combate da arena.
- Acesso `V` no Bosque, retorno `Escape`; início começa em tutorial pausado. `1`/`2`/`3` ou botões escolhem Trilha/Desafio/Vendaval.
- Vitória finita ao limpar 10 ondas de equipes animais; composição inimiga cresce até quatro integrantes, resistência e dano escalam por onda, vida do jogador persiste entre ondas. A dificuldade ajusta multiplicadores dos inimigos (84%, 100%, 116%). Derrota ocorre por nocaute.
- Recorde de ondas por criatura/dificuldade, replay `R`, XP por participação/vitória e Grove Tokens diários idempotentes. Sons originais de início e limpeza de onda foram sintetizados localmente.
- Captura OpenGL 1280×720: `.agent/evidence/survival-waves-1280x720.png`, SHA-256 `8ab6fddc7093a6b3118f99e51fc83544b1a2398ebc82bda3a0c16d252e6753b4`; duas execuções idênticas, inspeção visual confirmou o jogador e inimigos animais, placar/onda e HUD. Captura confirma reprodução do som de início.

## Verificações reproduzíveis

1. `make test` — PASS; suíte da arena/progressão/equipamento, 9 minigames e fluxo de cenas, validadores de assets/conteúdo e teste unitário do laboratório.
2. `GODOT_BIN=godot tools/run-godot-check.sh .agent/logs/survival-waves-smoke.log --headless --path . --script res://tests/survival_waves_smoke.gd` — PASS: tutorial pausa, três níveis ajustam durabilidade, dez ondas encerram com vitória, vida atravessa ondas, derrota/recorde/replay, XP e claim diário idempotente.
3. `GODOT_BIN=godot tools/run-godot-check.sh .agent/logs/scene-flow-smoke.log --headless --path . --script res://tests/scene_flow_smoke.gd` — PASS: arena, bosque, nove minigames e retorno/seleção.
4. `GODOT_BIN=godot tools/run-godot-check.sh .agent/logs/team-arena-smoke.log --headless --path . --script res://tests/team_arena_smoke.gd` — PASS: modo de sobrevivência aberto e demais modos de equipe.
5. `xvfb-run -a godot --path . --resolution 1280x720 --script res://tools/capture_survival_waves.gd` — PASS duas vezes; imagem idêntica e som original tocando.
6. `make regenerate-audio` executado duas vezes; SHA-256 idênticos: `survival_start.wav` `c151ea0f79b678d3f3ede95d0d1e67a86a126542a4af7252b4d56206f9e94775`; `survival_wave_clear.wav` `007d5e2292c9d0913d2f9f2542ee52a2e5e4bf77f59d61303204139b0ffc1bc4`; manifesto `9f79ea6ccbeaaf5c77f6513aec1466575ea36d50d5b6a78e8920872b9b39209f`.
7. `python3 tools/validate_assets.py`, `python3 tools/validate_content.py`, `git diff --check` — PASS.

## Limites

A experiência usa IA de arena local, não multiplayer online. Dez ondas, multiplicadores e recompensas são valores iniciais, ainda não balanceados com jogadores. Faltam três minigames e os critérios integrais de GATE-14. A alteração em `scripts/arena.gd` posterior ao benchmark AI-only anterior requer nova execução versionada antes de aceitar o gate de balanceamento.
