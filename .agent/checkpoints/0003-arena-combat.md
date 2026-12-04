# Checkpoint 0003 — colisão e animação inicial

- Data: 2026-12-03.
- Commit local: `2b6015c`.
- Conteúdo: hit/hurt boxes AABB determinísticas, ataque de IA por hitbox, janela de invulnerabilidade ao esquivar, feedback de dano e estados de animação idle/move/attack/dash/hit/KO.
- Validação: `make test` passou incluindo alcance, direção, profundidade, AI, imunidade e transições/retorno da revanche.
- Limitação: os estados transformam sprites únicos; animação desenhada por frames e restante da fatia vertical continuam pendentes.
