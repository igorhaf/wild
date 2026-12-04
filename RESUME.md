# Retomada — energia de combate e capacidade parcial

- Unidade mais recente `arena.energy_economy_v1`: Element Burst custa 30 energia (multiplicador da fusão), regenera 5/s e tem máximo 100. Pagamento azul/vermelho, rejeição sem saldo, regeneração/teto, HUD, telemetria e hash foram cobertos por smoke/validador. `make test` passou.
- A matriz final repetida tem 432/432 completas, zero timeout, JSON byte-idêntico SHA-256 `e379509a7190ced9cf2d77d27b902d5e33ce3c765943e128bf7a23e5b55f5e91`. Resultado sem melhora: duelo vermelho 179–109, equipe vermelha 95–49, 41/144 espelhos divergiram. Diagnóstico AI-only; sem gate.
- Capacidade segue parcial: 15 pontos nos ratings de classe, 12 em dano base/especial, velocidade e alcance. Energia runtime ainda não compõe o orçamento total. Faltam orçamento/configuração de HP, recuperação, DPS/combo, invulnerabilidade, cura/custos de passivos e sinergias, progressão/equipamento, modo competitivo de cliente e loadouts emprestados, além das 100.000 lutas.
- Próximo: incorporar energia ao orçamento de capacidade e modelar as outras dimensões/custos da seção 24 de `PROJECT_SPEC.md`; depois ligar ao modo competitivo e expandir a matriz estratificada.
- Goal único ativo; projeto separado do Orbit. Preservar o arquivo local `goal`; sem publicação/distribuição.
