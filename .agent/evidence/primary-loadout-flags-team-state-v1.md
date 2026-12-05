# Forma evoluída e fusões por combatente — unidade 0119

## Implementação

Os registros primários guardam a forma evoluída azul e fusões ativa de classe/elemento para ambas as equipes. Os aliases `player_is_evolved`, `class_fused`, `element_fused`, `rival_class_fused` e `rival_element_fused` seguem compatíveis. A assinatura determinística inclui essas flags por combatente.

## Verificação reproduzível

Executado com Godot 4.6.1 por `tools/run-godot-check.sh`:

- `tests/team_arena_smoke.gd`: PASS; escrita via alias, leitura via record, hash e reset.
- `tests/arena_smoke.gd`: PASS; regressão de evolução, fusions, combate e rematch.
- `tests/class_mechanics_smoke.gd`: PASS para as doze classes e fusões/mecânicas.
- `tests/combat_determinism_smoke.gd`: PASS em replays a 60 Hz.
- `tests/ai_only_smoke.gd`: PASS em combate AI-only determinístico.

| Evidência | SHA-256 |
|---|---|
| `primary-loadout-flags-team-smoke-v1.txt` | `a94cd6c7083c419d3e2ea20dcec4e79a8c9a3a34d93120827f00871d8d0ec47f` |
| `primary-loadout-flags-arena-smoke-v1.txt` | `e11b9987f9f80eb27525a250a76cf6ebf4ca3d424a3d78c080c55d3331f0bdf9` |
| `primary-loadout-flags-class-mechanics-smoke-v1.txt` | `380e0d9b20b8027d8b38ae5c3e27f0743766a38009208e41d6b627e84532cb52` |
| `primary-loadout-flags-determinism-smoke-v1.txt` | `337ae897e2d090bd057ea3cfe951f4d29371f81c317eb54cb2e74ac9782c3e31` |
| `primary-loadout-flags-ai-only-smoke-v1.txt` | `75fa8718c6d4de29932bcade13f8c5cdddf53f84ca730ed6b7d48bc569f4a01c` |
| `scripts/arena.gd` | `ed863051e26de62d0c72efdefe58992532a8cad626bc01317d3564749e1b560b` |
| `tests/team_arena_smoke.gd` | `e00d657bb687b3b4dcd6a86ff538a203a4ddeca5e9d171b3e05b2b04489af2dd` |

## Limites

`make test` integral não executado devido a processos Godot preexistentes ativos. GATE-08 e a aceitação integral da matriz continuam pendentes.
