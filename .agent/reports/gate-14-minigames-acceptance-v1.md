# GATE-14 — Aceitação integral dos minigames v1

- Estado: VERIFIED para o escopo canônico GATE-14, PROJECT_SPEC.md, seções 33 e 58.
- Data: 2026-12-04.
- Código verificado: commit 16d918fd2987b940b3d1fda9500c5b2d76bca46d.
- SHA-256 da especificação: 9735540430b82d34cca8588da594d162914739f03b1c25d7393812a7bfa331b6.

## Critérios e resultado

| Critério | Resultado |
|---|---|
| Doze modalidades obrigatórias com cenas jogáveis | Todas têm cena/script, relatório e smoke focal; os doze smokes passaram em make test. Matriz abaixo. |
| Regras, tutorial, resultados, score, progressão, interface, dificuldade e replay | Cada relatório/smoke registra esses critérios. Puzzles são individuais; outros modos incluem rivais ou parceiros animais quando apropriado. |
| Entrada e retorno do bosque | scene_flow_smoke passou e cobre entrada/saída das doze modalidades. Log: .agent/logs/scene-flow-smoke.log. |
| Arte e áudio 2D integrados | Há captura OpenGL 1280×720 inspecionada para cada jogo; hashes abaixo. Os relatórios registram recursos sonoros e geração determinística quando aplicável. |
| Vantagens anatômicas e igualdade condicional | Vantagens implementadas estão documentadas nos relatórios. O catálogo não oferece ladder, matchmaking ou modo ranqueado humano contra humano: são desafios locais contra IA, puzzles solo e uma expedição cooperativa. Records são locais e separados por criatura/dificuldade. A normalização competitiva entre humanos não se aplica aos modos entregues; a expedição P1/P2 é cooperativa. |
| Regressão e validadores | make test: PASS, exit code 0. Log .agent/logs/gate14-minigames-make-test.log, SHA-256 c84d9a67b5883c97f123da718703895a04de565b681fac0ef103f8aba58a3d79. Registra os 12 smokes, fluxo, validadores de assets/conteúdo e unit test do agregador. |

## Matriz das modalidades e capturas

| # | Modalidade | Smoke | Relatório | Captura OpenGL / SHA-256 |
|---:|---|---|---|---|
| 1 | Corrida terrestre | ground_race_smoke PASS | [relatório](../evidence/ground-race-minigame-v1.md) | [PNG](../evidence/ground-race-1280x720.png) · bc608a3deebe5b3dd0b65ce3d10e0f007c36dcf0608b6ff349e28b1edcb0c67a |
| 2 | Corrida aquática | aquatic_race_smoke PASS | [relatório](../evidence/aquatic-race-minigame-v1.md) | [PNG](../evidence/aquatic-race-1280x720.png) · 57c68d2b44575fbf7c359beae0ca078f266badafb2044a5ee5008c79dff24313 |
| 3 | Circuito aéreo | aerial_circuit_smoke PASS | [relatório](../evidence/aerial-circuit-minigame-v1.md) | [PNG](../evidence/aerial-circuit-1280x720.png) · 029337953fa4f6ce6eb06df3aabbcea4b92e348d83c19acc6afc8b80c623d90f |
| 4 | Corrida de obstáculos | obstacle_course_smoke PASS | [relatório](../evidence/obstacle-course-minigame-v1.md) | [PNG](../evidence/obstacle-course-1280x720.png) · 8a2687b3cbdcca156fde816127859bbe83b755c08ec58b93b397ca76f6163105 |
| 5 | Caça ao tesouro | treasure_hunt_smoke PASS | [relatório](../evidence/treasure-hunt-minigame-v1.md) | [PNG](../evidence/treasure-hunt-1280x720.png) · 4703ace262d6c62a4b210cf019a77f6bbf06cd541fc09c7b8122890fa06e13ef |
| 6 | Sobrevivência por ondas | survival_waves_smoke PASS | [relatório](../evidence/survival-waves-minigame-v1.md) | [PNG](../evidence/survival-waves-1280x720.png) · 8ab6fddc7093a6b3118f99e51fc83544b1a2398ebc82bda3a0c16d252e6753b4 |
| 7 | Desafio de precisão | precision_trial_smoke PASS | [relatório](../evidence/precision-trial-minigame-v1.md) | [PNG](../evidence/precision-trial-1280x720.png) · e4ca7f6d7886a696286a1ba8e5349de8a3b796d86abfeecaaa0e5574682109f4 |
| 8 | Puzzle elemental | elemental_memory_smoke PASS | [relatório](../evidence/elemental-memory-minigame-v1.md) | [PNG](../evidence/elemental-memory-1280x720.png) · 9e55498c9dc48c479f83914e2bd235550e9c603ebcc2a7993d0ea8c1ac11f5ce |
| 9 | Captura da bandeira | flag_capture_smoke PASS | [relatório](../evidence/flag-capture-minigame-v1.md) | [PNG](../evidence/flag-capture-1280x720.png) · 768fea2f9bfc3599c094de01f0456bdc954b8a7fef115a446bd691ec5f65f80b |
| 10 | Futebol de criaturas | creature_football_smoke PASS | [relatório](../evidence/creature-football-minigame-v1.md) | [PNG](../evidence/creature-football-1280x720.png) · 91bdf5e797742f9833448957e9f748efe00742d89ea8e4b20f7a7d6fed2b501e |
| 11 | Arena de expulsão | knockout_arena_smoke PASS | [relatório](../evidence/knockout-arena-minigame-v1.md) | [PNG](../evidence/knockout-arena-1280x720.png) · f2aa2b06eeb0a1f22f22fb09db770a665bc5013d6e876f1289e6ccdfd566dfca |
| 12 | Expedição cooperativa cronometrada | cooperative_expedition_smoke PASS | [relatório](../evidence/cooperative-expedition-minigame-v1.md) | [PNG](../evidence/cooperative-expedition-1280x720.png) · 43511842b39476f45a77214b401277314a9fbf3708f8b7a36d4c68498ed755c6 |

## Comandos reproduzíveis

1. make test — exit code 0; importa o projeto, executa os doze smokes, scene_flow_smoke, tools/validate_assets.py, tools/validate_content.py e tests/ai_combat_benchmark_unit.py. Log integral: .agent/logs/gate14-minigames-make-test.log.
2. sha256sum .agent/evidence/*1280x720.png — reproduz os hashes da matriz.
3. make regenerate-audio — cada relatório individual registra os sons originais; as unidades recentes comparam duas gerações byte a byte.

## Limitações

- Não há matchmaking, lobby, ladder, rede ou servidor para minigames; a expedição oferece cooperação local. Multiplayer online pertence ao GATE-09.
- As capturas comprovam integração visual e legibilidade técnica; não substituem avaliação subjetiva completa de arte ou sessões de diversão com jogadores.
- O benchmark AI-only de 100.224 partidas documenta viés de lado no combate, permanece aberto no GATE-07 e não aprova equilíbrio global. Este relatório aceita somente o escopo funcional local/não ranqueado do GATE-14.

Critérios do GATE-14 atendidos para a versão indicada. As limitações permanecem registradas e não alteram o estado dos demais gates.
