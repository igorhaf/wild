# Checkpoint operacional 0136 — medição e escolha proporcional

## Gargalo observado

O benchmark de equilíbrio no código atual executa lotes Godot serializados de 432 confrontos. No manifesto v2, oito lotes foram concluídos (3.456 jogos), sem timeout; os tempos observados variam de 57,3 a 59,8 segundos. A cadência domina o tempo de parede deste gate. Ao ritmo médio observado (~58,7 s/lote), os 226 lotes aproximados restantes custariam ~3h39 de CPU de benchmark; projeção linear, não promessa. A sessão já dura mais que a soma dos lotes por início/espera e concorrência existente.

## Alternativas e decisão

- **Retomar via manifesto:** já implementado pelo runner; preserva os oito lotes completos, hashes e retomada após interrupção. Retorno imediato, sem novo código.
- **Aumentar concorrência ou alterar tamanho do lote durante a execução:** não é seguro nem comparável agora, pois mudaria as condições/cadência do processo em execução, há múltiplos processos preexistentes de Godot e não há medição de throughput paralelo. Não aplicar durante esta coleta.
- **Criar infraestrutura adicional de otimização:** custo não se recupera com segurança numa coleta única e não há benchmark comparativo que mostre ganho. Não aplicar.

Decisão: manter o runner serial em curso e usar o manifesto incremental para resiliência. Não editar inputs hashados. Reavaliar concorrência apenas se surgir uma coleta futura repetitiva e independente com medição A/B apropriada. Nenhum ganho de velocidade é alegado.

## Continuação de produção independente

A auditoria da captura antiga revelou um defeito concreto no caminho crítico do menu: apenas sete dos quinze destinos cabiam na coluna única. A unidade 0136 corrigiu a grade para duas colunas e verificou todas as posições com smoke; captura OpenGL atual foi inspecionada. O smoke levou cerca de 1,3 s de ponta a ponta segundo a sessão do terminal, sem evidência de contenda ou regressão. O relatório detalhado está no checkpoint 0136; a correção não toca qualquer hash de entrada do benchmark.

## Dados que permanecem abertos

O benchmark 100k não está concluído, balanceamento/gates não estão aprovados e o menu completo ainda carece de destinos/serviços. Nenhuma redução de escopo ou critério foi feita.
