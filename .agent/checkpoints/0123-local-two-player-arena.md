# Checkpoint 0123 — duelo local P1/P2 na arena

- Subunidade `arena.local_two_player_duel_v1` implementada: botão próprio inicia duelo local; P1/P2 possuem movimento separado, ataque leve/pesado, especial, defesa, dash, resultado, log de comandos e rematch.
- Entrada, comandos pendentes e estado são reproduzíveis no hash; duelo local não grava XP single-player.
- PASS em `team_arena_smoke`, `arena_smoke`, `combat_determinism_smoke` (replay local de 90 ticks repetido), `class_mechanics_smoke` e `ai_only_smoke`; evidências em `.agent/evidence/local-two-player-arena-v1.md`.
- Captura OpenGL 1280×720 revisada em `.agent/evidence/arena-local-duel-1280x720.png`.
- Limites: teclado real/gamepad P2 não exercitados em hardware; P1 usa WASD fixo neste modo. A suíte integral foi adiada por processo preexistente de balanceamento. Online, equipes mistas e matriz integral continuam pendentes; GATE-08 aberto.
- Próxima ação: continuar `arena.multifighter_modes`, escolhendo o próximo requisito incompleto a partir da matriz 14 e da evidência atual.
