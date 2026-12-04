# Capacidade parcial de energia

Data: 2026-12-04
Task: `arena.creature_energy_capacity_v1`

Cada espécie agora declara uma reserva-base `max_energy`. O rating `energy` entrou no pool de criatura (30 pontos, dez dimensões), ajustando a reserva/teto real; um efeito limitado derivado do rating escala regeneração e reduz/aumenta o custo de especiais. HUD, custo, regeneração, estado inicial e hash de simulação usam os valores efetivos por criatura.

## Evidência

- `validate_content.py`: PASS; roster, ranges, direções e efeito de energia validados.
- `class_mechanics_smoke`: PASS; soma exata de 30, bounds, determinismo, teto e custo efetivos.
- `make test`: PASS (importação, 12 smokes e validadores de assets/conteúdo).
- `make benchmark-styles` duas vezes: 432/432 partidas completas, zero pendentes, JSON idêntico SHA-256 `e3a4e30af7ac29f31ffda879f11fa932fbffb51799ce78719104739ebdababf0`. Duelos: 168–120 vermelho; equipes: 85–59 vermelho; 36/144 pares de espelho divergentes.

O resultado permanece enviesado e não aprova balanceamento. Energia entrou apenas no pool parcial de criatura; o pool de classe é separado, e cura, sinergias, passivos, modo competitivo do cliente e o benchmark de 100.000 partidas seguem pendentes. A matriz anterior está preservada como v15.
