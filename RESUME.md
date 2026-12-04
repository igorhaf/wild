# Retomada — vida no perfil de capacidade de criatura

- Unidade mais recente `arena.creature_health_capacity_v1`: `max_hp` explícito no roster e no runtime. Elenco normal permanece 100 HP; perfil AI-only distribui 15 pontos em vida, dano base/especial, velocidade e alcance. HP inicial, HP de rival/equipe e teto de cura usam o máximo normalizado. Runner verifica soma e vida inicial azul/vermelha.
- `make test` passou. `make benchmark-styles` duas vezes: 432/432 completas, zero timeout, saída JSON idêntica SHA-256 `b571fe1ef32f61da12cda1d3899a7aaeefc47fdc1c80a0c69b9c5fb7bfe70994`. Placar: duelo azul 168–120; equipe vermelha 95–49; 34/144 espelhos divergiram e 26 ICs de classe ficaram fora de 50%. Sinais mistos; nenhum gate de equilíbrio aprovado.
- Capacidade permanece dividida: 15 pontos nos ratings de classe, 15 no perfil de criatura e energia runtime fora dos pontos. Ainda faltam orçamento total unificado, energia dentro do orçamento, recuperação, DPS/combo, invulnerabilidade, cura, passivos/sinergias, modo competitivo/loadouts emprestados e 100.000 combates.
- Próximo: unificar dimensões em um orçamento explícito e integrar energia/recuperação/DPS/combo e custos de cura, sinergias e passivos; depois usar a regra no modo competitivo funcional e expandir amostragem estratificada.
- Goal único ativo; projeto separado do Orbit. Preservar `goal`; sem publicação/distribuição.
