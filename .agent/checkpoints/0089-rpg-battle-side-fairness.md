# Checkpoint 0089 — desempate justo de iniciativa RPG

- Goal único permanece ativo; unidade `rpg.battle_tiebreak_side_fairness_v1` concluída.
- Regras RPG `0.5.0`: prioridade de lado em velocidades iguais deriva da seed e alterna por rodada; ordem de slot permanece determinística. Testes cobrem paridade inicial, turnos e hash de replay.
- Matriz 1×1–4×4/3 campos passou duas vezes: 3.936 partidas, 0 timeout/empate, hash idêntico `4f399efa6cf3b6e6e6ae2c14db7caad887a59d16a9b0074ca43cbef8b02a077a`. Azul por tamanho: 50,00%, 49,07%, 50,58%, 49,42%; triagem 45–55% passou.
- Smokes RPG e `make test` passaram. Evidência `.agent/evidence/rpg-battle-side-fairness-v1.md`; relatório `.agent/evidence/rpg-battle-balance-v2.json`. Baseline enviesada original preservada em `.agent/evidence/rpg-battle-balance-v1.json`.
- GATE-10 permanece parcial. Não foram balanceadas espécies nem aprovados sistemas RPG completos.
- Próxima unidade: `rpg.species_balance_model_v1`, separar parâmetros específicos do RPG dos atributos compartilhados com arena, gerar estatísticas por tamanho/campo e avaliar políticas distintas antes de qualquer calibração.
