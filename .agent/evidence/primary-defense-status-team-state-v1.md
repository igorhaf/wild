# Defesa, status e recuperação por combatente — unidade 0112

## Implementação

Os registros primários agora são a fonte de `player_guarding`, `player/rival_status_timers`, `player/rival_stagger_meter`, `player/rival_hitstun_timer`, `player/rival_knockdown_timer` e `player/rival_recovery_invulnerability_timer`. As propriedades públicas mantêm os nomes existentes e sincronizam por meio dos helpers de campo primário. A assinatura canônica de equipe já continha hitstun, knockdown, invulnerabilidade e timers de status; agora também contém guarda e stagger.

## Verificação reproduzível

Executado via `tools/run-godot-check.sh` com Godot 4.6.1:

- `tests/team_arena_smoke.gd`: PASS. Verifica escrita alias→registro, leitura registro→alias, hash sensível aos estados e reset.
- `tests/impact_state_smoke.gd`: PASS. Hitstop, threshold de stagger, knockdown, congelamento de timer, input buffer e invulnerabilidade de recuperação.
- `tests/arena_smoke.gd`: PASS. Combate, status, IA, XP, ataques aéreos, counters, hitboxes, animação e rematch.
- `tests/class_mechanics_smoke.gd`: PASS para as 12 classes.
- `tests/combat_determinism_smoke.gd`: PASS para replays fixos de 60 Hz em modos locais.
- `tests/ai_only_smoke.gd`: PASS, telemetria repetível.

| Evidência | SHA-256 |
|---|---|
| `primary-defense-status-team-smoke-v1.txt` | `a94cd6c7083c419d3e2ea20dcec4e79a8c9a3a34d93120827f00871d8d0ec47f` |
| `primary-defense-status-impact-smoke-v1.txt` | `24329bb733be194cf72bfd14e9faa8146584fee074ee2f9664a3b6ba99af1380` |
| `primary-defense-status-arena-smoke-v1.txt` | `e11b9987f9f80eb27525a250a76cf6ebf4ca3d424a3d78c080c55d3331f0bdf9` |
| `primary-defense-status-class-mechanics-smoke-v1.txt` | `380e0d9b20b8027d8b38ae5c3e27f0743766a38009208e41d6b627e84532cb52` |
| `primary-defense-status-determinism-smoke-v1.txt` | `337ae897e2d090bd057ea3cfe951f4d29371f81c317eb54cb2e74ac9782c3e31` |
| `primary-defense-status-ai-only-smoke-v1.txt` | `75fa8718c6d4de29932bcade13f8c5cdddf53f84ca730ed6b7d48bc569f4a01c` |
| `scripts/arena.gd` | `bfc947e549d5ce7c3d5a0ae750c40022a03253fd5fd55829d7d0f28de4b59ac7` |
| `tests/team_arena_smoke.gd` | `4c71625a68ff579a203b5f87a9380e84e9f6d155096e31fe41163f98c00f5bbc` |

## Limites e incidentes

A primeira execução do smoke focal encontrou erro de indentação nos setters das propriedades de dicionário. Foi interrompida, o código corrigido e todos os smokes listados acima foram executados com sucesso. `make test` integral não foi executado porque processos Godot preexistentes de RPG balance e network client continuam ativos. Nenhum gate foi aprovado nesta unidade.
