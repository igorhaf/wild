# Evidência — Corrida das Águas v1

- Data: 2026-12-04.
- Unidade: quinto minigame do catálogo obrigatório de 12; entrega parcial, não aprovação do GATE-14.
- Engine: Godot 4.6.1 stable, jogo exclusivamente 2D.
- Entrada: tecla `U` no bosque; `Escape` retorna. A criatura selecionada participa e uma River Otter autônoma compete como rival.
- Pista diária determinística com três faixas de profundidade, anéis de pérola, bolhas de oxigênio, correntes de impulso e algas que podem ser evitadas por uma arrancada curta. Sprint consome oxigênio; descanso recupera. Três dificuldades alteram o ritmo do rival.
- A vantagem anatômica atual é específica e explícita: River Otter nada 8% mais rápido e consome 18% menos oxigênio; demais espécies jogam no parâmetro-base. A modalidade é uma prova casual contra bot, sem classificação ou matchmaking competitivo.
- Tutorial, controles por teclado, HUD de distância/profundidade/pérolas/choques/pontos/oxigênio, vitória/derrota, recorde local por criatura/dificuldade, reinício e recompensas diárias idempotentes de XP/Grove Tokens.
- Arte 2D usa cenário submarino composto proceduralmente, plantas marinhas, feixes de luz, partículas de bolhas e sprites animais originais do jogo.
- Dois sinais inéditos são sintetizados localmente: largada com notas ascendentes e bolhas (`aquatic_race_start.wav`) e recolha de pérola (`aquatic_pearl.wav`). Duas regenerações deram hashes idênticos. Sem áudio externo.

## Verificações executadas

1. `make import` — PASS; Godot 4.6.1 importou também os dois WAVs novos.
2. `GODOT_BIN=godot tools/run-godot-check.sh .agent/logs/aquatic-race-smoke.log --headless --path . --script res://tests/aquatic_race_smoke.gd` — PASS. Cobre sprite, vantagem da lontra e baseline das outras espécies, pista diária, conteúdos garantidos, sprint/oxigênio, recolha de pérola, reposição por bolha, colisão com alga, custo/ativação do impulso, rival, vitória/derrota, placar/recorde, recompensa idempotente e replay.
3. `GODOT_BIN=godot tools/run-godot-check.sh .agent/logs/scene-flow-smoke.log --headless --path . --script res://tests/scene_flow_smoke.gd` — PASS: arena → bosque → corrida terrestre → corrida aquática → caça → precisão → memória elemental → bosque → arena, com seleção persistida.
4. `xvfb-run -a godot --path . --resolution 1280x720 --script res://tools/capture_aquatic_race.gd` — PASS duas vezes; as duas capturas tiveram SHA-256 `57c68d2b44575fbf7c359beae0ca078f266badafb2044a5ee5008c79dff24313`. Start cue e chime da pérola foram observados tocando no runtime OpenGL; a captura foi revisada visualmente.
5. `python3 tools/validate_assets.py` — PASS, incluindo 10 WAVs de proveniência validada. `python3 tools/validate_content.py` — PASS. `git diff --check` — PASS.
6. Geração dupla de áudio: `aquatic_race_start.wav` SHA-256 `28e519e9fdf9858422b8fefbeda67ccacd31407c091111526320b2dff9782721`; `aquatic_pearl.wav` SHA-256 `0a34b13356dc854d817a3a7c54a8b0fbec74105140bdccfe10459182233d8294`.

Artefato gráfico: `.agent/evidence/aquatic-race-1280x720.png`.

## Limitações e estado

- É uma primeira implementação da modalidade. Equilíbrio de dificuldade/recompensas e acessibilidade ampliada (remapeamento, alto contraste e ajustes de tempo) não foram aprovados.
- A vantagem aquática só alcança a espécie River Otter existente no elenco-base; a expansão integral de famílias aquáticas e conteúdo exigido em `PROJECT_SPEC.md` segue pendente.
- GATE-14 segue `IN_PROGRESS`, 5/12. Sete jogos e o pacote de aceitação integral ainda pendem. Nenhum gate foi aprovado.
