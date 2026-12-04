# Auditoria conservadora de progresso dos gates — v12

- Data: 2026-12-04. Fonte normativa: `PROJECT_SPEC.md`, seções 58–60.
- Gates 01–08 e 11–18: `IN_PROGRESS` (16). Gates 09–10 e 19–21: `NOT_STARTED` (5). Gates `VERIFIED`: 0.
- GATE-14: onze dos doze minigames têm fatias individuais com evidência: Corrida Terrestre, Corrida das Águas, Circuito Aéreo, Trilha de Obstáculos, Caça ao Tesouro, Mira de Sementes, Padrão Elemental, Captura da Bandeira, Sobrevivência por Ondas, Futebol de Criaturas e Arena de Expulsão. Falta Expedição Cooperativa Temporizada. Estado `IN_PROGRESS`, 11/12; não aprovado.
- Arena de Expulsão: combate animal 2D local de ring-out, três dificuldades, tutorial, score, vitória/derrota/empate, recorde, replay, progressão idempotente; smoke, percurso de cena, captura OpenGL revisada e `make test` passaram. Evidência `.agent/evidence/knockout-arena-minigame-v1.md`.
- Laboratório de combate: 100.224 partidas AI-only em `.agent/evidence/ai-combat-benchmark-100k-v1.md/json`; vantagem vermelha permanece. Alterações posteriores às fontes hashadas exigem nova execução versionada para aceitação do balanceamento. GATE-07 continua `IN_PROGRESS`.
- Nenhum gate global foi promovido. Esta auditoria registra progresso parcial, não aprovação.
- Unidade/checkpoint: `0067-knockout-arena-minigame.md`.
