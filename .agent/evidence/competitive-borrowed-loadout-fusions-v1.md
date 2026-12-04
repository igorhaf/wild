# Fusões no draft competitivo local

Data: 2026-12-04 · Ruleset v0.1.0 · Matriz v20 SHA-256 `5cb8156f1412c036413d869c6e1b2997e8b07d2677fdc2074e0706d3e718b29c` · captura SHA-256 `2b4bbd85129af5d66baa0433891dd406ed32f9c9ace23ad1e25b023fcb5070db`

## Implementação

O draft permite escolher classe/elemento base ou uma fusão de cada catálogo. As 66 fusões de classe e as 66 elementais estão listadas por ID e disponíveis para empréstimo. Uma fusão substitui o respectivo poder-base selecionado, e a mesma configuração é aplicada ao combatente humano e ao oponente IA. Ambas as fichas usam o projetor ativo de 15 dimensões/45 pontos. Evolução e recompensas continuam desativadas. O torneio público não foi alterado.

## Verificação

O smoke exercita `guardian__warrior` e `fire__water`, verifica flags e loadout efetivo nos dois lados, limites e soma 45, combate real e isolamento de perfil. `make test` e validação de conteúdo passaram. A matriz rodou duas vezes: 432/432 resultados completos, JSON byte-idêntico; 288 duelos + 144 lutas 2v2. Duelos 168–120 para vermelho; equipes 92–52 para vermelho; 32/144 espelhos divergentes. A captura foi atualizada e inspecionada.

## Limites

Ainda faltam fontes de capacidade de equipamento/progressão, modos casual/livre/online, amostra de 100.000 partidas, aprovação de equilíbrio e todos os demais gates. A evidência não declara gates aprovados.
