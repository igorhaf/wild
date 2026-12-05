# Checkpoint 0088 — baseline pareado de equilíbrio do RPG

- Goal único Anima Wilds 1.0 segue ativo. Unidade `rpg.battle_balance_audit_v1` concluída.
- Criado `scripts/rpg_balance_benchmark.gd`, runner em `tools/benchmark_rpg_battle.gd`, smoke, alvo `make benchmark-rpg-balance` e resumo bruto de 3.936 partidas versionado em `.agent/evidence/rpg-battle-balance-v1.json`.
- A cobertura exaustiva passou duas vezes com hash idêntico; 0 timeout, 0 empate. Azul ganhou 59,48% em geral e 63,25% no 4×4. Em 192 espelhos com times idênticos, Azul venceu 186. O desempate da iniciativa coloca Blue antes de Red quando a velocidade empata.
- Evidência e ressalvas: `.agent/evidence/rpg-battle-balance-v1.md`. `rpg_battle_balance_smoke` e `make test` passaram.
- Nenhum atributo foi calibrado: o viés de lado deve ser corrigido antes de interpretar diferenças de espécie e ajustar números. GATE-10 continua parcial.
- Próxima unidade: `rpg.battle_tiebreak_side_fairness_v1`, introduzir prioridade de iniciativa determinística e justa entre lados, provar simetria de replay e repetir o benchmark antes de recalibrar espécies.
