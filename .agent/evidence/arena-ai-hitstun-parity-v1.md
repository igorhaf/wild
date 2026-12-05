# Evidência — paridade de hitstun em combos AI-only (unidade 0133)

## Causa e correção

O trace Casual v5 mostrou River Otter causando hitstun de 0,160 s ao Ember Fox quando estava no lado vermelho/player-oposto, mas 0,115 s quando estava no lado azul/player. A escala do segundo golpe de combo do River Otter é 0,72 (`content/arena_roster.json`), e 0,160 × 0,72 = 0,1152.

`_resolve_player_melee_impact` já multiplica hitstun pela escala do golpe. `_resolve_rival_melee_impact` multiplicava o dano pela mesma escala, mas não o hitstun. Agora o caminho vermelho também calcula `combo_profile.hitstun * rival_attack_damage_scale`. O tracer ainda registra a escala para tornar diferenças desse tipo observáveis.

## Trace pareado

Mesmo caso e seed 2132 antes/depois: Casual, Ember Fox aggressive nível 31 com Ember Seed contra River Otter defensive sem item. Antes, estado inicial equivalente e primeira diferença em hitstun no tick 46 (0,160 vs. 0,115). Depois, hitstun permaneceu equivalente e a primeira diferença de estado passou para a posição do Ember Fox no tick 80. A paridade de hitstun foi corrigida; o movimento ainda diverge e requer investigação própria. Evidência: `.agent/evidence/arena-pve-mirror-trace-casual-v6.json`.

## Regressões

PASS: `ai_only_smoke`, `combat_determinism_smoke`, `arena_ruleset_smoke`, `arena_smoke`; logs em `.agent/evidence/arena-pve-hitstun-parity-*-smoke-v1.txt`.

## Matriz posterior à mudança

1.512/1.512 partidas, 0 timeouts, 178,903528 s; azul 804 (53,2%), vermelho 708 (46,8%). Pares espelhados com mesmo lado vencedor: 156/756 (20,6%), contra 188/756 (24,9%) na v2 e 208/756 (27,5%) na v1. As taxas variam por estilo. A matriz sugere que o sinal vermelho agregado observado anteriormente se reduziu e passou para uma leve predominância azul neste conjunto; ela continua sendo uma amostra AI-only, portanto não estabelece equilíbrio humano/global.

SHA de reprodutibilidade v3: `e29938728806e5e0446e63be49a6c8af58c77296d00d159aad741141715e85d2`; análise estratificada: `.agent/evidence/arena-pve-balance-analysis-v3.md`.

## Qualidade do relatório

A inspeção encontrou que a interpretação automática do analisador associava intervalos abaixo de 50% a vantagem vermelha. A condição foi corrigida para identificar a direção correspondente à taxa vermelha e os relatórios v1, v2 e v3 foram regenerados. A matriz v1 mantém o sinal vermelho (62,7%); v2/v3 ficam abaixo de 50%. As leituras permanecem diagnósticas e não alteram critérios de aceitação.

GATE-08 continua aberto. A suíte integral `make test` permanece adiada enquanto o PID preexistente 273373 estiver ativo.
