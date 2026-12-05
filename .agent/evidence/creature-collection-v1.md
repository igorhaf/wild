# Evidência — coleção de criaturas v1

- Data: 2026-12-04. Unidade `phase1.creature_collection_v1`; a entrada da coleção fica no menu principal e carrega as quatro espécies do catálogo `content/arena_roster.json`.
- A tela exibe retrato, afinidade elemental/classe, nível, XP total e necessário para avançar, partidas, vitórias e o caminho evolutivo com nível de desbloqueio. “Use This Creature” atualiza `GameState.selected_creature_id`; a seleção é compartilhada pelos modos que já usam esse estado. Escape retorna ao menu.
- Captura OpenGL 1280×720: `.agent/evidence/creature-collection-1280x720.png` (SHA-256 `d6348e8feaea742184206f95fefbc674e1b09efdb2cede844dd80d40c069eaf2`), inspecionada visualmente.

## Verificações reproduzíveis

- `GODOT_BIN=godot tools/run-godot-check.sh .agent/logs/main-menu-smoke.log --headless --path . --script res://tests/main_menu_smoke.gd`: PASS; abre a coleção, valida as quatro entradas, progressão, mudança de criatura, retorno e limite vertical do menu.
- `xvfb-run -a godot --path . --script res://tools/capture_creature_collection.gd`: PASS; captura a ficha de Ember Fox.
- `make test`: exit 0, incluindo importação Godot, todos os smokes existentes e validadores de assets, áudio, conteúdo e benchmark.
- `git diff --check`: PASS.
- SHA-256: `scripts/creature_collection.gd` `3f54b3b95d1463ed2886a30cf760e0ce49965b9960ce26838bca1a416901d59d`; `scripts/main_menu.gd` `c9b7e6a87641382b1c6b263e3bd20cd6f7056db7e6c6cb03fd4bea9362453397`; `tests/main_menu_smoke.gd` `feb19e939e394cb827f4a1383a42e02314285a9f82d749e57e25974469127310`; `scenes/creature_collection.tscn` `42c72d214986e77722de1649557aa0014374e13743580932b2e29b6d2fb59e2e`.

Limite: esta é uma coleção local do elenco de quatro criaturas persistidas no catálogo atual. Ela não afirma cobrir o bestiário de 120 espécies nem todo o sistema de coleção da especificação. A tarefa ampla `phase1.main_menu_full_access` permanece aberta.
