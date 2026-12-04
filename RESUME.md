# Retomada — energia no orçamento parcial

- Unidade mais recente `arena.creature_energy_capacity_v1`: cada perfil declara `max_energy`; o pool AI-only de criatura agora tem 30 pontos/10 dimensões. Rating afeta reserva/teto inicial e multiplicador limitado de regeneração/custo do especial. HUD, runtime, hash, smoke, runner e validator foram atualizados.
- `make test` passou. `make benchmark-styles` repetido: 432/432 completas, zero pendências, JSON idêntico SHA-256 `e3a4e30af7ac29f31ffda879f11fa932fbffb51799ce78719104739ebdababf0`. Duelos 168–120 e equipes 85–59 para vermelho; 36/144 divergências, 26 alertas Wilson. Sem gate.
- O orçamento obrigatório ainda não é único: classe 15 e criatura 30 continuam em pools separados; energia está modelada parcialmente, mas cura, sinergias e passivos ainda não. Também faltam modo competitivo com loadouts emprestados, progressão/equipamento estratificados e 100.000 combates.
- Próxima ação: fundir os 15 requisitos do `PROJECT_SPEC.md` num único vetor por loadout, reaproveitando estes efeitos e removendo dupla contagem; depois aplicar a normalização no cliente competitivo e ampliar o laboratório.
- Goal único ativo. Anima Wilds é separado do Orbit; preservar `goal`; sem publicação/distribuição externa.
