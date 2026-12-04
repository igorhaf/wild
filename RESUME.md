# Retomada — trial competitivo local com loadout emprestado

- Unidade mais recente: `arena.competitive_borrowed_loadout_local_v1`, checkpoint 0046. O botão `COMPETE` abre draft de criatura-base, classe e elemento emprestados e inicia combate humano contra IA. Mesmo class/element para os dois lados; capacidade unificada de 15 dimensões/45 pontos. Ruleset local v0.1.0, protótipo não ranqueado, sem XP/progresso. Torneio não foi alterado.
- Verificação: `make test`, smoke do draft, validadores e captura OpenGL 1280×720 revisada. Duas matrizes: 432/432 completas, 288 duelos + 144 equipes, zero pendências; JSON idêntico SHA-256 `787b0d54f74eb3ed7065563b64c54d241ba37b5d2df95b62e5827cfc0a8a4b2e`. Resultado de laboratório ainda enviesado: duelos 168–120 e equipe 92–52 para vermelho; 32/144 espelhos divergiram. Nenhum gate competitivo aprovado.
- Limites: cliente ainda não oferece fusões neste draft; equipamentos/progressão não alimentam o vetor; sem modos casual/livre/online, servidor ou ranking; 100.000 partidas e gates restantes pendem.
- Próxima ação: adicionar opções de fusões às configurações emprestadas e fontes de equipamentos/progressão ao vetor unificado, cobrindo runtime/hash/estratos; então integrar outros modos do cliente e expandir a matriz.
- Goal único ativo e projeto independente de Orbit; preservar `goal`; sem publicação/distribuição externa.


## Continuidade — fusões no draft local (2026-12-04)

- O projeto é independente de Orbit; Goal nativo único ativo. Arquivo `goal` preexistente continua intocado e não versionado.
- Trial `COMPETE` agora expõe creature, classe/elemento base e 66+66 fusões emprestadas, com fusão espelhada na IA, 15 dimensões/45 pontos, sem evolução/XP/perfil. Torneio permanece separado.
- Verificação atual: `make test` passou; smoke cobre as fusões; duas matrizes 432/432 byte-idênticas SHA `5cb8156f1412c036413d869c6e1b2997e8b07d2677fdc2074e0706d3e718b29c`; captura OpenGL revisada. Diagnóstico vermelho 168–120 duelo, 92–52 equipe, 32/144 espelhos divergentes. Nenhum gate aprovado.
- Checkpoint 0047; próxima unidade: bindings/estratos/efeitos de equipamento e progressão no orçamento unificado, com hash e isolamento. Continuam pendentes casual/livre/online, 100k partidas e demais gates.
