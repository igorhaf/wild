# Matriz AI-only: energia no perfil de capacidade v16

Data: 2026-12-04

Relatório: `ai-style-matrix-v1.json`
SHA-256: `e3a4e30af7ac29f31ffda879f11fa932fbffb51799ce78719104739ebdababf0`

## Regras experimentais

O pool parcial de criatura passou a 30 pontos em dez ratings: vida, energia, força, dano especial, velocidade, alcance, recuperação, potencial de combo, DPS e invulnerabilidade. Cada criatura mantém `max_energy` no roster. O rating normalizado afeta a reserva inicial e o teto de energia; também escala regeneração e custo de especiais com multiplicador limitado. Telemetria, HUD, hash da simulação e assertions do runner usam os valores normalizados.

O orçamento da criatura ainda é separado do pool de classe (15 pontos); não há orçamento único. Cura, sinergias e passivos continuam sem ratings. A energia usa um rating neste pool, mas os demais custos de todas as dimensões ainda não estão unificados.

## Amostra e diagnóstico

432/432 combates completos, sem pendências: 288 duelos e 144 jogos 2v2. Duas execuções de `make benchmark-styles` geraram JSON byte-idêntico: `e3a4e30af7ac29f31ffda879f11fa932fbffb51799ce78719104739ebdababf0`.

- Duelos: 168 vitórias vermelhas e 120 azuis.
- Equipes: 85 vitórias vermelhas e 59 azuis; 169 ações de suporte e 1971.544 HP curados.
- Espelhos laterais: 108 invariantes e 36 divergentes em 144 pares.
- Alertas: 26 intervalos de Wilson não ajustados sem 50%. Cobertura: 12 estilos, 12 classes, 12 elementos, 66 fusões de cada matriz.

A matriz automatizada mantém vantagem vermelha e não representa justiça entre jogadores humanos. Não é tuning aprovado nem gate de equilíbrio.

## Verificação e limites

`make test`, `validate_content.py` e `class_mechanics_smoke` passaram. O smoke verifica soma de 30 ratings, bounds, determinismo, reserva normalizada e custo de especial; o runner confere a reserva inicial de ambos os lados e limites do modificador de energia. A matriz anterior está preservada em `ai-style-matrix-v15.md/json`.

O pool de classe e o de criatura permanecem separados. Faltam orçamento único para as 15 dimensões, cura/sinergias/passivos, modo competitivo no cliente, estratificação completa e as 100.000 lutas exigidas. Nenhum gate foi aprovado.
