# Matriz AI-only com orçamentos parciais de classe e criatura v11

Data: 2026-12-04

Relatório: `ai-style-matrix-v1.json`

SHA-256: `171aa3640f091bff2e855ce4040da73754b8e635f774c5b9afea7ce59df24cfa`

## Orçamentos no laboratório

A matriz projeta os ratings de classe `attack`, `defense`, `mobility`, `control` e `support` para soma exata de 15 pontos (1–5) e, separadamente, os atributos de espécie `base_damage`, `special_damage`, `speed` e `reach` para 12 pontos (1–5). Ambos usam `bounded_water_filling`; os ratings de criatura são convertidos linearmente de e para os intervalos observados no roster. O runner ativa a regra antes de carregar a arena e a assinatura de estado inclui os limites e os perfis normalizados. O smoke verifica soma, limites e determinismo; o validador exige que os limites de entrada coincidam com o roster.

Esta capacidade ainda é parcial: faltam HP como orçamento configurável, energia, recuperação, DPS/combo, invulnerabilidade, cura e custo de passivos/sinergias. O modelo funciona apenas no runner AI-only; o cliente não tem modo competitivo normalizado ou loadouts emprestados, e o torneio público não usa esta regra.

## Amostra e diagnóstico

A matriz fixa a 60 Hz executou 288 duelos base/fundidos e 144 partidas 2v2, totalizando **432/432 partidas completas e zero timeout**. Incluiu 66 fusões de classe e 66 elementais na cobertura estratificada.

- Duelo: 179 vitórias vermelhas e 109 azuis; 103/144 pares laterais mantiveram o vencedor por criatura e 41 divergiram.
- Equipe: 95 vitórias vermelhas e 49 azuis; 179 ações de suporte e 2.031,802103 HP curados.
- 48 pares classe-elemento foram cobertos; 22 intervalos de classe tiveram IC Wilson não ajustado sem 50% e o detector registrou 41 divergências laterais.

Duas execuções completas de `make benchmark-styles` produziram saída JSON byte-idêntica, SHA-256 `171aa3640f091bff2e855ce4040da73754b8e635f774c5b9afea7ce59df24cfa`. O viés vermelho permanece diagnóstico; não foi corrigido por ajuste manual. Amostra de bots não demonstra equilíbrio humano.

## Verificação e limites

`make test`: PASS — import Godot, 12 smokes de gameplay, validação de assets/proveniência e conteúdo. Nenhum gate de balanceamento, normalização integral, multiplayer ou distribuição foi aprovado. A evidência da versão anterior, somente com orçamento de classe, está preservada em `ai-style-matrix-v10.md/json`; os efeitos de classe sem normalização estão em v9.
