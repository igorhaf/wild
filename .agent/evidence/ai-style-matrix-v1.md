# Laboratório AI-only com fusões, equipes e recuo de longa distância v8

Data: 2026-12-04
Implementação: `1e9884d`
Relatório: `ai-style-matrix-v1.json`
SHA-256: `bd173e66533b691fa18a07814fb0fec7d4b05b0785c140edcc279aed44928118`

## Carga verificada

Matriz determinística em 60 Hz com 12 estilos. Duelos 1v1 de loadouts-base/fundidos: 288 combates; equipes AI-only 2v2 com suporte: 144 combates (12 estilos × 6 pares × 2 orientações). Total: **432/432 completos, zero timeout**. A matriz de equipe inclui todas as 12 classes e 12 elementos. Duas execuções foram byte-idênticas.

## Resultado e alertas

- Duelos: 115/144 pares espelhados invariantes, 29 divergentes.
- Equipes: 44/72 resultados espelhados trocaram vencedor de lado; 28/72 mantiveram o lado vencedor.
- Vitórias 2v2: 48 azuis, 96 vermelhas — vantagem vermelha forte e não explicada.
- Telemetria 2v2: 167 ações de suporte, 1.990,415184 HP curados.
- Projéteis long range no recorte n=24 anterior: 419 disparos/411 acertos (98,1%); diagnóstico insuficiente para tuning.

## Correção observada

Trace por decisão revelou que o líder vermelho só consultava movimento quando a hitbox corpo a corpo não alcançava o alvo. A política `long_range` portanto não recuava quando o alvo entrava abaixo de 145 unidades, se a hitbox melee já intersectava. Agora o líder vermelho executa o recuo da política nesta faixa; limite mínimo usa `AI_PROJECTILE_MIN_RANGE`. A telemetria de decisão está desligada por padrão e habilitada apenas pelo runner de trace.

No trace do par espelhado Ember/River Otter, azul ainda venceu ambas. O vermelho passou de 2 para 6 disparos no primeiro confronto após a correção, e registrou 89/67 decisões de recuo nos dois lados espelhados; no segundo o vermelho continuou com 7 disparos. Em toda a matriz 2v2, o agregado passou de 49–95 para 48–96, variação pequena e sem explicação da vantagem geral. Isso valida comportamento de recuo em dois cenários; não prova equilíbrio.

## Testes e evidências

- `make benchmark-styles` duas vezes: 432/432 completos, saída idêntica com SHA-256 acima.
- `make trace-team-target` duas vezes: trace idêntico, SHA-256 `e2ca274c0b417af9ef7443eed999de4f5fd1e1b3249dabb0d18f5b36d00cc13a`. Ambos os confrontos completam; trace registra decisão real, alvo, direção, run, ação e estado RNG.
- `make test`: PASS — import Godot, onze smokes de gameplay, validadores de assets/proveniência e conteúdo.
- Trace: `.agent/evidence/ai-team-nearest-target-trace-v1.json` e `.md`.

As 100.000 lutas, progressão estratificada, explicação da vantagem vermelha, validação humana e todos os gates seguem pendentes. Nenhum gate de equilíbrio foi aprovado.
