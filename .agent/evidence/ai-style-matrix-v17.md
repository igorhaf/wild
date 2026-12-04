# Matriz AI-only: projeção comum e schema de 15 dimensões v17

Data: 2026-12-04

Relatório: `ai-style-matrix-v1.json`
SHA-256: `e6ac3f28e9e5d25de4a4997fa203fd038cc4a6dbe9fd4649b484b44963bfede3`

## Mudança técnica desta unidade

Os normalizadores parciais de classe e criatura agora compartilham `CompetitiveCapacity.project`, uma projeção determinística bounded water-filling. Um schema experimental foi acrescentado para as 15 dimensões da especificação com 45 pontos (rating neutro 3 por dimensão), bindings de fonte, intervalos, direções e efeitos runtime previstos. O smoke verifica o vetor neutro, trades especializados, limites e conservação exata.

O schema unificado **não está integrado ao runtime por loadout**. Esta matriz continua usando dois pools independentes: classe 15 pontos e criatura 30 pontos. A projeção comum refatorada preserva esse comportamento parcial; cura, sinergias e passivos não foram ativados no combate.

## Amostra e diagnóstico

432/432 partidas completas, zero pendentes: 288 duelos e 144 partidas em equipe. Duas execuções geraram JSON idêntico, SHA-256 `e6ac3f28e9e5d25de4a4997fa203fd038cc4a6dbe9fd4649b484b44963bfede3`.

- Duelos: 168 vitórias vermelhas e 120 azuis.
- Equipes: 85 vitórias vermelhas e 59 azuis; 169 ações de suporte, 1971.544 HP curados.
- Espelhos laterais: 108 invariantes e 36 divergentes em 144 pares.
- Alertas Wilson não ajustados: 26.

O viés vermelho persiste; a matriz é diagnóstica, não prova de balanço ou gate.

## Verificação e limites

`competitive_capacity_smoke`, `class_mechanics_smoke`, `validate_content.py` e `make test` passaram. O smoke dedicado confirma as 15 chaves exatas, rating neutro preservado, projeção 45 pontos, limites e determinismo. A matriz v16 foi preservada em `ai-style-matrix-v16.md/json`.

Próximo: gerar fontes reais por combinação espécie/classe/elemento/fusão, aplicar o vetor unificado a ambos os lados e provar cada efeito no runtime; depois criar modo competitivo com loadouts emprestados. A especificação integral, 100.000 partidas e todos os gates continuam pendentes.
