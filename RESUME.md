# Retomada — progressão e isolamento PvP

- Unidade mais recente `progression.pvp_level_isolation_v1`: teste headless comparou perfil nível 1 e 100 em duelo-base AI-only Ember Fox × Moss Badger com mesmo seed, mais replay de nível 1. 3/3 partidas concluídas; telemetria/hash idênticos (`c3e68200b6512acb7e0f0753fc75ae06f985c5588fa8b33d4bf812e3f50261f4`). `make test` integral passou. Evidências `.agent/evidence/progression-pvp-isolation-v1.md/json`.
- Limite: isto só verifica que o perfil de nível não escala o duelo-base atual. Normalização competitiva e orçamento de capacidades não existem ainda; evolução, equipamento, fusões, equipes, PvP humano e métricas completas da especificação não foram cobertos. Nenhum gate aprovado.
- Próximo: definir orçamento competitivo explícito medido nos atributos e efeitos reais da arena, validar carga normalizada e estratificar a matriz por XP/nível/evolução/equipamento/fusões; ampliar traces do viés 2v2 e contrajogo de projéteis; avançar para pelo menos 100.000 lutas completas reproduzíveis.
- Goal único nativo ativo, independente do Orbit. Preservar o arquivo `goal`; não publicar nem distribuir.
