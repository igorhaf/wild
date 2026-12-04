# Agente de suporte em equipe v1

Data: 2026-12-04

## Objetivo e implementação

Unidade `arena.team_support_agent_v1`; código em `55d3eda`. Aliados não primários recebem política determinística de suporte. A política escolhe aliado ativo com vida ≤78% ou estado de queimadura, lentidão, raiz, stagger ou interrupção; aproxima-se até o alcance de suporte; cura até 10 HP, limpa queimadura/lentidão, concede 3 s de armadura e aguarda cooldown de 5 s. O filtro de equipe impede selecionar oponente em FFA. Telemetria separa cura e ações azuis/vermelhas. O hash inclui cooldown e estado RNG do agente. A telemetria inicializa na primeira luta.

## Verificação

- `team_arena_smoke`: PASS; valida suporte azul e vermelho, HP e armadura, telemetria, cooldown e reprodutibilidade/hash do estado.
- `make test`: PASS; importação Godot, onze gameplay smokes, validação de assets/proveniência e validação de conteúdo. Registros em `.agent/logs/`.
- Falhas intermediárias corrigidas: execução inicial expôs telemetria vazia na primeira luta, corrigida inicializando o estado ao montar a arena; uma tentativa de extensão do teste tinha tipo GDScript inferido sem tipo explícito, corrigida antes da execução final.

## Limites

Esta evidência valida uma ação de suporte em partidas locais, não cobertura estatística de partidas em equipe ou eficácia por combinação. O laboratório continua sem progressão estratificada e sem 100.000 partidas; continuam abertos os 29 pares espelhados divergentes e a taxa observada de projéteis (n=24). Nenhum gate de equilíbrio foi aprovado. Goal Anima Wilds permanece ativo.
