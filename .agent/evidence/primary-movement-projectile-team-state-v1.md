# Dash e cooldowns de projétil por combatente — unidade 0114

## Implementação

O registro azul armazena cooldown de dash, invulnerabilidade de dash, fase restante/elapsed, direção vetorial e flag de deslocamento pendente. Registros azul e vermelho armazenam cooldown de projétil. Os aliases públicos continuam preservados. A assinatura por equipe agora serializa cada estado de dash e cooldown de projétil; projéteis ativos continuam na assinatura global com origem, posição, velocidade, vida, dano e status.

## Verificação reproduzível

Executado via `tools/run-godot-check.sh` em Godot 4.6.1:

- `tests/team_arena_smoke.gd`: PASS. Sincronização bidirecional, hash e reset.
- `tests/arena_smoke.gd`: PASS. Início, janela de deslocamento e evasão do dash, além de regressão de combate.
- `tests/class_mechanics_smoke.gd`: PASS para os 12 efeitos de classe e evasão da Ilusionista.
- `tests/combat_determinism_smoke.gd`: PASS. Replays fixos em modos locais.
- `tests/ai_only_smoke.gd`: PASS. Estilo de longo alcance inicia projéteis azuis/vermelhos que colidem, causa dano e repete hash/telemetria.

| Evidência | SHA-256 |
|---|---|
| `primary-movement-projectile-team-smoke-v1.txt` | `a94cd6c7083c419d3e2ea20dcec4e79a8c9a3a34d93120827f00871d8d0ec47f` |
| `primary-movement-projectile-arena-smoke-v1.txt` | `e11b9987f9f80eb27525a250a76cf6ebf4ca3d424a3d78c080c55d3331f0bdf9` |
| `primary-movement-projectile-class-mechanics-smoke-v1.txt` | `380e0d9b20b8027d8b38ae5c3e27f0743766a38009208e41d6b627e84532cb52` |
| `primary-movement-projectile-determinism-smoke-v1.txt` | `337ae897e2d090bd057ea3cfe951f4d29371f81c317eb54cb2e74ac9782c3e31` |
| `primary-movement-projectile-ai-only-smoke-v1.txt` | `75fa8718c6d4de29932bcade13f8c5cdddf53f84ca730ed6b7d48bc569f4a01c` |
| `scripts/arena.gd` | `807b468355640b0f65800ff3470d180e9feb960f3ab4b46f4c20110563beac64` |
| `tests/team_arena_smoke.gd` | `a8309aedbf3589f29024f3487fa71dfb1da497473e4b2739a0c5e7e06bbe8874` |

## Limites

`make test` integral não foi executado porque processos Godot preexistentes de RPG balance e network client continuam ativos. Nenhum gate global aprovado.
