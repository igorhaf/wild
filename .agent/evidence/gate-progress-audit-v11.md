# Auditoria conservadora de progresso dos gates — v11

- Data: 2026-12-04. Fonte normativa: `PROJECT_SPEC.md`, seções 58–60.
- Gates 01–08 e 11–18: `IN_PROGRESS` (16). Gates 09–10 e 19–21: `NOT_STARTED` (5). Gates `VERIFIED`: 0.
- GATE-14: dez dos doze minigames da especificação têm fatias com evidência individual: Corrida Terrestre, Corrida das Águas, Circuito Aéreo, Trilha de Obstáculos, Caça ao Tesouro, Mira de Sementes, Padrão Elemental, Captura da Bandeira, Sobrevivência por Ondas e Futebol de Criaturas. Faltam Arena de Expulsão e Expedição Cooperativa Temporizada. Estado `IN_PROGRESS`, 10/12; não aprovado.
- Futebol de Criaturas usa partida local 2×2 com bola, passe/chute, gols, bots animais, dificuldade, resultado, recorde, replay e recompensa diária idempotente. Evidência `.agent/evidence/creature-football-minigame-v1.md`.
- Laboratório de combate: 100.224 partidas auditadas em `.agent/evidence/ai-combat-benchmark-100k-v1.md/json`; vantagem vermelha permanece. Mudanças posteriores nos hashes exigem nova execução versionada para aceitação da versão atual. GATE-07 `IN_PROGRESS`.
- Nenhum gate global foi promovido. Este snapshot é rastreamento, não aprovação.
- Unidade/checkpoint: `0066-creature-football-minigame.md`.
