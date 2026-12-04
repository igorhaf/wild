# Matriz preliminar de estilos AI-only v1

Data: 2026-12-04  
Implementação: `1a0a3a7`  
Relatório determinístico: `ai-style-matrix-v1.json`  
SHA-256: `c0d5dcf4bc03235399b7cb0e711c0b1f2c243f936e36e52bc33d3d6fbcc434c3`

## Escopo e resultado

O runner `make benchmark-styles` usa a arena real em simulação headless de 60 Hz e seed 2026. Para cada estilo, executa os seis pares não ordenados do elenco-base (`ember_fox`, `moss_badger`, `river_otter`, `amber_beetle`) em ambas as posições: 5 estilos × 6 pares × 2 orientações = 60 partidas. Cada combate tem limite explícito de 7.200 ticks. O JSON registra vencedor, duração, HP final, métricas por lado e hash de estado.

Estilos ligados e cobertos por teste de replay: `aggressive`, `defensive`, `opportunistic`, `beginner` e `random_controlled`. As 60 partidas terminaram sem timeout. Em 27 dos 30 pares espelhados (estilo × par de criaturas), vencedor e lado vencedor foram invariantes; três pares ainda divergiram. A matriz foi executada duas vezes e o arquivo foi idêntico: SHA-256 acima.

O resumo por estilo contém número de partidas completas, vitórias por criatura, duração média, dano médio e média de acertos geométricos. Não há intervalo de confiança nesta amostra pequena e não foi feita calibração dos valores de combate.

## Verificação

- `make benchmark-styles` duas vezes: 60/60 completas em cada execução; `cmp` confirmou JSON idêntico.
- `make test`: PASS — import Godot, onze smokes de gameplay e validadores de ativos/proveniência e conteúdo.
- `ai_only_smoke`: confirma replay fixo para beginner/opportunistic, defensive e controlled-random, estilos no registro de telemetria e decisões diferentes do baseline agressivo.

## Limites e trabalho restante

Este resultado é diagnóstico e não aprova nenhum gate. A especificação pede 12 estilos; aqui há cinco. A amostra usa somente as quatro criaturas-base, sem estratificação por classe, elemento, fusão, nível ou composição. Trinta comparações laterais não demonstram equilíbrio estatístico. O espelho Ember Fox × Amber Beetle ainda diverge em alguns estilos; a causa de interrupção/ordem de resolução permanece aberta. O laboratório precisa ampliar cenários, emitir relatórios de anomalias e intervalos apropriados e executar ao menos 100.000 combates completos. Casual, competitivo normalizado por orçamento, modo livre com aviso e demais requisitos do jogo continuam pendentes.
