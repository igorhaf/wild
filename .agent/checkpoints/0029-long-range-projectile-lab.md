# Checkpoint 0029 — projétil no agente de longa distância

Data: 2026-12-04

## Unidade

`arena.long_range_projectile_v1`: dar ao estilo de IA longa distância um ataque de projétil com trajetória, colisão e telemetria reais na simulação fixa da arena.

## Implementação e evidência

- Commit: `85b133f` (`feat(arena): add deterministic long-range projectiles`).
- Trajetória e cooldown determinísticos, colisão em duas dimensões/lane, dano e efeitos elementais, renderização e assinatura de hash; azul e vermelho usam o mesmo motor.
- Telemetria registra starts/hits; `ai_only_smoke` verifica impacto real para ambos os lados, replay e igualdade de resultado/hash entre modo normal e rápido.
- `make test`: PASS (import Godot, onze smokes, validadores de ativos/proveniência/conteúdo).
- `make benchmark-styles` duas vezes: 288/288 completos, zero timeout, cobertura 66/66 + 66/66 fusões e saída byte-idêntica, SHA-256 `38d73471bfd00f722dbff63920b2d7d4ec96d3c41bb3630a90ce3f56ea3d4fe1`.
- Resultado do laboratório: 115/144 espelhos invariantes, 29 divergentes; long_range 419 disparos/411 hits (n=24; 98,1%), duração média 19,59 s. Tratar taxa como alerta exploratório, não tuning.

## Limites

O projétil é uma ação de estilo AI-only, não ainda uma habilidade controlável pelo jogador ou um sistema de projéteis completo para todos os modos. Equipes e suporte funcional, contrajogo suficiente, progressão estratificada e as 100.000 simulações estão pendentes. Nenhum gate foi aprovado.

Próxima ação: comportamento de suporte baseado em estado real de aliados, cenários de equipe e nível; investigar as 29 divergências e possível hit rate excessivo; alcançar 100.000 confrontos completos reproduzíveis.

Goal Anima Wilds 1.0 permanece ativo. Nenhuma publicação/distribuição externa.
