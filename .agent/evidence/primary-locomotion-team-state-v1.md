# Locomoção, salto e contra primários — unidade 0115

## Implementação

O registro azul agora armazena flag de corrida efetiva, altura no ar, velocidade vertical, gravidade, timer de aterrissagem, janela de contra e flash visual do contra. Os aliases anteriores permanecem sincronizados. A assinatura de cada combatente inclui todos os campos adicionados.

## Verificação reproduzível

Executado por `tools/run-godot-check.sh` em Godot 4.6.1:

- `tests/team_arena_smoke.gd`: PASS; campos via aliases e escrita direta nos registros, hash determinístico e reset.
- `tests/arena_smoke.gd`: PASS; run/jump, golpes aéreos, contra temporizado, hitboxes e rematch.
- `tests/combat_determinism_smoke.gd`: PASS; replays a 60 Hz nos modos locais.
- `tests/ai_only_smoke.gd`: PASS; telemetria e replay AI-only.

| Evidência | SHA-256 |
|---|---|
| `primary-locomotion-team-smoke-v1.txt` | `a94cd6c7083c419d3e2ea20dcec4e79a8c9a3a34d93120827f00871d8d0ec47f` |
| `primary-locomotion-arena-smoke-v1.txt` | `e11b9987f9f80eb27525a250a76cf6ebf4ca3d424a3d78c080c55d3331f0bdf9` |
| `primary-locomotion-determinism-smoke-v1.txt` | `337ae897e2d090bd057ea3cfe951f4d29371f81c317eb54cb2e74ac9782c3e31` |
| `primary-locomotion-ai-only-smoke-v1.txt` | `75fa8718c6d4de29932bcade13f8c5cdddf53f84ca730ed6b7d48bc569f4a01c` |
| `scripts/arena.gd` | `36fca5d5e93f516e163b78ec68f1aaa5398832c02506fe3ad8b878231ae30de0` |
| `tests/team_arena_smoke.gd` | `9edc6f280b3ab9ddac55763e680ec2553a8c578bcf7871e5510d19a8ab7abfe2` |

## Limites

`make test` integral não foi executado devido a processos Godot preexistentes ainda ativos. Não há aprovação de gate nesta unidade.
