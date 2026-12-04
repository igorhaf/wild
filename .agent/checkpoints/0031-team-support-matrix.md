# Checkpoint 0031 — matriz AI 2v2 com suporte

Data: 2026-12-04

## Unidade

`arena.team_support_matrix_v1`: simular partidas locais completas 2v2 dentro da matriz determinística de estilos.

## Implementação e evidência

- Implementação: commit `3149946` (`feat(arena): benchmark autonomous team support`).
- AI-only aceita 1v1 ou composição 2v2 e recria companheiros após selecionar criaturas; o agente azul persegue oponente ativo mais próximo. Os companheiros executam a política de suporte real.
- Cobertura da unidade: 12 estilos × 6 pares de criaturas × 2 orientações = 144 partidas 2v2; 12 classes e 12 elementos incluídos.
- Total da matriz v6: 432/432 partidas completas, zero timeout (288 duelos existentes + 144 equipe).
- Suporte 2v2: 218 ações; cura agregada 2.620,661884. Vitórias azul/vermelho: 102/42; 42/72 espelhos trocaram o vencedor de lado, sinal de forte viés azul para investigar.
- `make benchmark-styles` repetido duas vezes, JSON idêntico; SHA-256 `f88a71646b4837993a617ed9317514f562884887ad23aba9e2e1f87d3e55b76c`.
- `make test`: PASS; importação, onze smokes, validadores de ativos/proveniência e conteúdo.

## Limites

A matriz é diagnóstica e pequena; não ajustamos valores para forçar simetria. Ainda faltam progressão estratificada/teto competitivo, contrajogo e análise das anomalias, e pelo menos 100.000 combates completos. Nenhum gate de equilíbrio aprovado.

Próxima ação: estratificar níveis/progressão com limite de stats PvP, traçar a assimetria 2v2/duelos, aumentar amostras de projéteis e ampliar o workload determinístico. Goal permanece ativo; sem publicação/distribuição.
