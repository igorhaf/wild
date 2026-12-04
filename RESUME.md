# Retomada — Goal único Anima Wilds 1.0

## Estado

- Goal nativo `01a23e5c-67fe-7a61-b23f-4db0c543bf17` permanece ativo. Este projeto é separado de Orbit.
- Escopo integral e requisitos: `PROJECT_SPEC.md` (SHA-256 `9735540430b82d34cca8588da594d162914739f03b1c25d7393812a7bfa331b6`). Não declarar gates globais sem evidência.
- Tarefa atual: `minigames.full_catalog`; checkpoint mais recente: `0064-flag-capture-minigame.md`.
- GATE-14: 8/12 minigames entregues, em progresso; faltam Sobrevivência por Ondas dedicada, Futebol de Criaturas, Arena Knock-out e Expedição Cooperativa Temporizada. Nenhum gate foi aprovado. Snapshot `.agent/evidence/gate-progress-audit-v9.md`.

## Laboratório de combate

- Execução `make benchmark-combat-100k` concluiu 100.224 partidas em 232 seeds, zero timeout. Manifesto original preservado em `.agent/evidence/ai-combat-benchmark-progress.json` (mutável e fora do commit).
- Auditoria curada `.agent/evidence/ai-combat-benchmark-100k-v1.md/json`: Azul 43.613, Vermelho 56.611; desequilíbrio e outliers por estilo/loadout permanecem. A execução AI-only não aprova equilíbrio ou GATE-07.
- Próximo trabalho analítico: auditar causalmente vantagem de lado/orientação, executar amostras independentes pareadas, calibrar controladamente e rerodar o benchmark completo/versionado. Não afrouxar critérios.

## Unidade mais recente

- `0064-flag-capture-minigame.md`: modo local 2×2 com captura/retorno de bandeiras, IA runner/defender, dash, três pontos, recorde, replay, recompensas idempotentes e sons originais. Smoke focal, fluxo das oito cenas e `make test` passaram; evidência `.agent/evidence/flag-capture-minigame-v1.md`.
- `make test`, validadores de conteúdo/assets passaram nesta retomada. Captura `.agent/evidence/flag-capture-1280x720.png`.

## Próximas ações

1. Implementar Sobrevivência por Ondas como minigame dedicado integrado ao combate real da arena, tutorial, condição de vitória e recompensas idempotentes.
2. Auditar/diagnosticar enviesamento do laboratório sem mudar os inputs do experimento retroativamente; definir calibração controlada e repetir com novas versões hashadas.
3. Entregar os demais três minigames da lista canônica.
4. Prosseguir pelas unidades e pacotes integrais dos 21 gates em `ROADMAP.md` e `ACCEPTANCE_CRITERIA.md`, sem reduzir escopo.

Preservar o arquivo preexistente `goal` e o manifesto mutável do laboratório; não os incluir no Git. Não publicar nem distribuir externamente.
