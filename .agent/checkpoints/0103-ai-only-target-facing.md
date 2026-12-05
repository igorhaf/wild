# Checkpoint 0103 — orientação do AI-only e matriz espelhada atual

- Task: `arena.ai_target_facing_after_cross_v1`, subunidade de `arena.multifighter_modes`.
- Mudança: em cada captura de decisão do AI azul, a direção horizontal passa a refletir o alvo ativo; isso corrige ataques com orientação antiga após cruzamento.
- Evidência: `.agent/evidence/ai-mirror-matrix-v2.md` e `.agent/evidence/ai-mirror-matrix-v2.json`.
- Verificação: `ai_only_smoke` e `make test` integral passaram. A matriz completa de 12 lutas foi repetida antes/depois; resultado permaneceu idêntico e com 3/6 pares ainda favorecendo Red.
- Limite: comportamento corrigido não removeu a assimetria principal nem satisfaz balanceamento. Tarefa pai e GATE-05 continuam abertos.
- Próxima subunidade: `arena.ai_mirror_actor_schedule_trace_v1`, localizar a primeira divergência de estado por criatura em duas orientações espelhadas.
