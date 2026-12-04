# Evidência — Circuito Aéreo v1

- Data: 2026-12-04.
- Unidade: sexto minigame do catálogo obrigatório; GATE-14 ainda parcial.
- Engine: Godot 4.6.1 stable, exclusivamente 2D.
- Entrada: tecla `F` no bosque Mosslight; `Escape` retorna. A criatura selecionada voa contra um rival Amber Beetle autônomo.
- Curso diário determinístico de 3.200 m, com três altitudes, anéis de pontuação, térmicas que restauram energia/ganham altitude, correntes ascendentes e nuvens de colisão. Bater asas acelera e gasta energia; planar avança mais lentamente, recupera energia e perde altitude gradualmente. `Shift` recolhe as asas para atravessar nuvens.
- Três dificuldades ajustam velocidade do rival. A vantagem anatômica do Amber Beetle é explícita: voo 8% mais rápido e gasto de energia das asas 16% menor; outros animais usam o baseline de planar/impulso.
- Tutorial e HUD mostram controles, altitude, anéis, distância, energia, pontos e colisões. Há vitória/derrota, score, recorde persistido por criatura/dificuldade, reinício e recompensas diárias idempotentes de XP/Grove Tokens.
- Fundo 2D de céu em gradiente, feixes de luz, nuvens, anéis e sprites animais originais. Dois sons locais novos: largada aérea e sino de anel; regenerados duas vezes sem divergência.

## Verificações executadas

1. `make import` — PASS; importou os dois WAVs novos.
2. `GODOT_BIN=godot tools/run-godot-check.sh .agent/logs/aerial-circuit-smoke.log --headless --path . --script res://tests/aerial_circuit_smoke.gd` — PASS. Verifica sprite, vantagem do besouro e baseline das demais espécies, curso determinístico, dificuldade, bater asas, energia, anel, térmica, nuvem, esquiva, rival, vitória/derrota, recorde, recompensa idempotente e replay.
3. `GODOT_BIN=godot tools/run-godot-check.sh .agent/logs/scene-flow-smoke.log --headless --path . --script res://tests/scene_flow_smoke.gd` — PASS. Percorre arena, bosque e os seis minigames, retorna e abre a arena preservando seleção.
4. `xvfb-run -a godot --path . --resolution 1280x720 --script res://tools/capture_aerial_circuit.gd` — PASS duas vezes com PNG idêntico, SHA-256 `029337953fa4f6ce6eb06df3aabbcea4b92e348d83c19acc6afc8b80c623d90f`. O teste gráfico confirma os animais e cues de largada/anel tocando; imagem inspecionada.
5. `python3 tools/validate_assets.py` — PASS com 12 WAVs e hashes de proveniência; `python3 tools/validate_content.py` — PASS; `git diff --check` — PASS.
6. Geração dupla: `aerial_circuit_start.wav` SHA-256 `c28e23616bd00dc1d2e99fd55a52f0a40bd6b6c9ea8b57c956ac67662e721a47`; `aerial_ring.wav` SHA-256 `8308704f6a69ee21ddb0089293d91d526c949250d8f00d17d83dadcc208f9ad0`.

Captura: `.agent/evidence/aerial-circuit-1280x720.png`.

## Limitações e estado

- Dificuldade, recompensas e acessibilidade ampla (remapeamento, alto contraste, ajustes de tempo) ainda não foram balanceados ou aceitos.
- A vantagem de voo está ligada à espécie Amber Beetle disponível no elenco atual; ampliar famílias e opções animais continua obrigatório em outros gates.
- GATE-14 fica `IN_PROGRESS`, 6/12; seis modalidades e validação integral pendem. Nenhum gate foi aprovado.
