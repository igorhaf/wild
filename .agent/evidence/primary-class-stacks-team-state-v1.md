# Stacks de classe por combatente — unidade 0118

## Implementação

`berserker_stacks` e `rival_berserker_stacks` agora leem e escrevem `class_stacks` nos registros primários. A assinatura canônica por equipe cobre o valor individual e os aliases legados permanecem em uso pela mecânica de Berserker.

## Verificação reproduzível

Executado com Godot 4.6.1 via `tools/run-godot-check.sh`:

- `tests/team_arena_smoke.gd`: PASS; gravação via alias, leitura após mudança direta nos registros, hash e reset de ambos os lados.
- `tests/class_mechanics_smoke.gd`: PASS para 12 classes e ganho de stack em impacto especial.
- `tests/arena_smoke.gd`: PASS; regressão de combate, efeitos e rematch.
- `tests/combat_determinism_smoke.gd`: PASS; replays fixos em modos locais.
- `tests/ai_only_smoke.gd`: PASS; telemetria/replay AI-only.

| Evidência | SHA-256 |
|---|---|
| `primary-class-stacks-team-smoke-v1.txt` | `a94cd6c7083c419d3e2ea20dcec4e79a8c9a3a34d93120827f00871d8d0ec47f` |
| `primary-class-stacks-class-mechanics-smoke-v1.txt` | `380e0d9b20b8027d8b38ae5c3e27f0743766a38009208e41d6b627e84532cb52` |
| `primary-class-stacks-arena-smoke-v1.txt` | `e11b9987f9f80eb27525a250a76cf6ebf4ca3d424a3d78c080c55d3331f0bdf9` |
| `primary-class-stacks-determinism-smoke-v1.txt` | `337ae897e2d090bd057ea3cfe951f4d29371f81c317eb54cb2e74ac9782c3e31` |
| `primary-class-stacks-ai-only-smoke-v1.txt` | `75fa8718c6d4de29932bcade13f8c5cdddf53f84ca730ed6b7d48bc569f4a01c` |
| `scripts/arena.gd` | `6f152b830152a96e7207b668d6ba6fa72b8df9a54b3df43a86d7bc11e10ea7ce` |
| `tests/team_arena_smoke.gd` | `9c0d15a0b0270609ae409edf5b5f16518bc793b0fde0d1c74f9eb29783e7d711` |

## Limites

`make test` integral não foi executado por processos Godot preexistentes ativos. A aprovação de GATE-08 e a matriz completa de modos continuam pendentes.
