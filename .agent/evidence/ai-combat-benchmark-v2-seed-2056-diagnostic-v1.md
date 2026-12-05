# Diagnóstico reproduzível do seed 2056

A cópia temporária do gerador acrescentou somente logs por confronto/tick e, nesta leitura, converteu as asserções de marginais em avisos para poder gravar o relatório. Ela não foi usada como batch oficial. Seed `2056`, cap 7.200: 431/432 concluídas, 1 timeout. A cópia idêntica com cap 14.400 também registra 431/432 e o mesmo estado de HP.

Luta incompleta (`b_blue`): ember_fox vs amber_beetle; estilos defensive|adaptive; classe assassin/illusionist; elemento light/fire; equipamento `gale_thread`, nível 11; ticks 7200; HP `99.349/51.744`; hits azul/vermelho `3/0`. Capturas brutas: `.agent/evidence/ai-style-matrix-diagnostic-2056-cap7200.json` e `.agent/evidence/ai-style-matrix-diagnostic-2056-cap14400.json`.

Saída operacional: a matriz oficial falha na asserção de 24 bouts por classe, pois ignora o timeout ao calcular essa marginal. Godot reporta o erro, mas permanece vivo; o runner captura saída até o guarda, registrando `stalled_batch_timeout`. A origem é o combate que não progride, não importação ou alteração de hashes. Não há aprovação de gate nem inclusão deste lote no total oficial.
