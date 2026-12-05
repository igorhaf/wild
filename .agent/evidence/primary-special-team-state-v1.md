# Fases de especial por combatente — unidade 0113

## Implementação

Os registros primários passaram a armazenar cooldown, fase decorrido/duração, pending, e janelas de startup/impacto do especial azul, além do flash visual azul; no vermelho, cooldown, fase decorrido/duração e pending. As propriedades de compatibilidade existentes sincronizam esses valores. A assinatura de equipe cobre os campos.

O reset de partida agora limpa startup e impacto azul também. O smoke focal encontrou que esses dois valores permaneciam com a última escrita em um reset; essa falha foi corrigida antes do fechamento da unidade.

## Verificação reproduzível

Executado via `tools/run-godot-check.sh` com Godot 4.6.1:

- `tests/team_arena_smoke.gd`: PASS. Sincronização alias→registro e registro→alias, assinatura determinística e reset completo.
- `tests/arena_smoke.gd`: PASS. Resolução e interrupção de especial, combate, status, XP, IA e rematch.
- `tests/combat_determinism_smoke.gd`: PASS. Replays fixos de 60 Hz em modos locais.
- `tests/ai_only_smoke.gd`: PASS. Especial simultâneo, telemetria AI-only e espelhamento determinísticos.

| Evidência | SHA-256 |
|---|---|
| `primary-special-team-smoke-v1.txt` | `a94cd6c7083c419d3e2ea20dcec4e79a8c9a3a34d93120827f00871d8d0ec47f` |
| `primary-special-arena-smoke-v1.txt` | `e11b9987f9f80eb27525a250a76cf6ebf4ca3d424a3d78c080c55d3331f0bdf9` |
| `primary-special-determinism-smoke-v1.txt` | `337ae897e2d090bd057ea3cfe951f4d29371f81c317eb54cb2e74ac9782c3e31` |
| `primary-special-ai-only-smoke-v1.txt` | `75fa8718c6d4de29932bcade13f8c5cdddf53f84ca730ed6b7d48bc569f4a01c` |
| `scripts/arena.gd` | `9a79558afaaf30ea32d7c07da44fa1a5d7b76275621e653af9d2ce0ce4fcae3d` |
| `tests/team_arena_smoke.gd` | `5cb5f8d24361e9cb1e2544e4fde201f8ba3ca9173f39d9b905f79ac96be0e90b` |

## Limites

A primeira execução do smoke focal falhou no assert de reset porque startup/impacto não eram limpos; com os resets adicionados, as quatro verificações listadas passaram. A suíte integral `make test` não foi executada por processos Godot preexistentes ativos. Nenhum gate global aprovado.
