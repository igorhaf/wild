# Evidência — matriz AI-only espelhada v1

Data: 2026-12-04
Unidade: `arena.ai_mirror_matrix_diagnostic`
Runner: `make benchmark-mirror`

## Cobertura executada

O runner percorre os seis pares não ordenados das quatro criaturas-base e joga cada par nos dois lados da arena: 12 combates AI-only completos no tick fixo de 60 Hz, limite de 7.200 ticks por partida. Registra vencedor, HP, duração, hash final e telemetria por lado. Timeout é representado como `timeout`, sem resultado inventado.

O relatório JSON está em `.agent/evidence/ai-mirror-matrix-v1.json`. Duas execuções independentes de `make benchmark-mirror` produziram byte a byte o mesmo SHA-256: `dd675782898d0c2bec201a2385a4ed6abf70d1e96aed13314fb7000a550f2b30`.

## Resultados observados

- 12/12 partidas terminaram; zero timeouts.
- Decisões dos dois bots consultam a mesma fotografia do começo do tick e as intenções de ataque são enfileiradas antes das animações avançarem. O runner grava o trace por tick do par discrepante. Duas execuções após essas mudanças deram JSON idêntico, mas o mismatch permaneceu.
- 5/6 pares mantiveram a mesma espécie vencedora e inverteram o lado vencedor quando a ordem foi espelhada.
- Ember Fox × Amber Beetle falhou nesse critério: red vence nas duas orientações e a espécie vencedora muda. Trace reproduzível: no jogo Ember-blue/Amber-red, Amber inicia no tick 20, Ember no 21 e o golpe vermelho acerta no 26 antes do startup Ember completar; no espelho, Amber-blue inicia primeiro e acerta no 26, mas o trace posterior termina com Ember-red vencendo. O padrão indica interação de startup/interrupção/recuperação entre lados; a causa completa ainda está aberta. Snapshot comum e fila de intenção emparelhada não removeram o caso; nenhum valor foi ajustado para esconder o resultado.
- Vitórias por espécie na pequena amostra de 12 partidas: Ember Fox 5, Amber Beetle 5, River Otter 2, Moss Badger 0. O volume e a variedade são insuficientes para balanceamento, ranking ou mudanças de orçamento.

## Verificação geral

`make test`: PASS após integrar a telemetria, as regras AI-only básicas e a matriz — importação Godot, onze smokes de gameplay, validadores de ativos/proveniência e conteúdo.

## Limites e próximo trabalho

É apenas um baseline sem especiais, guarda, fusions, evoluções, progressão ou variedade de agentes. O viés detectado Ember/Amber permanece aberto. Não foram medidos intervalos de confiança nem equilíbrio humano. O laboratório sistemático estratificado e os 100.000 confrontos completos exigidos por `PROJECT_SPEC.md` continuam pendentes. Nenhum gate foi aprovado.
