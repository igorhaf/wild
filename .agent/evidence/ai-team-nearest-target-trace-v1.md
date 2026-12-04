# Trace de alvo 2v2 — long range

Data: 2026-12-04
Ferramenta: `42c5034` (`make trace-team-target`)
Trace JSON SHA-256: `973dcda956ba3d82d6adaff835141a0c3ecd2a6b705a16e69e4e86b3e2a57333`

## Cenário

Duas lutas reproduzíveis 2v2, estilo `long_range`, seed 2026, par Ember Fox/River Otter e classes/elementos espelhados (Guardian/Nature contra Berserker/Earth). Captura telemetria de cada ação ofensiva/suporte, HP, times, posições, estados, projéteis, alvo primário mais próximo e snapshots a cada 30 ticks. Duas execuções produziram o mesmo trace byte a byte.

## Observações registradas

- Ember no azul vs Otter no vermelho: azul venceu no tick 1575. Líder azul: 12 disparos/11 acertos; vermelho: 2/2. Um snapshot no tick 90 registra o alvo azul a 244,15 unidades e o alvo vermelho (apoio River Otter azul) a 183,60. No tick 270, esse alvo vermelho estava a 142,32, abaixo do alcance mínimo de projétil de 145.
- Otter no azul vs Ember no vermelho: azul venceu no tick 1659. Líder azul: 12/12 projéteis; vermelho: 7/7. No tick 90, ambos escolheram Amber Beetle (apoio oposto) a aproximadamente 244–245 unidades.
- Ambos os líderes permaneceram inicialmente nos pontos espelhados da arena; companheiros convergiram e começaram a troca de dano. O suporte em cada lado agiu uma vez por partida neste recorte.

Os dados mostram que a distância do alvo e sua seleção variam entre lados; o líder vermelho, em uma das orientações, passa a selecionar um alvo abaixo do alcance de disparo. O trace não captura a intenção interna completa de movimento do agente e não prova a causa raiz do viés nem que mirar/sair do alcance seja a única causa. Não alterar dano/alcance com base neste recorte.

## Verificação

- `make trace-team-target` duas vezes; hash idêntico acima.
- As duas partidas encerraram; nenhum timeout.
- A primeira tentativa do script falhou em inferência de tipo para os totais de HP; os tipos foram declarados explicitamente e as duas execuções finais passaram.

Próximo: registrar intents de movimento/decisão por tick e replicar o diagnóstico com mais pares, estilos e composições. A matriz de 432 partidas continua diagnóstica e o gate de equilíbrio permanece aberto.
