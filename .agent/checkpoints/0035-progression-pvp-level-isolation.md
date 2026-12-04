# Checkpoint 0035 — isolamento de nível no duelo AI-only

- Unidade: `progression.pvp_level_isolation_v1`.
- Objetivo: comparar mesmo duelo, loadout e seed com perfis nível 1 e 100, e uma repetição nível 1.
- Critério: partidas concluem; repetição é determinística; perfil de progressão individual não altera telemetria/hash de combate no cenário-base.
- Resultado: 3/3 partidas concluídas; vencedor azul em todos os cenários; telemetria idêntica e hash final `d56b25292571363e6fb879599447963dff102cbb996fdc1d8f87ee9286b81d56`.
- Verificação: `make test` passou; import Godot, onze smokes anteriores, novo smoke, validadores de ativos/proveniência e conteúdo.
- Evidências: `.agent/evidence/progression-pvp-isolation-v1.md`, `.agent/evidence/progression-pvp-isolation-v1.json`, `.agent/logs/progression-pvp-isolation-smoke.log`.
- Limites: a arena competitiva com orçamento explícito continua ausente. A prova cobre duelo-base não evoluído; não cobre dimensões de capacidade da especificação, evolução, equipamentos, fusões, times nem jogadores humanos. Nenhum gate de equilíbrio/normalização aprovado.
- Próximo: caracterizar evolução/equipamento/fusão no modelo de capacidade PvP, definir normalização a partir de atributos reais e estratificar a matriz; continuar os traces de viés 2v2 e escalar o laboratório para 100.000 lutas completas.
- Goal único nativo ativo, independente de Orbit. Preservar o arquivo `goal` preexistente; sem publicação/distribuição.
