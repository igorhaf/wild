# Checkpoint 0134 — follow-ups de simetria AI-only avaliados e revertidos

- Goal ativo: concluir Anima Wilds 1.0 conforme a especificação integral.
- Tarefa pai `arena.competitive_casual_free_modes` segue `in_progress`. Filho operacional `arena.ai_mirror_followup_experiment_reverted_v1` encerrado.
- Extensões do tracer (escala de ataque, stagger meter, quantização de posição documentada) permaneceram; mudanças temporárias de recuperação/reset/disponibilidade de IA foram revertidas após o smoke `ai_only_smoke` falhar em dano dos dois lados.
- Baseline confirmado: SHA atual de `scripts/arena.gd` coincide com input da matriz v3 `6d3035e34453884dad36c11a4cc465f8ec26d302d42d2a9fa007eb2ed2a1b408`. Baseline do confronto AI-only retorna 10/5 hits e 99,282524/48,636 dano; não repetir matriz sem código de gameplay alterado.
- O relatório do experimento registra a falha e a comparação. `git diff --check` PASS; JSON de estado/tarefas/matriz/trace parseados. A tarefa pai Casual/Free foi atualizada com a evidência v3 e segue aberta.
- PID 273373 e processos preexistentes preservados. `make test` integral adiado; GATE-08 aberto.
- Próxima ação: avançar a aceitação arena a partir do baseline comprovado e investigar divergências apenas com hipótese e regressão mínima representativa.
