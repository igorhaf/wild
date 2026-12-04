# Checkpoint 0024 — estilos iniciais de agentes de combate

Date: 2026-12-04  
Implementation commit: `1a0a3a7`

## Entregue

- Cinco políticas de agente determinísticas conectadas às decisões da arena AI-only: agressiva, defensiva, oportunista, iniciante e aleatória controlada.
- Identidade/seed de agente estável; RNG determinístico faz parte do hash de estado.
- Runner headless percorre os seis pares de espécies-base em ambos os lados para cada política, coleta telemetria de combate e registra timeout com guarda de 7.200 ticks.

## Verificação

- `make benchmark-styles`, duas execuções: 60/60 completas, zero timeouts; saída byte-idêntica, SHA-256 `c0d5dcf4bc03235399b7cb0e711c0b1f2c243f936e36e52bc33d3d6fbcc434c3`.
- 27/30 pares espelhados mantiveram espécie vencedora e inverteram o lado; três divergiram.
- `make test`: PASS — import, onze smokes de gameplay, validadores de ativos/proveniência e conteúdo.

## Limites

A tarefa maior `arena.combat_lab` continua em andamento. A matriz cobre cinco dos doze estilos obrigatórios e apenas quatro espécies-base; ainda faltam variações por classe, elemento, fusão e progressão, análise estatística/anomalias e 100.000 partidas completas. As divergências laterais permanecem abertas. Nenhum gate de balanceamento foi aprovado e não há mudança na regra de torneio não ranqueado.
