# Evidência — entrada inicial e menu 2D v1

- Data: 2026-12-04. Unidade `phase1.main_menu_entry_v1`; Goal continua ativo. A cena inicial abre `scenes/main_menu.tscn`, toca a faixa original de menu e encerra qualquer cama ambiental anterior.
- A tela 2D usa o cenário Mosslight e mostra quatro criaturas-base. Ações funcionais abrem exploração, arena rápida, corrida terrestre, hub dos doze minigames, controles de áudio ou encerram o jogo. Escape retorna da exploração ao menu.
- Captura OpenGL 1280×720: `.agent/evidence/main-menu-1280x720.png` (SHA-256 `d507f095c0ce6b76d96f8149e1d5aa962c7e6708ff776cfa11e7e416400770ef`); captura inspecionada visualmente após remover a faixa decorativa que cobria o último botão.

## Verificações reproduzíveis

- `GODOT_BIN=godot tools/run-godot-check.sh .agent/logs/main-menu-smoke.log --headless --path . --script res://tests/main_menu_smoke.gd`: PASS; verifica tema, destinos do menu, doze cenas reais no hub, lançamento de minigame, retornos e painel de áudio.
- `xvfb-run -a godot --path . --script res://tools/capture_main_menu.gd`: PASS; produziu a captura 1280×720.
- `make test`: exit 0; smokes de arena, exploração, doze minigames e fluxo de cenas, mais validadores de assets, áudio, conteúdo e benchmark.
- `git diff --check`: PASS.
- SHA-256: `project.godot` `7fd4a2afd35db38c177b3315da4ef9483ced8f36052e4b2252057c02c5b47d31`; `scripts/main_menu.gd` `74d7ca6dc503a678d925222d280a0211741dc51679810d8a00a3c3a283f01f6c`; `tests/main_menu_smoke.gd` `a741fea10a181c3b4b87c086fbead4763d1b92ecb2d9ffd13c42155be54265a0`.

## Escopo ainda pendente

A seção 34 continua incompleta: faltam fluxos funcionais de novo mundo, arena competitiva, RPG estratégico, coleção, laboratório, multiplayer, servidores comunitários, créditos e apoio. Os respectivos sistemas não estão representados por ações inativas. O hub de minigames agora tem evidência própria em `.agent/evidence/minigames-hub-v1.md`; nenhum gate global foi promovido.
