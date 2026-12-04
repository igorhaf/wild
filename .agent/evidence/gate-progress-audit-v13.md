# Auditoria conservadora de progresso dos gates — v13

- Data: 2026-12-04. Fonte normativa: `PROJECT_SPEC.md`, seções 58–60.
- Gates 01–08 e 11–18: `IN_PROGRESS` (16). Gates 09–10 e 19–21: `NOT_STARTED` (5). Gates `VERIFIED`: 0.
- GATE-14: 12/12 minigames têm cena, evidência individual e smoke na suíte: corrida terrestre, corrida aquática, circuito aéreo, corrida de obstáculos, caça ao tesouro, sobrevivência por ondas, desafio de precisão, puzzle elemental, captura de bandeira, futebol de criaturas, Arena de Expulsão e Expedição Cooperativa Cronometrada. O fluxo verifica entrada/saída das doze cenas. `make test` passou com os smokes das doze modalidades, regressão, validadores de assets/conteúdo e unit tests do laboratório.
- Expedição Cooperativa: parceiro animal autônomo para solo ou coop local 2 jogadores, rota determinística de três santuários, dificuldade, score, timeout, recorde, replay e recompensas diárias idempotentes; captura OpenGL e áudio reproduzível revisados. Evidência `.agent/evidence/cooperative-expedition-minigame-v1.md`.
- GATE-14 permanece `IN_PROGRESS`: a cobertura funcional e de regressão do catálogo está documentada; a revisão transversal de qualidade, balanceamento e requisitos de competitividade ainda precisa de evidência própria. O modo de dois jogadores é local e não implementa rede.
- Laboratório: baseline de 100.224 partidas AI-only em `.agent/evidence/ai-combat-benchmark-100k-v1.md/json`; viés vermelho permanece, e alterações de fonte posteriores exigem novo benchmark versionado antes de aceitar equilíbrio. GATE-07 segue `IN_PROGRESS`.
- Nenhum gate foi promovido a `VERIFIED`. Esta auditoria documenta cobertura funcional de 12/12, não aprovação do GATE-14 ou do produto.
- Unidade/checkpoint: `0068-cooperative-expedition-minigame.md`.
