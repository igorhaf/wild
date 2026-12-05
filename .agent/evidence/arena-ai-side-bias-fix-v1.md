# Evidência — correção parcial do viés lateral AI-only (unidade 0132)

## Implementação

O trace de `tools/trace_ai_mirror_divergence.gd` recebeu configuração de espécie, estilo, regraset, progressão, equipamento e seed. O estado pareado reporta divergências por criatura, decisões e RNG por tick, eventos de combate e estado de combo.

A reprodução do atraso de cooldown mostrou ataque do lado vermelho iniciado antes do azul. Em `scripts/arena.gd`, os comandos de ataque AI-only do rival agora são consumidos após o cooldown; o rival interrompe movimento durante a animação de ataque; impactos simultâneos AI-only seguem ordem estável por ID; e a consulta/resolução do alcance de follow-up usa o mesmo bônus para ambos os lados.

## Verificação focada

PASS em `ai_only_smoke`, `combat_determinism_smoke`, `arena_ruleset_smoke`, `competitive_borrowed_loadout_smoke` e `arena_smoke`; logs v2 estão em `.agent/evidence/arena-pve-side-fix-*-smoke-v2.txt`.

Trace configurado Casual: Ember Fox (aggressive, nível 31, Ember Seed) contra River Otter (defensive, vazio), seed 2132. O estado inicial canônico foi igual após espelhamento. A primeira divergência permanece em `ember_fox.impact` no tick 46: hitstun 0,160 s vs 0,115 s, com hit registrado por River Otter em ambas as orientações. A causa raiz desta diferença ainda não foi isolada. Resultado e contexto: `.agent/evidence/arena-pve-mirror-trace-casual-v5.json`.

**Atualização:** a causa foi isolada e corrigida na unidade 0133 (hitstun de combo vermelho sem aplicar `rival_attack_damage_scale`). O trace v6 mostra hitstun pareado e primeira divergência em posição no tick 80; ver `.agent/evidence/arena-ai-hitstun-parity-v1.md`.

## Comparação da matriz

| Métrica | v1 | v2 |
|---|---:|---:|
| Partidas completas | 1.512/1.512 | 1.512/1.512 |
| Timeouts | 0 | 0 |
| Duração | 174,84 s | 182,32 s |
| Vitórias vermelhas | 948 (62,7%) | 712 (47,1%) |
| Pares espelhados com o mesmo lado vencedor | 208/756 (27,5%) | 188/756 (24,9%) |

v2 SHA do input `935900a732725c700ec2f808cd5b83228f91874c0cdbe57c0790bb09fb001d81`; SHA de reprodutibilidade `a3d32f1596fbd3255347f0fdc5759b1a68d564eca8696f438bf14f6e0f47f5d0`. O relatório estratificado está em `.agent/evidence/arena-pve-balance-analysis-v2.md`.

## Limites

A mudança reduz o sinal observado nesta matriz, mas os cenários são partidas de IA e não estimam equilíbrio humano ou global. Um trace ainda diverge em hitstun, e a suíte integral `make test` permanece adiada devido ao processo Godot preexistente PID 273373. Nenhum gate é aprovado ou encerrado por esta unidade.
