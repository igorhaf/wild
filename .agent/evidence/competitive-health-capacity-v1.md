# Vida no perfil de capacidade de criatura v1

Data: 2026-12-04

## Implementação

`max_hp` é um campo explícito por criatura no roster. O elenco atual tem 100 HP cada e o jogo normal conserva esse valor. O modelo AI-only inclui `max_hp` no orçamento de perfil de criatura, junto de dano base/especial, velocidade e alcance: soma de 15 pontos em cinco ratings (1–5) com `bounded_water_filling`. A conversão física usa faixa 80–120 para vida e limites ancorados no roster para as outras quatro dimensões. O validador verifica presença e cobertura. O HP máximo normalizado alimenta vida inicial, vida do rival, saúde de equipes e teto de cura; a projeção permanece desativada no cliente regular.

## Evidência

- `class_mechanics_smoke`: soma de 15, bounds físicos e projeção determinística em todas as criaturas.
- Runner de matriz: verifica a soma aplicada para cada criatura e HP inicial dos dois lados.
- `make test`: PASS, doze smokes, validação de assets/proveniência e conteúdo.
- Duas `make benchmark-styles`: 432/432 partidas, zero timeout, JSON idêntico, SHA-256 `b571fe1ef32f61da12cda1d3899a7aaeefc47fdc1c80a0c69b9c5fb7bfe70994`.
- Resultado: duelo azul 168–120; equipe vermelha 95–49; espelhos divergentes 34/144 e 26 ICs de classe fora de 50%.

## Limites

A vida se encontra em um orçamento separado do de classe; energia não integra a soma. Ainda faltam orçamento total unificado, recuperação, DPS/combo, invulnerabilidade, cura, passivos/sinergias e modo competitivo de cliente. Resultados não demonstram equilíbrio. Nenhum gate competitivo foi aprovado.
