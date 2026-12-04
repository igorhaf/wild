# Checkpoint 0040 — vida como capacidade de criatura

Data: 2026-12-04

## Unidade

`arena.creature_health_capacity_v1` adiciona `max_hp` ao roster e ao perfil de capacidade. O perfil AI-only usa 15 pontos para `max_hp`, dano base/especial, velocidade e alcance, ratings 1–5 via bounded water-filling. A faixa de HP é 80–120; conteúdo atual continua em 100 HP fora do laboratório. A vida normalizada alimenta HP primário inicial, rival inicial, suportes, saúde agregada de equipe e teto de cura. O hash do estado incorpora HP e perfil do combatente; runner confirma soma e HP inicial de azul/vermelho para cada luta.

## Critérios/evidência

- `python3 tools/validate_content.py`: PASS; campos e intervalos cobrem todos os quatro integrantes do roster.
- `class_mechanics_smoke.gd`: PASS; soma de 15, intervalo físico e determinismo.
- `make test`: PASS; doze smokes, validação de assets/proveniência e conteúdo.
- `make benchmark-styles` repetido: 432/432 completas, zero timeout, JSON idêntico SHA-256 `b571fe1ef32f61da12cda1d3899a7aaeefc47fdc1c80a0c69b9c5fb7bfe70994`.
- Matriz: duelo azul 168–120; equipe vermelha 95–49; 34/144 divergências laterais e 26 ICs marginais de classe.

## Limites

Orçamentos continuam isolados (15 classe, 15 criatura) e energia runtime fica fora dos pontos. Faltam modelo total de HP/energia, recuperação, DPS/combo, invulnerabilidade, cura, passivos/sinergias, modo competitivo de cliente, loadouts emprestados e laboratório de 100.000 lutas. Sinais de balanceamento são mistos; nenhum gate aprovado.

## Próxima unidade

Unificar as capacidades da seção 24 sem descartar dimensão; completar energia, recuperação, DPS/combo, invulnerabilidade, cura, passivos e sinergias com limites/regras explícitos e só então ligar a configuração a um modo competitivo funcional.
