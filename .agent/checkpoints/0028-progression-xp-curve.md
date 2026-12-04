# Checkpoint 0028 — curva configurável de experiência

Data: 2026-12-04

## Unidade

`progression.xp_curve_compliance`: substituir a curva linear provisória pela referência obrigatória configurável, testar limiares e persistência.

## Implementação e verificação

- Commit: `8e85ee0` (`feat(progression): apply specified configurable XP curve`).
- `content/progression_rules.json` declara base 75, linear 25, quadrático 8, arredondamento ao inteiro mais próximo, nível máximo 100.
- `ProfileStore` carrega e valida coeficientes finitos não negativos; mantém fallback especificado quando regras não podem ser lidas.
- Verificado: L1=108 XP, L5=400, L99=80.958, L100=0; transições 1→2→3 ocorrem nos limiares 108 e 157; progresso por criatura sobrevive reload.
- `make test`: PASS — Godot import, onze smokes, validadores de ativos/proveniência e conteúdo.

## Evidência

`.agent/evidence/progression-xp-curve-v1.md`

## Limites

Recompensas por modo, curvas de atividade, anti-abuso, cooperação/exploração, maestrias, conquistas e progressão horizontal não foram implementados/calibrados. A unidade não conclui a progressão nem aprova GATE-04.

O Goal Anima Wilds 1.0 permanece ativo; nenhuma distribuição externa.
