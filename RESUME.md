# Retomada — Goal único Anima Wilds 1.0

- Goal nativo `01a23e5c-67fe-7a61-b23f-4db0c543bf17` ativo; projeto separado de Orbit. Preserve o arquivo preexistente `goal` e não o inclua em commits.
- Tarefa atual: `arena.combat_lab`; checkpoint 0051. O runner `tools/run_ai_combat_benchmark.py` é resumível, usa seeds e estilos cruzados, agrega métricas/ICs/anomalias e impede mistura de versões por hashes.
- Smoke validado: 864/864 em seeds 2026 e 2027, zero timeout, 132 pares de estilo orientados, 12 classes/elementos, 66+66 fusões e 28 combinações equipamento/faixa. Retomada entre dois processos comprovada. `make test` passou. Evidência `.agent/evidence/ai-combat-benchmark-smoke.md/json`.
- Sinal desfavorável mantido: 492 vitórias vermelhas/372 azuis; IC Wilson vermelho 53,6–60,2%. Isto não comprova equilíbrio nem aprova gate.
- Próximo passo: executar `make benchmark-combat-100k` (100.224 lutas, estimativa ~2 h). O manifesto padrão é `.agent/evidence/ai-combat-benchmark-progress.json`; retomar com o mesmo comando. Não alterar fontes hashadas durante a execução.
- Casual/Free continua incompleto por não integrar equipamento persistente. Consulte `.agent/tasks.json`, `.agent/state.json`, `ROADMAP.md` e `PROJECT_SPEC.md`.
- Unidade visual paralela recém-concluída: cenário Mosslight reproduzível em `assets/backgrounds/`, integrado à exploração e inspecionado em `.agent/evidence/exploration-mosslight-1280x720.png`; checkpoint `0052-mosslight-backdrop.md`. `make import`, smoke focal e `tools/validate_assets.py` passaram. Licença de redistribuição da arte aguarda definição da licença open source do projeto. Não altere entradas hashadas do benchmark.

- Benchmark retomado na sessão `45099`; manifesto em `in_progress`, 11.232/100.000 partidas completas em 26 lotes, último seed 2051 (observado 2026-12-04 20:43:52 UTC). Execução continua pelo mesmo comando e preserva hashes de entrada.
- Unidade independente de inventário concluída: `equipment_inventory.gd` e catálogo econômico persistem bolsa/moeda e equipamento por criatura; smoke focal e `validate_content.py` passaram. Checkpoint `0053-equipment-inventory-store.md`. Integração com prêmio PvE, loja/interface e runtime ainda falta; Competitive continua isolado.

- Benchmark observado em 17.280/100.000 lutas, 40 lotes, seed 2065 (2026-12-04 20:51:01 UTC); sessão 45099 continua ativa. Não editar os arquivos hashados.
