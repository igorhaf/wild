# Diagnóstico de stall — benchmark AI v2, seed 2056

- Manifesto: `.agent/evidence/ai-combat-benchmark-100k-v2-progress.json`. Os 30 lotes até seed 2055 (12.960/100.000) permanecem íntegros, todos completos e sem timeout de combate. Hashes de `scripts/arena.gd`, `tools/run_ai_style_matrix.gd` e regras/content conferem com o manifesto.
- Tentativa 1, guarda original 180 s: Godot permaneceu ativo sem saída até `MAX_BATCH_SECONDS`; runner registrou `stalled_batch_timeout`, `stalled_seed=2056`.
- Diagnóstico de recuperação: scan/import oficial do editor Godot passou em ~1,6 s. Reexecução controlada do mesmo runner/seed com `MAX_BATCH_SECONDS=600` definido somente no processo carregado (sem alterar `tools/run_ai_combat_benchmark.py`) também excedeu o guarda. Nenhum relatório parcial foi criado; o agregado continua 12.960.
- Observabilidade durante o guarda estendido: um processo Godot, memória estável (~197 MB RSS); CPU acumulada ~64 s em ~10 min de parede, processo muitas vezes em `hrtimer_nanosleep`. Isso não confirma deadlock nem duração natural do seed; a causa permanece indeterminada.
- A sessão runner terminou; PIDs não estão ativos. Não repetir o seed sem instrumentação de progresso por confronto/tick e uma explicação reproduzível. A próxima investigação pode usar uma cópia diagnóstica temporária de `run_ai_style_matrix.gd`, preservando os inputs e manifesto oficiais. Nenhum critério ou resultado foi descartado.


Diagnostic artifacts: `.agent/evidence/ai-style-matrix-diagnostic-2056-cap7200.json` (431/432 complete) and `.agent/evidence/ai-style-matrix-diagnostic-2056-cap14400.json` (431/432 complete); logs `.agent/logs/ai-style-matrix-diagnostic-2056.log` and `.agent/logs/ai-style-matrix-diagnostic-2056-cap14400.log`. Official matrix source SHA-256 remains `eb56721abcbeb71571ead078901dbdb47a7a2cd43cfd15bf389318abebd7fa97`; both diagnostic copies were temporary and did not alter it.
