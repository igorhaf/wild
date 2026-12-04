# Orçamento parcial de perfil de criatura v1

Data: 2026-12-04

## Implementação

`content/combat_tuning.json` define 12 pontos entre `base_damage`, `special_damage`, `speed` e `reach`, ratings 1–5 e conversão `bounded_water_filling`. As faixas de origem são derivadas dos extremos do elenco atual e verificadas por `tools/validate_content.py`. Com a flag experimental ativada pelo runner AI-only, `scripts/arena.gd` normaliza os perfis carregados uma vez antes da partida. O hash de estado inclui os dois orçamentos e os perfis normalizados azul/vermelho. O cliente normal continua com a flag desligada.

## Evidência

- Smoke focado `class_mechanics_smoke`: PASS, soma exata de 12, limites físicos válidos e resultado determinístico para as quatro espécies.
- `make test`: PASS, doze smokes, validação de assets/proveniência e conteúdo.
- `make benchmark-styles`, duas execuções: 432/432 concluídas, zero timeout e JSON idêntico; SHA-256 `171aa3640f091bff2e855ce4040da73754b8e635f774c5b9afea7ce59df24cfa`.
- Matriz diagnóstica: duelo vermelho 179–109; equipes vermelhas 95–49; 41/144 pares espelhados divergiram.

## Escopo não coberto

Não inclui HP configurável, energia, recuperação, DPS/combo, invulnerabilidade, cura/custo de passivos e sinergias, progressão/equipamento ou poderes emprestados. Não existe modo competitivo normalizado no cliente nem regra pública aprovada. O viés e os espelhos divergentes permanecem abertos; esta unidade não passa o gate de equilíbrio.
