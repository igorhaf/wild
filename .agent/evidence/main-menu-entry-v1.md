# Evidência — entrada inicial e menu 2D v1

- Data: 2026-12-04. Unidade `phase1.main_menu_entry_v1`; Goal continua ativo. A cena de inicialização abre `scenes/main_menu.tscn`, que toca a faixa original de menu e encerra qualquer cama ambiental anterior.
- A tela 2D usa o cenário Mosslight e mostra as quatro criaturas-base; as ações funcionais abrem exploração, arena rápida, corrida terrestre, controles de áudio ou encerram o jogo. Escape retorna da exploração ao menu; arena e minigame preservam os retornos já existentes.
- Captura OpenGL 1280×720: `.agent/evidence/main-menu-1280x720.png` (SHA-256 `aa394d0a9875c50e3bd94da561aebe195cc0d90cf1992b2b5d0ac669826b99c9`); captura inspecionada visualmente.

## Verificações reproduzíveis

- `GODOT_BIN=godot tools/run-godot-check.sh .agent/logs/main-menu-smoke.log --headless --path . --script res://tests/main_menu_smoke.gd`: PASS; verifica tema, exploração, arena, corrida, retornos e painel de áudio.
- `xvfb-run -a godot --path . --script res://tools/capture_main_menu.gd`: PASS; produziu a captura 1280×720.
- `make test`: exit 0 com main-menu smoke incluído; smokes de arena/exploração/minigames e validadores de assets, áudio, conteúdo e benchmark passaram.
- `git diff --check`: PASS.
- SHA-256: `project.godot` `7fd4a2afd35db38c177b3315da4ef9483ced8f36052e4b2252057c02c5b47d31`; `scripts/main_menu.gd` `6068822f6699f597c7ca805a1770af6e931e56255094bae16ed67f10ee2cf63b`; `tests/main_menu_smoke.gd` `79457655b488e378f8b4c34f962dc27440f7e82e730c11eda2a4787860e70ccc`.

## Escopo ainda pendente

- Esta é uma entrada jogável, não a experiência completa da seção 34. Ainda faltam no menu fluxos funcionais de novo mundo, arena competitiva, RPG estratégico, hub de minigames, coleção, laboratório, multiplayer, servidores comunitários, créditos e apoio. Algumas dessas modalidades também não estão implementadas. Não há placeholders para ações inexistentes e nenhum gate global foi promovido.
