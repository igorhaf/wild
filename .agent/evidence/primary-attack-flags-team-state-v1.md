# Flags e combo de ataque primário por combatente — unidade 0111

## Implementação

Os registros dos combatentes primários agora armazenam `attack_pending`, `attack_resolved`, `attack_connected`, `attack_damage_scale` e `attack_combo_step` para ambos os lados; o registro azul também guarda `attack_heavy` e `attack_vertical_direction`. As propriedades legadas `player_*`/`rival_*` leem e escrevem os campos correspondentes. Os campos passaram a integrar `_team_state_signature`, usado na assinatura da simulação. As fórmulas, tempos e ordem do combate não foram alterados nesta unidade.

## Verificação reproduzível

Executado com Godot 4.6.1 via `tools/run-godot-check.sh`:

- `tests/team_arena_smoke.gd`: PASS. Verifica sincronização alias→registro e registro→alias nos dois lados, hash sensível aos novos campos e reset dos valores.
- `tests/arena_smoke.gd`: PASS. Regressão de roster, combate, status, XP, IA, ataques aéreos, counters, hitboxes, animação e rematch.
- `tests/combat_determinism_smoke.gd`: PASS. Replays determinísticos a 60 Hz em modos locais 1v1/equipe, FFA, sobrevivência, boss, treino e co-op.
- `tests/ai_only_smoke.gd`: PASS. Telemetria e confronto AI-only mantiveram execução determinística.

| Evidência | SHA-256 |
|---|---|
| `primary-attack-flags-team-smoke-v1.txt` | `a94cd6c7083c419d3e2ea20dcec4e79a8c9a3a34d93120827f00871d8d0ec47f` |
| `primary-attack-flags-arena-smoke-v1.txt` | `e11b9987f9f80eb27525a250a76cf6ebf4ca3d424a3d78c080c55d3331f0bdf9` |
| `primary-attack-flags-determinism-smoke-v1.txt` | `337ae897e2d090bd057ea3cfe951f4d29371f81c317eb54cb2e74ac9782c3e31` |
| `primary-attack-flags-ai-only-smoke-v1.txt` | `75fa8718c6d4de29932bcade13f8c5cdddf53f84ca730ed6b7d48bc569f4a01c` |
| `scripts/arena.gd` | `86b67bfc0ff8b824869e7923c29223afb689a7613cbfeaabac889c3a631f97da` |
| `tests/team_arena_smoke.gd` | `4e4411c75dae3e1bcdc91907b05d725b21fe8e94889aca61ff5fd672139233d9` |

## Limites

A suíte completa `make test` não foi executada nesta unidade, pois já havia processos Godot de RPG balance e cliente de rede ativos no workspace. Isto não aprova a matriz de modos nem GATE-08. Estados de defesa, status e hitstun ainda aguardam migração.
