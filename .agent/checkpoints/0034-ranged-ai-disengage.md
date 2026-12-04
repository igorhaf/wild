# Checkpoint 0034 — recuo de IA à distância curta

Data: 2026-12-04

## Unidade

`arena.ai_ranged_disengage_v1`: corrigir a decisão de movimento do agente vermelho long range e verificar a execução real da intenção.

## Implementação e evidência

- Commit: `1e9884d` (`fix(arena): let ranged AI disengage inside melee range`).
- O ramo vermelho chama a política de movimento em distâncias abaixo do limite de projétil mesmo se a hurtbox estiver dentro da hitbox melee.
- Trace de decisão (modo diagnóstico desligado por padrão): 89 e 67 intenções de recuo abaixo do alcance em partidas espelhadas; projéteis vermelhos 6 e 7. Ambos os duelos terminaram com vitória azul.
- Matriz AI: 432/432 completas, zero timeout, duas saídas idênticas SHA-256 `bd173e66533b691fa18a07814fb0fec7d4b05b0785c140edcc279aed44928118`.
- Trace AI repetido byte-idêntico SHA-256 `e2ca274c0b417af9ef7443eed999de4f5fd1e1b3249dabb0d18f5b36d00cc13a`.
- `make test`: PASS (Godot import, onze smokes, validadores de assets/proveniência/conteúdo).

## Limites

A correção aumentou disparos vermelhos em um espelho, mas a matriz 2v2 geral segue com 96 vitórias vermelhas e 48 azuis. A causa da vantagem ampla permanece aberta. Nenhum gate de equilíbrio aprovado; progressão estratificada e pelo menos 100.000 combates continuam pendentes.

Próxima ação: ampliar trace para estilos e espécies adicionais, estratificar progressão sob teto PvP e seguir para o workload de 100.000 partidas. Goal ativo, sem publicação/distribuição.
