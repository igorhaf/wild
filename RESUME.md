# Retomada — Goal único Anima Wilds 1.0

## Estado

- Goal nativo `01a23e5c-67fe-7a61-b23f-4db0c543bf17` permanece ativo. Este projeto é separado de Orbit.
- Escopo integral e requisitos: `PROJECT_SPEC.md` (SHA-256 `9735540430b82d34cca8588da594d162914739f03b1c25d7393812a7bfa331b6`). Não declarar gates globais sem evidência.
- Tarefa atual: `minigames.full_catalog`; checkpoint mais recente: `0067-knockout-arena-minigame.md`.
- GATE-14: 11/12 minigames com evidência individual, em progresso; falta Expedição Cooperativa Temporizada e a aceitação integral do gate. Nenhum gate foi aprovado. Snapshot `.agent/evidence/gate-progress-audit-v12.md`.

## Laboratório de combate

- Execução `make benchmark-combat-100k` concluiu 100.224 partidas em 232 seeds, zero timeout. Manifesto original preservado em `.agent/evidence/ai-combat-benchmark-progress.json` (mutável e fora do commit).
- Auditoria curada `.agent/evidence/ai-combat-benchmark-100k-v1.md/json`: Azul 43.613, Vermelho 56.611; desequilíbrio e outliers por estilo/loadout permanecem. A execução AI-only não aprova equilíbrio ou GATE-07.
- `scripts/arena.gd` mudou depois daquela coleta para o minigame de sobrevivência. A execução permanece baseline da versão hashada, mas não se deve agregar lotes novos ao manifesto antigo; novo benchmark versionado é necessário antes da aceitação do gate. Não afrouxar critérios.

## Unidade mais recente

- `0064-flag-capture-minigame.md`: modo local 2×2 com captura/retorno de bandeiras, IA runner/defender, dash, três pontos, recorde, replay, recompensas idempotentes e sons originais. Smoke focal, fluxo das oito cenas e `make test` passaram; evidência `.agent/evidence/flag-capture-minigame-v1.md`.
- `0065-survival-waves-minigame.md`: entrada dedicada `V` com tutorial, três dificuldades, 10 ondas finitas na arena real, saúde persistente, vitória/derrota, recorde, replay e prêmio idempotente. `make test`, fluxo de nove cenas, validadores e captura repetível passaram; evidência `.agent/evidence/survival-waves-minigame-v1.md`.
- `0066-creature-football-minigame.md`: futebol 2×2, com passes/chutes, bots animais, goleiro, placar, dificuldade, bônus anatômicos, recorde, replay e prêmio idempotente. `make test`, fluxo de dez cenas, validadores e captura repetível passaram; evidência `.agent/evidence/creature-football-minigame-v1.md`.
- `0067-knockout-arena-minigame.md`: ring-out 2D 4 animais, ataques com dano/impulso, dash, dificuldades, vitória/derrota/empate, recorde, replay e recompensas diárias idempotentes. Smoke, fluxo de onze cenas, `make test`, validadores e captura OpenGL repetível/revisada passaram; evidência `.agent/evidence/knockout-arena-minigame-v1.md`.
- `make test` e validadores de conteúdo/assets passaram nesta retomada. Capturas `.agent/evidence/flag-capture-1280x720.png`, `.agent/evidence/survival-waves-1280x720.png` e `.agent/evidence/creature-football-1280x720.png`.

## Próximas ações

1. Implementar Expedição Cooperativa Temporizada como o 12º minigame; então auditar o catálogo e o GATE-14 integralmente.
2. Diagnosticar enviesamento do laboratório com amostras pareadas independentes, calibrar controladamente e executar um benchmark novo, versionado.
3. Prosseguir pelas unidades e pacotes integrais dos 21 gates em `ROADMAP.md` e `ACCEPTANCE_CRITERIA.md`, sem reduzir escopo.

Preservar o arquivo preexistente `goal` e o manifesto mutável do laboratório; não os incluir no Git. Não publicar nem distribuir externamente.
