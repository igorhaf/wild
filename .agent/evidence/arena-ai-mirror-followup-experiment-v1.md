# Evidência — experimento de follow-ups de simetria AI-only (unidade 0134)

## Hipóteses exploradas

Uma extensão do trace incluiu precisão de posição explícita (0,01 px), escala de ataque e stagger meter. Em traces Casual, três diferenças concretas apareceram: hitstun de combo já corrigido na unidade 0133; `attack_connected` vermelho retido após ser atingido; e ausência de recuperação automática de knockdown no rival. Também foi observada uma divergência de disponibilidade de especiais entre os caminhos de IA, mas o teste A/B da primeira luta manteve o mesmo resultado após remover essa condição.

Foram experimentados limpeza de estado de ataque, reset de combo após cooldown e recuperação automática para o rival, com guarda para não mover durante o tick de recuperação. O primeiro smoke `ai_only_smoke` falhou no critério existente de dano dos dois lados. O primeiro confronto isolado registrou Azul 99,079724 de dano e Vermelho 0 (0 hits), apesar de três inícios de ataque vermelhos. Um variante sem recuperação automática, mas mantendo outros ajustes exploratórios, registrou Vermelho 24,318 (2 hits); não isolou por si só toda a causa.

## Reversão e baseline

Como não houve aprovação dos regressivos para o lote e as alterações combinadas produziram regressão mensurável, todos os ajustes de gameplay exploratórios foram retirados. O SHA atual de `scripts/arena.gd` coincide byte a byte com o SHA coletado na matriz v3 (`6d3035e34453884dad36c11a4cc465f8ec26d302d42d2a9fa007eb2ed2a1b408`). A instrumentação de trace não altera gameplay e foi mantida.

O primeiro confronto no baseline revalidado produziu Azul 99,282524 e Vermelho 48,636 de dano, 10/5 hits, 393 ticks — compatível com a execução focada aprovada da unidade 0133. A saída que documenta a falha exploratória está em `.agent/evidence/arena-pve-ai-mirror-followups-ai-only-smoke-v1.txt`; evidência de baseline em `.agent/evidence/arena-pve-hitstun-parity-ai-only-smoke-v1.txt` e `/tmp/ai-only-trace-baseline0133.log`.

## Decisão

Experimento encerrado e revertido. Não foi executada uma nova matriz porque o gameplay voltou ao SHA exato já medido pela matriz v3. As diferenças observadas permanecem oportunidades de investigação, não defeitos corrigidos. Nenhum gate foi aprovado; a tarefa ampla da arena e GATE-08 seguem abertos.
