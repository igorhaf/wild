# Curva configurável de XP v1

Data: 2026-12-04  
Implementação: `8e85ee0` (`feat(progression): apply specified configurable XP curve`)

## Regra implementada

`content/progression_rules.json` versiona a curva configurável por coeficientes: `round(75 + 25L + 8L²)`, com nível máximo 100 e arredondamento para o inteiro mais próximo. `ProfileStore` carrega os coeficientes ao iniciar, valida campos finitos e não negativos e usa os valores especificados como fallback se o arquivo estiver ausente ou inválido.

Limites conferidos: nível 1 = 108 XP; nível 5 = 400 XP; nível 99 = 80.958 XP; nível 100 = 0 XP. A subida de nível só ocorre ao alcançar exatamente o limiar, carrega sobra de XP normalmente e persiste nível/XP por criatura.

## Verificação

- `make test`: PASS — import Godot, onze smokes, validadores de ativos/proveniência e conteúdo.
- `arena_smoke` verifica limiar 107/108 no nível 1, 156/157 no nível 2, avanço aos níveis 2/3, persistência da criatura de teste, valores nos níveis 5/99 e saturação no 100.
- `validate_content.py` confirma schema, limite, coeficientes e expressão configurada.

## Escopo não coberto

A unidade implementa a curva matemática obrigatória; não calibra recompensas por arena, exploração, cooperação, chefes, torneios ou minigames. Antiafusos, redução de farming, maestrias, histórico individual completo e caminhos de progressão além do nível 100 continuam pendentes. Nenhum gate de progressão foi aprovado.
