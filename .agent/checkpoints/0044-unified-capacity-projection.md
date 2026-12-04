# Checkpoint 0044 — projeção comum e schema de 15 dimensões

- Task: `arena.unified_capacity_projection_v1`, concluída como fundamento matemático/schema, não como runtime integrado.
- Alterações: `CompetitiveCapacity.project` implementa bounded water-filling genérico e foi ligado aos pools parciais existentes; configuração declara 15 dimensões, fontes, ranges, direção, efeitos-alvo e orçamento experimental 45 (neutro 3/dimensão). Report inclui `runtime_integrated=false`.
- Verificação: `competitive_capacity_smoke`, `class_mechanics_smoke`, `validate_content.py` e `make test` passaram. `make benchmark-styles` duas vezes: 432/432, 0 pendências, SHA JSON `e6ac3f28e9e5d25de4a4997fa203fd038cc4a6dbe9fd4649b484b44963bfede3`.
- Diagnóstico de combate não mudou de natureza: duelos 168–120 vermelho, equipes 85–59 vermelho, 36/144 espelhos divergentes, 26 alertas Wilson; nenhum gate aprovado.
- Limite: o schema de 15 dimensões não está aplicado ao runtime do loadout; pools classe 15 e criatura 30 seguem separados. Curar/sinergias/passivos, modo competitivo do cliente e benchmark 100.000 pendentes.
- Próximo: implementar a coleta/projeção/aplicação do vetor completo por loadout para os dois lados e validar efeitos observáveis antes de migrar matriz/gates.
