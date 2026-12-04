# Retomada — Goal único Anima Wilds 1.0

## Estado

- Goal nativo `01a23e5c-67fe-7a61-b23f-4db0c543bf17` permanece ativo. Anima Wilds é um projeto separado; não aplicar instruções de Orbit.
- Escopo integral e requisitos: `PROJECT_SPEC.md` (SHA-256 `9735540430b82d34cca8588da594d162914739f03b1c25d7393812a7bfa331b6`). Não declarar gates globais sem evidência.
- Tarefa principal: `minigames.full_catalog`, checkpoint mais recente `0063-obstacle-course-minigame.md`.

## Execução longa

- Comando `make benchmark-combat-100k`, sessão `14503`, retomada após a sessão 59743 terminar com exit 143 em 80.352 partidas; o manifesto preservou os lotes completos. Manifesto `.agent/evidence/ai-combat-benchmark-progress.json`.
- Última observação: 90.720/100.000 partidas. 210 lotes. seed 2235. zero timeouts (2026-12-04 22:30:41 UTC); consultar o manifesto mutável para o número atual. Progresso é resumível e todos os lotes registrados têm hashes distintos.
- Não editar durante a execução as entradas hashadas pelo runner: `tools/run_ai_style_matrix.gd`, `tools/run_ai_combat_benchmark.py`, `scripts/arena.gd`, `scripts/combat_agent.gd`, `scripts/competitive_capacity.gd`, `content/combat_tuning.json`, `content/competitive_loadout_sources.json`, `content/classes.json`, `content/elements.json`, `content/fusions.generated.json`, `content/arena_roster.json`.
- Próxima ação: monitorar a mesma sessão/manifesto; ao concluir, auditar cobertura, resultados, anomalias e desequilíbrio antes de calibrar. O desbalanceamento vermelho/azul observado em amostras anteriores segue sem resolução; nenhum gate aprovado.

## Unidades recentes

- `0052-mosslight-backdrop.md`: imagem 2D original 640×360, pipeline determinístico e portal alinhado; import, smoke, validador e captura OpenGL revisada. A licença global de redistribuição aguarda definição do projeto.
- `0053-equipment-inventory-store.md`: bolsa persistente separada do XP, seis charms animais, moedas, compra/venda, claims idempotentes e equipamento por criatura; smoke e validador passaram.
- `0054-equipment-exploration-shop.md`: comerciante animal na exploração. B abre por proximidade; G dá uma única recompensa de 100 tokens; 1–6 compra, Q escolhe criatura, `[`/`]` escolhe item e E equipa; câmera centraliza durante a loja. Smokes de loja, bosque, fluxo de cenas e inventário, validadores e captura OpenGL passaram.
- O equipamento ainda não altera atributos no combate PvE. A recompensa do comerciante é a única fonte de tokens integrada; modos Casual/Free ainda precisam de equipamento em seus estratos e matching.
- Captura da loja: `.agent/evidence/exploration-shop-1280x720.png`, hash `d09639ce812640d8a81c8f53014c9e8f9fb0d6362192dbf582eb417731f88a41`. Relatório: `.agent/evidence/equipment-exploration-shop-v1.md`.

- `0056-mosslight-audio.md`: trilha original de 16 s no bosque e loop checado; runtime gráfico inicia reprodução, backend headless evita recursos órfãos. Evidência `.agent/evidence/mosslight-audio-v1.md`; revisão auditiva pendente.
- `0057-ground-race-minigame.md`: corrida 2D integrada ao bosque, com recorde, recompensa idempotente e sinal original; evidência `.agent/evidence/ground-race-minigame-v1.md`.
- `0058-treasure-hunt-minigame.md`: caça diária direcional e determinística com chime; evidência `.agent/evidence/treasure-hunt-minigame-v1.md`.
- `0059-precision-trial-minigame.md`: mira de sementes móveis, precisão, recorde/recompensa e ping; smokes, fluxo, captura e validadores passaram. Evidência `.agent/evidence/precision-trial-minigame-v1.md`. GATE-14 3/12 naquele checkpoint, 4/12 após a unidade seguinte e agora 6/12, ainda em andamento.
- Snapshot atual em `.agent/evidence/gate-progress-audit-v8.md`: 16 `IN_PROGRESS`, 5 `NOT_STARTED`, zero `VERIFIED`; GATE-14 permanece em andamento após 7/12 minigames. É apenas acompanhamento; os 21 gates ainda precisam de pacotes de aceitação integrais.

## Próximos trabalhos após o laboratório

1. Aplicar equipamento PvE e recompensas de atividade ao runtime sem afetar Competitive normalizado.
2. Usar equipamento/progressão persistentes no matching Casual e no modo Free com aviso.
3. Continuar os gates integrais de combate, conteúdo, arte, mundo, multiplayer, minigames, desempenho, segurança, regressão e exports PC segundo `ROADMAP.md` e `ACCEPTANCE_CRITERIA.md`.

Preservar o arquivo preexistente e não versionado `goal` e o manifesto mutável do benchmark. Não publicar nem distribuir externamente.

- `0060-elemental-memory-minigame.md`: Padrão Elemental v1; teste e fluxo gráfico passaram; GATE-14 4/12. Oito minigames seguem pendentes.

- `0061-aquatic-race-minigame.md`: Corrida das Águas v1 verificada; GATE-14 5/12. Próxima unidade de catálogo: Circuito Aéreo.

- `0062-aerial-circuit-minigame.md`: Circuito Aéreo v1 verificado; GATE-14 6/12. Próxima unidade de catálogo: Corrida de Obstáculos.

- `0063-obstacle-course-minigame.md`: Trilha de Obstáculos v1 verificada; GATE-14 7/12. Próxima unidade de catálogo: Sobrevivência por Ondas.
