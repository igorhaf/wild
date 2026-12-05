# Tick de dano contínuo por combatente — unidade 0117

## Implementação

`player_burn_tick` e `rival_burn_tick` agora são aliases de `burn_tick` dos registros primários, sincronizados pelos helpers de campo. O campo já participa da assinatura determinística por equipe; as propriedades preservam os usos de aplicação, atualização e limpeza. A lógica continua aplicando 2 HP quando o acúmulo cruza 1 segundo e apaga o relógio quando o status termina.

## Verificação reproduzível

Executado via `tools/run-godot-check.sh` com Godot 4.6.1:

- `tests/team_arena_smoke.gd`: PASS. Verifica dois sentidos da sincronização, hash sensível ao acumulador, reset e dano de burn de 2 HP em ambos os primários ao cruzar um segundo.
- `tests/arena_smoke.gd`: PASS; regressão de aplicação/status e combate.
- `tests/class_mechanics_smoke.gd`: PASS para as 12 classes e efeitos.
- `tests/combat_determinism_smoke.gd`: PASS em replays fixos de 60 Hz.
- `tests/ai_only_smoke.gd`: PASS em telemetria/replay AI-only.

| Evidência | SHA-256 |
|---|---|
| `primary-status-damage-ticks-team-smoke-v1.txt` | `a94cd6c7083c419d3e2ea20dcec4e79a8c9a3a34d93120827f00871d8d0ec47f` |
| `primary-status-damage-ticks-arena-smoke-v1.txt` | `e11b9987f9f80eb27525a250a76cf6ebf4ca3d424a3d78c080c55d3331f0bdf9` |
| `primary-status-damage-ticks-class-mechanics-smoke-v1.txt` | `380e0d9b20b8027d8b38ae5c3e27f0743766a38009208e41d6b627e84532cb52` |
| `primary-status-damage-ticks-determinism-smoke-v1.txt` | `337ae897e2d090bd057ea3cfe951f4d29371f81c317eb54cb2e74ac9782c3e31` |
| `primary-status-damage-ticks-ai-only-smoke-v1.txt` | `75fa8718c6d4de29932bcade13f8c5cdddf53f84ca730ed6b7d48bc569f4a01c` |
| `scripts/arena.gd` | `637d9a1f7c3e18a017ad12b86c1f18122128012136a22b51680b26d3ac67eb4b` |
| `tests/team_arena_smoke.gd` | `50cbb1c6d82d354c4d950a5a09070d32efecc8bb701ba6415cb06b0ddca3bd7c` |

## Limites e falha corrigida

A primeira tentativa do smoke não compilou pois duas variáveis de HP de teste usavam inferência sem tipo a partir de um objeto sem tipo estático. Acrescentei tipo `float`; a repetição e quatro smokes adicionais passaram. `make test` integral não foi executado devido a processos Godot preexistentes; nenhum gate aprovado.
