# Checkpoint 0141 — fuga adaptativa presa na borda

## Unidade

`arena.ai_adaptive_partial_boundary_v1`

## Causa

O diagnóstico do seed 2056 encontrou um segundo confronto não resolvido: adaptativo (Moss Badger, Controller/Spirit) contra especialista em combos (River Otter, Elementalist/Ice), com Ember Seed e nível 11. No lado espelhado, o agente adaptativo alternava entre recuar até a parede e avançar um passo. A Otter iniciava ataques, mas após oito acertos o estado repetia indefinidamente até 7.200 ticks.

O trace por tick mostrou a posição vermelha alternando entre `x=566.47` e `x=569.00` enquanto o lado azul permanecia em `x=424.06`; os contadores de ataques avançavam sem novos acertos. O detector marcava a fuga bloqueada ao tocar o limite, mas a política então avançava para o rival e voltava a recuar no tick seguinte.

## Alteração

Quando o adversário está atacando e a fuga está bloqueada, a política adaptativa agora mantém posição e pode contra-atacar; com espaço, continua recuando. Removido do alvo de teste o `go test ./...` sem relação com este smoke, pois Go não está instalado neste ambiente e a verificação da unidade é Godot.

## Verificação

- `make ai-adaptive-boundary-smoke`: PASS.
- Caso anterior, Amber Beetle contra Ember Fox: encerrou no tick 636, 9 acertos azuis / 3 vermelhos, hash `192faa20c975f0f787b10d7111aff65ed28020ec0775624ff0087af4c2a72c4d`.
- Novo confronto parcial de borda: encerrou no tick 321, 1 acerto azul / 8 vermelhos, hash `c78bb31aeaf0dc3b65b1ed0b2f78a91d45658cfba2d9f80a44273e6d745a5902`.
- Matriz diagnóstica seed 2056: 432/432 partidas, zero não resolvidas; cobertura 72 pareamentos de estilo, 48 pares classe/elemento e 66 fusões de cada tipo. Evidência `.agent/evidence/ai-style-matrix-seed2056-fixed-diagnostic.json`; execução `.agent/logs/ai-style-matrix-seed2056-fixed-diagnostic.log`.
- Novo manifesto oficial v4 iniciado com fontes atuais: seed 2026, 432/432, zero timeout, 60,48 s. Execução serial contínua rumo a 100.000 partidas: `.agent/evidence/ai-combat-benchmark-100k-v4-progress.json`.
- Confirmação oficial do caso que travava a coleta: seed 2056 concluiu 432/432 em 62,875 s, zero timeout, sob os hashes v4. Naquele ponto, 31 lotes/13.392 partidas estavam completos sem timeout; coleta e revisão de equilíbrio continuam pendentes.

## Estado dos gates

GATE-07 continua aberto. A matriz seed 2056 sem empate não prova ausência de outros casos, equilíbrio, qualidade contra jogadores humanos nem aceitação do gate. O manifesto v2 continua incompleto em 12.960 jogos; v3 foi abandonado após uma única amostra com hashes desatualizados. Os lotes não serão combinados.

## Contexto operacional

O trace versionado ampliado com posições físicas revelou a alternância em um único diagnóstico de 19,5 s; a matriz representativa levou cerca de 60 s. Não há comparação A/B de tempo de conclusão nem ganho percentual demonstrado. A correção resolve o bloqueio atual com mudança localizada e sem nova infraestrutura operacional.
