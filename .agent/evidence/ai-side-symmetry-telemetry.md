# Evidência — telemetria local e simetria de lado de IA

Data: 2026-12-04
Unidade: `arena.ai_side_symmetry_telemetry`
Escopo: baseline AI-only 1v1; não declara equilíbrio entre criaturas, classes ou loadouts.

## Alterações

- Os dois combatentes autônomos usam a mesma regra de movimento, corrida, alcance geométrico, ataque leve, duração de ataque, hitstun, dano-base e modificador de ataque de classe.
- Habilidades especiais e guarda ficam desligadas para ambos neste baseline, pois só o controlador azul ainda as executa. Não se apresenta este conjunto reduzido como cobertura competitiva completa.
- O multiplicador de mobilidade, corrida e acúmulo de impulso Berserker são aplicados pelo perfil de cada criatura em qualquer lado.
- O hash determinístico de combate agora inclui os acúmulos de classe de ambos os lados.
- Cada combate concluído acrescenta uma linha JSON local a `user://telemetry/arena-matches.jsonl`. O registro versionado contém modo, criaturas, vencedor, duração e contagens de ataques, interseções de hitbox, especiais, ticks de guarda e dano por lado. Não armazena inputs crus, perfil ou identificadores pessoais.

## Verificação reproduzível

Comando: `make test`
Resultado: PASS — importação Godot, onze smokes de gameplay, validadores de arte/proveniência e conteúdo.

`ai_only_smoke` executou duas repetições idênticas e um espelho com as mesmas espécies em lados trocados. A repetição produziu telemetria igual. No par Ember Fox × Moss Badger, Ember venceu nos dois lados: o vencedor mudou de azul para vermelho quando as posições foram trocadas. O resultado aponta vantagem desta criatura neste confronto e nenhum viés de lado neste par isolado; não prova equilíbrio geral.

A linha registrada no log focado para Ember azul contra Moss vermelho foi: 360 ticks (6 s), Ember causou 100 de dano em 12 interseções de hitbox, Moss causou 27,02 em 2 interseções; houve 12 inícios de ataque azul e 7 vermelhos. No espelho, Moss causou 40,53 e Ember 100; houve 3 interseções azuis e 8 vermelhas. Diferenças entre espécies são reais e pedem matriz de confrontos; esta amostra não autoriza ajuste de balanceamento.

Logs de execução: `.agent/logs/ai-only-smoke.log` e os logs individuais produzidos por `make test`.

## Limites e próximo trabalho

A cobertura de espelhamento inclui somente um par sem fusions/evoluções, sem especiais, guarda, estilos de IA diversos ou progressão. A arena casual por faixa de poder, a arena competitiva com orçamento, a arena livre com aviso e o laboratório de 100.000 confrontos completos exigidos em `PROJECT_SPEC.md` continuam pendentes. Nenhum gate de balanceamento foi aprovado.
