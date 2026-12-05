# Evidência — menu inicial 2D v1

- Data: 2026-12-04. `phase1.main_menu_entry_v1` é a fatia de entrada do Goal ativo. A cena inicial abre `scenes/main_menu.tscn`, seleciona a música de título e interrompe ambiência residual.
- Ações funcionais: exploração Mosslight, arena rápida, Ground Race, hub com doze minigames, coleção das quatro espécies, configurações de áudio e saída. Escape retorna da exploração e da coleção ao menu.
- Captura OpenGL 1280×720: `.agent/evidence/main-menu-1280x720.png` (SHA-256 `1b0241df22e41ed5263883bdd7630ba4c97d5d1e2bc92f30eac753354dd90b27`), inspecionada visualmente; os botões de coleção e minigames cabem na viewport.
- `main_menu_smoke` valida rotas, doze cenas existentes, lançamento de minigame, coleção e seleção, retornos e áudio. `make test` passou integralmente após as unidades 0080/0081.

A seção 34 continua incompleta: faltam novo mundo, arena competitiva, RPG estratégico, laboratório, multiplayer, servidores comunitários, créditos e apoio. O elenco visível contém apenas quatro espécies atuais. Nenhum gate global foi promovido.
