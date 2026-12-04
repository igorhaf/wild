# Checkpoint 0043 — energia no pool parcial

- Task: `arena.creature_energy_capacity_v1`, unidade parcial concluída.
- Dependências: recuperação/combo, DPS/invulnerabilidade e economia runtime anteriores.
- Alterações: `max_energy` por espécie; pool de criatura 30 pontos/10 ratings; rating afeta reserva/teto e multiplica regeneração/custo de especiais; HUD, estado inicial e hash usam valores efetivos por lado.
- Verificação: `validate_content.py`, `class_mechanics_smoke` e `make test` passaram. Duas matrizes determinísticas: 432/432 partidas, zero pendências, JSON SHA-256 `e3a4e30af7ac29f31ffda879f11fa932fbffb51799ce78719104739ebdababf0`.
- Diagnóstico: duelos vermelho 168–120; equipes vermelho 85–59; 36/144 espelhos divergentes, 26 intervalos Wilson não ajustados sem 50%. Nenhum gate aprovado.
- Limites: pool de classe 15 e de criatura 30 seguem separados; faltam cura, sinergias/passivos, normalização competitiva no cliente, 100.000 lutas e demais requisitos.
- Próxima etapa: vetor único de quinze dimensões conforme §24, preservando mapping e evitando dupla contagem.
