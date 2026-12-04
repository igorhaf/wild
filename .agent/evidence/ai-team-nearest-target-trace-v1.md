# Trace de decisões 2v2 — recuo de longa distância

Data: 2026-12-04
Ferramenta: `tools/trace_ai_team_target.gd`, execução `make trace-team-target`
Implementação: `1e9884d`
Trace JSON SHA-256: `e2ca274c0b417af9ef7443eed999de4f5fd1e1b3249dabb0d18f5b36d00cc13a`

## Cenário e campos

Duas partidas fixas em 60 Hz, estilo `long_range`, seed 2026, Ember Fox/River Otter e classes/elementos espelhados (Guardian/Nature contra Berserker/Earth). Cada decisão real registra tick, lado, fase (entrada de movimento, decisão de combate, movimento do rival ou suporte), ator/alvo e equipe, distância, vetor de movimento, execução/corrida, ataque/especial/projétil/guarda/suporte e estado RNG. Snapshots registram posições, HP, status e projéteis. A coleta fica desligada na partida normal.

## Achado e mudança

Antes da correção, o movimento do agente vermelho só era consultado quando `can_strike` era falso. Com alvo a menos de 145 unidades e hitbox melee intersectando, o `long_range` vermelho não recebia chance de recuar. A correção libera a decisão de movimento para o estilo `long_range` abaixo do limite de disparo, mesmo com interseção melee.

- Ember azul vs River Otter vermelho: partida completa em 1620 ticks; azul venceu. Azul disparou 12 (12 acertos), vermelho 6 (6 acertos); 89 decisões vermelhas de recuo em alcance curto.
- River Otter azul vs Ember vermelho: completa em 1662 ticks; azul venceu. Azul disparou 12 (12 acertos), vermelho 7 (7 acertos); 67 decisões de recuo.
- O trace inclui todas as 4.567 e 5.025 decisões de agente registradas em cada partida, além de 44 e 43 eventos ofensivos/telemetria.
- Duas execuções de `make trace-team-target` deram JSON byte-idêntico.

A correção restaura o comportamento explícito de recuo em dois cenários. Ela não resolveu a vantagem global: matriz 2v2 após a mudança continua 48 vitórias azuis/96 vermelhas. Isso não é equilíbrio comprovado nem motivo para modificar dano. A causa da assimetria mais ampla segue em aberto.

## Validação

`make test` passou após a mudança: import Godot, onze smokes, validadores de assets/proveniência e conteúdo. Uma tentativa de compactar o trace encontrou incompatibilidade entre Array e TypedArray; o trace foi trocado para Array sem tipo, e as execuções finais passaram com os mesmos resultados.
