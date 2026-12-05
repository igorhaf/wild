# Checkpoint operacional 0138 — observação do caminho crítico

## Gargalo e medição

O trabalho mais longo mensurável continua sendo o benchmark atual do combate: 12,960/100,000 partidas, 30 lotes completos de 432, zero timeout nos lotes completos. A falha anterior do seed 2045 foi causada pela importação ainda ausente de um PNG e foi recuperada no mesmo manifesto. Os lotes variaram de 56.531 a 63.216 s; média 59.657 s (mediana 59.717 s). No ritmo médio observado, faltam aproximadamente 3.34 h de execução serial. É uma projeção linear, não uma garantia; o manifesto preserva cada lote e a retomada.

Há outras cinco instâncias Godot longas preexistentes, incluindo um teste RPG e três smokes. Uma execução paralela adicional concorreria pelo CPU e alteraria a coleta sem medição comparativa; não aumentar concorrência agora. O benchmark atual segue serial e o runner inicia o próximo seed pelo manifesto. Não tocar nos inputs hashados.

## Custo operacional da unidade 0138

Três folhas de ataque foram geradas em chamadas de aproximadamente 20.8, 25.3 e 34.3 s; a iteração da folha Ember Fox exigiu chamadas de aproximadamente 19.5, 20.3 e 29.9 s, incluindo duas tentativas descartadas por espaçamento/alfa incorretos. O lote único de importação Godot levou cerca de 3–4 s segundo o registro da sessão. Essa experiência justifica preparar e validar em lote o alpha/grid antes da integração. Não há unidade comparável anterior que permita declarar economia de tempo ou ganho percentual.

## Ação adotada e limites

Manter o manifesto resumível; concluir a inspeção estratificada depois da coleta completa; evitar novas cargas Godot enquanto a máquina estiver ocupada; seguir com trabalho independente que não altere os hashes do benchmark. O adendo operacional compacto referencia agora os quatro textos integrais, sem substituir PROJECT_SPEC.md nem seus critérios. Nenhum gate foi aprovado.
