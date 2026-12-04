# Retomada — recuperação e potencial de combo

- Unidade mais recente `arena.creature_recovery_combo_capacity_v1`: o perfil de criatura AI-only usa 21 pontos em sete ratings (vida, dano base/especial, velocidade, alcance, recuperação, combo). Recuperação afeta duração real do golpe; potencial de combo afeta as escalas dos hits posteriores. O runner valida aplicação nos quatro perfis e vida inicial dos dois lados.
- `make test` passou. Matriz repetida: 432/432 completas, zero timeout, hash JSON idêntico `1b83db4c868601083653c4858c5e562f71d663cca08748da2b469549e3597c97`. Duelos vermelho 171–117, equipe vermelho 90–54; 39/144 espelhos divergiram. Sem gate de equilíbrio.
- Pools continuam separados: 15 pontos classe, 21 pontos criatura, energia runtime fora. Falta orçamento único que considere todas as 15 dimensões, aplicar energia/efeitos no total, DPS, invulnerabilidade, cura, sinergias/passivos, modo competitivo com loadouts emprestados e laboratório de 100.000 partidas.
- Próximo: modelar e validar as dimensões restantes no orçamento total sem descartar os dados; depois ativar isso no modo competitivo casual/livre/competitivo e aumentar a matriz estratificada.
- Goal único ativo; projeto separado do Orbit. Preservar `goal`; sem publicação/distribuição.
