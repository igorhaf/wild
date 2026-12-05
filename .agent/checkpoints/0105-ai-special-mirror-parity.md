# Checkpoint 0105 — paridade de efeitos especiais AI-only

- Tarefa: `arena.ai_mirror_special_resolution_trace_v2`.
- Corrigido o status Vento `push` no caminho vermelho, que aplicava a direção ao contrário. Adicionados asserts espelhados por criatura.
- Corrigida a comparação de alcance do especial azul para incluir exatamente a mesma fronteira que o caminho vermelho. Smoke cobre o limite de Amber Beetle nos dois lados.
- Especial vermelho AI-only agora ativa após o consumo da intenção azul e antes do avanço das fases de especial.
- `ai_only_smoke` e `make test` passaram. Trace e matriz completa foram repetidos duas vezes; trace SHA `14a383311a0c69b7a431b527e8e97c322274620f28cd1f65c71aa5737315d11e`; matriz JSON SHA `4df2d478b0987a5ebb5291de65f13d9fc33ca40880888c512c485f90ecbc7b08`.
- Estado: 12/12 lutas completas, sem unresolved, mas ainda 3/6 pares com Red vencendo ambas orientações. A diferença posicional no impacto Vento foi removida; divergências de timer de especial e causa das vitórias Red permanecem. Não aprova GATE-05.
