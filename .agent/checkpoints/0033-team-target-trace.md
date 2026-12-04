# Checkpoint 0033 — trace de alvo 2v2

Data: 2026-12-04

## Unidade

`arena.team_target_trace_v1`: gravar trace reprodutível para duas orientações de uma partida 2v2 longa distância.

## Implementação e evidência

- Ferramenta no commit `42c5034`; entrada `make trace-team-target`.
- Registra HP, estados, posições, identidades e distâncias dos alvos primários, projéteis, efeitos e telemetria de suporte, com snapshots e eventos.
- Ambos os confrontos completaram; azul venceu ambas as orientações. Disparos/acertos: 12/11 vs 2/2 em uma orientação e 12/12 vs 7/7 na outra.
- Em uma orientação, o alvo selecionado pelo líder vermelho chegou a 142,32 unidades no tick 270, abaixo do alcance mínimo de projétil configurado (145).
- Duas execuções do trace byte-idênticas; SHA-256 `973dcda956ba3d82d6adaff835141a0c3ecd2a6b705a16e69e4e86b3e2a57333`.

## Limites

O trace não grava a intenção interna de movimento do agente, não demonstra causalidade e cobre só dois resultados do mesmo matchup. Nenhuma mudança de balanço foi feita. O laboratório de 100.000 lutas e todos os gates permanecem pendentes.

Próxima ação: gravar movimento/decisão por tick e repetir em mais composições. Goal ativo; sem publicação/distribuição.
