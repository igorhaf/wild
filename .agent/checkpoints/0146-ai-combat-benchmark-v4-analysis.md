# Checkpoint — análise do benchmark de combate AI-only v4

- Data: 2026-12-05
- Tarefa: `arena.combat_lab.current_source_100k_v4`
- Dependências: `arena.combat_lab`, `arena.ai_adaptive_partial_boundary_v1`.

## Resultado

- Manifesto `.agent/evidence/ai-combat-benchmark-100k-v4-progress.json`: complete; 100.224/100.000; 232 batches de 432; seeds 2026–2257 contíguas; 0 timeouts.
- Modos: 66.816 duelos, 33.408 combates de equipe. Todos os 11 hashes das regras/conteúdo/agente/matriz conferem.
- Reexecução determinística do seed final 2257: 432/432, output SHA-256 `3d3263fad4428a42c0de667f7a4c3d96fd83496e09ea2b2170f9d92b7e3f0d9a`, idêntico ao SHA do batch oficial.
- Execução Godot acumulada: 14,755.625s, média 63.602s por batch (soma dos tempos de batches; overhead/wait entre processos não incluído). Sem comparação A/B, nenhum ganho de paralelização alegado.
- `make analyze-combat-100k-v4` gerou `.agent/reports/ai-combat-benchmark-100k-v4.md`, incluindo intervalos Wilson, classes, elementos, fusões, estilos, 144 pares, 28 estratos de equipamento/progressão e contagens de anomalia.

## Revisão

- Blue 50,12% (IC95% 49,81–50,43), sem evidência de vantagem global por lado nesta simulação. Em equipe, Blue 16.053 e Red 17.355: sinal para investigação de orientação/composição.
- Sinalizações fora da faixa inicial: 2 classes, 6 elementos, 14 fusões de classe, 14 fusões elementais. Diferenças de estilo também são grandes; investigar capacidade de política e interações antes de mexer em atributos.
- `failed_seed=2212`/`failure_tail` no manifesto refletem erro transitório de carregador de PNG; existe batch completo do seed 2212 e a coleta concluiu. Histórico preservado, zero timeout final.
- Wilson é nominal e não ajusta dependência dos pareamentos, comparações múltiplas ou seleção posterior; self-play não demonstra equilíbrio humano.

## Critério e limite

Coleta, estratificação, completude, integridade e reprodução: PASS. Análise sinaliza trabalho causal futuro; calibração e aprovação de GATE-07: pendentes. Nenhum gate global aprovado.

## Rastreabilidade

- Relatório: `.agent/reports/ai-combat-benchmark-100k-v4.md`
- Replay: `.agent/evidence/ai-style-matrix-replay-seed-2257.json`
- Gerador do relatório: `tools/analyze_ai_combat_benchmark_v4.py`; alvo `make analyze-combat-100k-v4`.
