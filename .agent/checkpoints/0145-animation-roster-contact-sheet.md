# Checkpoint — contact sheet das animações do roster-base

- Data: 2026-12-05
- Tarefa: `quality.animation_roster_contact_sheet_v1`
- Dependência: `arena.four_species_idle_animations`, `arena.authored_attack_animation_roster_v1`, `arena.authored_special_attack_animation_roster_v1`, `arena.authored_hit_reactions_roster_v1`.

## Resultado

- `tools/build_animation_contact_sheet.py` lê a proveniência canônica e exige exatamente uma tira para cada par espécie/estado: quatro espécies × idle, ataque básico, especial e hit reaction — 16/16: PASS.
- Contact sheet 1392×868 com fundo contrastante, rótulos maiores, strips transparentes e quatro células por tira: PASS.
- Sidecar registra todos os 16 caminhos/hashes de origem, dimensões da grade e hash da saída: PASS.
- Inspeção visual confirmou que a grade está legível, os quatro quadros aparecem em cada painel e as anatomias/silhuetas dos quatro animais continuam distinguíveis. Isto é uma revisão de visão geral, não valida qualidade final de cada frame ou todas as animações do produto.

## Verificação reproduzível

- `make animation-contact-sheet` — PASS, repetido duas vezes após finalizar o código; ambas as saídas tiveram SHA-256 `b970aa2be305a96ff78e801f3bb29c92790d2cc1f7f241b2594b3f161215b70f`.
- Saída: `.agent/evidence/animation-roster-contact-sheet-v1.png`.
- Manifesto: `.agent/evidence/animation-roster-contact-sheet-v1.json` (16 fontes, cada SHA-256 e SHA de saída).
- `git diff --check` — PASS.

## Limites

Só inclui as quatro espécies-base e os estados para os quais já existem strips autorais. Evoluções, restante roster e os demais estados obrigatórios da seção 12 continuam pendentes; não aprova GATE-02/03/08.
