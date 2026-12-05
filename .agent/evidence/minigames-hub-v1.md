# Evidência — hub de minigames v1

- Data: 2026-12-04. Unidade `phase1.minigames_hub_v1`; Goal único Anima Wilds permanece ativo e independente de Orbit.
- O menu inicial abre um hub 2D com os doze minigames catalogados. Cada botão resolve para uma cena existente; o smoke também lança Bluecurrent Race e confirma o retorno ao hub e ao menu por Escape.
- Captura OpenGL 1280×720: `.agent/evidence/minigames-hub-1280x720.png` (SHA-256 `5ac59fd802ed5a63b3d03bb99807ffd9f56ffd6856e672f88cb8dbbe8e7429e9`), inspecionada visualmente.

## Verificações reproduzíveis

- `GODOT_BIN=godot tools/run-godot-check.sh .agent/logs/main-menu-smoke.log --headless --path . --script res://tests/main_menu_smoke.gd`: PASS; inclui os doze caminhos, lançamento real e fluxo de retorno.
- `make test`: exit 0; inclui os smokes dos doze minigames, fluxo de cenas e validadores de assets, áudio, conteúdo e benchmark.
- `xvfb-run -a godot --path . --script res://tools/capture_minigames_hub.gd`: PASS; captura 1280×720.
- `git diff --check`: PASS.
- SHA-256: `scripts/minigames_hub.gd` `dd1a75aacf5a449b997ddc1b3159ebb7421bfdbb707118e5ae41400289fed34d`; `scripts/main_menu.gd` `74d7ca6dc503a678d925222d280a0211741dc51679810d8a00a3c3a283f01f6c`; `tests/main_menu_smoke.gd` `a741fea10a181c3b4b87c086fbead4763d1b92ecb2d9ffd13c42155be54265a0`.

Este pacote comprova apenas navegação local para os minigames implementados. O gate GATE-14 permanece restrito à evidência já existente; os destinos restantes da seção 34 continuam pendentes.
