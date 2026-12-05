# Orientação e animação primárias — unidade 0116

## Implementação

Os registros azuis/vermelhos guardam facing, tempo restante do ataque, flash e elapsed de hit e estado/tempo da animação. As propriedades públicas já usadas pelo combate e HUD sincronizam com esses registros. Facing vermelho também atualiza `Sprite2D.flip_h`; atualização da IA e movimento agora usam esse alias. Reset restaura orientações iniciais e animações `IDLE`.

A assinatura de equipe contém facing, `attack_flash`, hit-flash/elapsed e o estado enum de animação. `animation_time` é armazenado, mas não entra no hash da simulação: `_process` avança esse relógio na frequência de render, e incluí-lo causou divergência entre replay renderizado a 60 e 144 Hz no tick 0. Removê-lo do hash preservou a independência de renderização; os timers de combate continuam fixos por simulação.

## Verificação reproduzível

Executado com Godot 4.6.1 via `tools/run-godot-check.sh`:

- `tests/team_arena_smoke.gd`: PASS; sincronização nos dois sentidos, facing, estado visual, hash e reset.
- `tests/arena_smoke.gd`: PASS; ataques/counters direcionais, flashes, animação e rematch.
- `tests/combat_determinism_smoke.gd`: PASS; replays fixos e comparação a 60/144 Hz em 1v1/equipe, FFA, sobrevivência, boss, treino e co-op.
- `tests/ai_only_smoke.gd`: PASS; replay/telemetria AI-only.

| Evidência | SHA-256 |
|---|---|
| `primary-orientation-animation-team-smoke-v1.txt` | `a94cd6c7083c419d3e2ea20dcec4e79a8c9a3a34d93120827f00871d8d0ec47f` |
| `primary-orientation-animation-arena-smoke-v1.txt` | `e11b9987f9f80eb27525a250a76cf6ebf4ca3d424a3d78c080c55d3331f0bdf9` |
| `primary-orientation-animation-determinism-smoke-v1.txt` | `337ae897e2d090bd057ea3cfe951f4d29371f81c317eb54cb2e74ac9782c3e31` |
| `primary-orientation-animation-ai-only-smoke-v1.txt` | `75fa8718c6d4de29932bcade13f8c5cdddf53f84ca730ed6b7d48bc569f4a01c` |
| `scripts/arena.gd` | `2e61a38fdc23ada7d08876851209dabf563d092a089dd211a8ad153e0663ad76` |
| `tests/team_arena_smoke.gd` | `d4440373f0671a019b2c376daaef093fc8f27a1fea6065541b3a7356dc51d423` |

## Limites e falha corrigida

A primeira comparação multirrate falhou no tick 0 pois o hash incluía `animation_time`, avançado por `_process` e dependente da taxa de renderização. Retirada somente a contribuição desse valor ao hash, os replays 60/144 Hz repetidos passaram. O registro ainda conserva o valor para renderização. `make test` integral não executado por processos Godot preexistentes; nenhum gate aprovado.
