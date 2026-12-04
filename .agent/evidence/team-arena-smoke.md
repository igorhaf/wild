# Evidência — arena local 2v2

Data: 2026-12-04  
Escopo: protótipo local de equipes, parte da tarefa maior `arena.multifighter_modes`.

## Implementação

- A arena instancia quatro criaturas e mantém equipes azul/vermelha com vida agregada no HUD.
- Os aliados autônomos perseguem alvos ativos, iniciam ataques com windup próprio, consultam hitboxes 2D e causam dano ao combatente atingido.
- A seleção de alvo usa distância quadrada e ordem estável da equipe para desempate. Posições, vida e temporizadores de cada ator entram no hash do replay.
- A partida termina somente quando a vida somada da equipe chega a zero. A revanche restaura vida, temporizadores, aparências e posições dos aliados.
- A implementação ainda mantém `player`/`rival` como referências principais para as mecânicas legadas; refatoração completa e demais modos ficam pendentes.

## Verificação reproduzível

Comando executado: `make test` (Godot 4.6.1 estável). Resultado: saída zero.

- `team_arena_smoke`: quatro atores, equipes, IA/ataque independente, pool de vida atingido, nocaute parcial, eliminação total e revanche.
- `combat_determinism_smoke`: replay de 90 ticks igual a 60/144 Hz, incluindo estado e temporizadores dos aliados.
- Os demais smokes de arena, impacto, controles, classes, exploração e fluxo de cena passaram; validadores de ativos e conteúdo passaram.
- Log dedicado: `.agent/logs/team-arena-smoke.log`.

## Evidência visual

- Captura OpenGL 1280×720: `arena-team-2v2-1280x720.png`.
- SHA-256: `f0c937cb706549f1211bb324e75031214b9df7f935c62ada3710fabf63fbdb46`.
- Inspeção confirmou quatro criaturas legíveis e HUD 200/200 por equipe.

Não aprova gates da especificação nem conclui `arena.multifighter_modes`.
