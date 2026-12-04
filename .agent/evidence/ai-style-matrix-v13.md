# Matriz AI-only: orçamento parcial de capacidade v13

Data: 2026-12-04

Relatório: `ai-style-matrix-v1.json`

SHA-256: `b571fe1ef32f61da12cda1d3899a7aaeefc47fdc1c80a0c69b9c5fb7bfe70994`

## Regras experimentais

O runner aplica três modelos parciais: 15 pontos em cinco ratings de classe; 15 pontos em cinco atributos de criatura (`max_hp`, `base_damage`, `special_damage`, `speed`, `reach`); e uma economia de energia independente (máximo 100, regeneração 5/s, custo-base de Element Burst 30, modificado por fusão). As duas projeções de ratings usam `bounded_water_filling`, soma conservada, faixas de 1–5 e conversão de criatura entre ratings e os intervalos definidos em `combat_tuning.json`. A vida máxima é um atributo real do roster e governa a vida inicial e a cura; o elenco não normalizado mantém 100 HP por criatura. O runner aplica perfis normalizados antes da arena; perfis, regras e recursos fazem parte do hash.

Ainda não existe um orçamento total unificado. Energia está fora dos pontos; faltam capacidade de HP alinhada ao orçamento, recuperação, DPS, potencial de combo, invulnerabilidade, cura como rating, sinergias e efeitos passivos. Cliente não oferece modo competitivo normalizado ou loadouts emprestados; torneio público não usa o laboratório.

## Amostra e diagnóstico

A 60 Hz: 288 duelos base/fundidos e 144 lutas 2v2, **432/432 completas, zero timeout**; cobertura das 66 fusões de classe e 66 elementais. Duas execuções produziram JSON byte-idêntico, SHA-256 `b571fe1ef32f61da12cda1d3899a7aaeefc47fdc1c80a0c69b9c5fb7bfe70994`.

- Duelos: 168 vitórias azuis e 120 vermelhas; 110/144 espelhos mantiveram o vencedor por criatura e 34 divergiram.
- Equipes: 49 vitórias azuis e 95 vermelhas; 179 ações de suporte, 2.031,802103 HP curados.
- 48 pares classe-elemento; 26 intervalos de classe com IC Wilson não ajustado sem 50%.
- A nova vida de perfil coincide com o orçamento de cinco atributos. Mudanças em resultados frente à matriz anterior são diagnósticas; bot, conteúdo e amostra continuam limitados.

Há sinais mistos: menos espelhos divergentes (34 vs. 41 na execução anterior), mas mais intervalos de classe fora de 50% (26 vs. 22). Isso não aprova balanceamento humano e não motivou tuning adicional.

## Verificação e limites

`make test` passou; smoke e validador verificam soma, bounds, vida inicial aplicada e limites do roster. Gate de balanceamento, capacidade total, multiplayer e distribuição não aprovado. Evidência pré-vida em `ai-style-matrix-v12.md/json`; v11 pré-energia; v10 preserva a matriz com apenas o orçamento parcial de classe.
