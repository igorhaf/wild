# Projeção compartilhada de capacidade

Data: 2026-12-04
Task: `arena.unified_capacity_projection_v1`

`CompetitiveCapacity.project` agora contém o bounded water-filling genérico usado pelos dois normalizadores parciais existentes. O JSON define também os 15 ratings obrigatórios, seus source bindings/intervalos, orçamento experimental 45 (15 × neutro 3), direção de recuperação e efeitos-alvo. A configuração foi adicionada ao relatório como preview com `runtime_integrated=false`.

## Evidência

- Smoke do projetor: PASS — vetor neutro permanece em 3, vetores especializados mantêm tradeoffs, soma fecha em 45, ratings ficam em [1,5], repetição idêntica.
- `class_mechanics_smoke`, validador de conteúdo e `make test`: PASS.
- Matriz repetida: 432/432 completas, 0 pendentes, JSON idêntico SHA-256 `e6ac3f28e9e5d25de4a4997fa203fd038cc4a6dbe9fd4649b484b44963bfede3`. Resultados seguem vermelho 168–120 duel e 85–59 equipe, sem gate de balanceamento.

## Limite desta unidade

O vetor de 15 dimensões ainda não alimenta os loadouts de combate. Os 15 pontos de classe e 30 pontos de criatura continuam separados. `runtime_integrated=false` é registrado no JSON; portanto esta entrega estabelece a projeção comum e seu schema, não afirma capacidade competitiva completa. Próxima tarefa: compor fontes por loadout real, aplicar os quinze ratings nos dois lados e verificar vida, energia, força, velocidade, mobilidade, defesa, alcance, controle, recuperação, DPS, combos, invulnerabilidade, cura, sinergias e passivos no runtime.
