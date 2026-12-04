# Matriz AI-only: capacidade parcial de criatura v15

Data: 2026-12-04

Relatório: `ai-style-matrix-v1.json`
SHA-256: `4e024e0d72321f46dee7b220d6df925f8a72c5765fd9c60e7516392ff7f57af0`

## Regras experimentais

Orçamentos seguem separados: 15 ratings de classe e 27 ratings de criatura (nove dimensões, ratings 1–5), ambos com normalização bounded water-filling. O perfil inclui HP, força (`base_damage`), dano especial, velocidade, alcance, recuperação, potencial de combo, DPS e invulnerabilidade. Força e demais campos físicos são convertidos a partir dos ratings; recuperação altera duração de ataque, combo altera os hits posteriores, e DPS/invulnerabilidade alteram multiplicadores ativos no dano e nas janelas de proteção. As fórmulas de DPS e invulnerabilidade, efeitos, limites e ratings efetivos entram na validação e no hash da simulação.

A energia permanece fora do orçamento: máximo 100, regeneração 5/s e custo-base de Element Burst 30. Cura, sinergias e passivos ainda não compõem o pool. A normalização continua restrita ao laboratório AI-only; o cliente ainda não oferece modo competitivo com loadouts emprestados.

## Amostra e diagnóstico

432/432 combates concluídos, sem partidas pendentes; 288 duelos e 144 partidas 2v2. A matriz repetida produziu JSON byte-idêntico: `4e024e0d72321f46dee7b220d6df925f8a72c5765fd9c60e7516392ff7f57af0`.

- Duelos: 167 vitórias vermelhas e 121 azuis; 109/144 pares laterais invariantes e 35 divergentes.
- Equipes: 83 vitórias vermelhas e 61 azuis; 166 ações de suporte e 1931.901 HP curados.
- Cobertura: 12 estilos, 12 classes, 12 elementos, 48 pares classe-elemento, 66 fusões de classe e 66 elementais.
- Alertas não ajustados: 24 intervalos de Wilson não incluem 50%; 35 divergências laterais na matriz.

A amostra automatizada segue com viés por lado e não demonstra justiça entre jogadores. Ela é evidência diagnóstica, não tuning aprovado nem gate competitivo.

## Verificação e limites

`make test` passou; `make benchmark-styles` foi executado duas vezes e gerou o mesmo JSON. `validate_content.py` confere os inputs calculados do roster, o schema e os limites dos efeitos; `class_mechanics_smoke` confere conservação dos 27 ratings e aplicação runtime de DPS/invulnerabilidade. Matriz anterior preservada em `ai-style-matrix-v14.md/json`.

O pool ainda não é unificado com classe e energia; cura, sinergias, passivos, modo competitivo do cliente e as 100.000 lutas exigidas permanecem pendentes. Nenhum gate de aceitação foi aprovado.
