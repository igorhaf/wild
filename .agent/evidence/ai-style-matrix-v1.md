# Matriz AI-only: capacidade parcial e economia de energia v12

Data: 2026-12-04

Relatório: `ai-style-matrix-v1.json`

SHA-256: `e379509a7190ced9cf2d77d27b902d5e33ce3c765943e128bf7a23e5b55f5e91`

## Regras experimentais

Os cinco ratings de classe (`attack`, `defense`, `mobility`, `control`, `support`) têm orçamento separado de 15 pontos, ratings 1–5. Os atributos do perfil de criatura (`base_damage`, `special_damage`, `speed`, `reach`) têm orçamento separado de 12 pontos, também ratings 1–5. Ambas as projeções usam `bounded_water_filling`; perfis de criatura são convertidos dos limites do roster, normalizados antes da arena AI-only e reconvertidos. A regra e os perfis aparecem no hash de simulação.

Element Burst usa energia como runtime: máximo 100, regeneração de 5 por segundo e custo-base de 30 por uso, multiplicado pelo fator de custo da fusão de classe. A regra bloqueia uso insuficiente, aplica-se a azul e vermelho e entra no hash/telemetria. Energia ainda não faz parte de um orçamento total de capacidade.

Faltam orçamento/configuração de HP, energia dentro do orçamento total, recuperação, DPS/combo, invulnerabilidade, cura e custos de passivos/sinergias. O modelo segue somente no laboratório AI-only; não há modo competitivo normalizado do cliente ou loadouts emprestados. O torneio público não usa estas regras.

## Amostra e diagnóstico

Matriz a 60 Hz: 288 duelos base/fundidos e 144 partidas 2v2; **432/432 completas, zero timeout**. Cobertura estratificada contém todas as 66 fusões de classe e 66 elementais. Duas execuções finais produziram JSON byte-idêntico, SHA-256 `e379509a7190ced9cf2d77d27b902d5e33ce3c765943e128bf7a23e5b55f5e91`.

- Duelo: 179 vitórias vermelhas, 109 azuis; 103/144 pares espelhados mantiveram o vencedor por criatura e 41 divergiram.
- Equipe: 95 vitórias vermelhas, 49 azuis; suporte registrou 179 ações e 2.031,802103 HP curados.
- Totais de Element Burst na matriz: 735 usos em duelos e equipes; energia gasta registrada em cada lado, com custo de fusão aplicado.
- 48 pares classe-elemento cobertos; 22 intervalos de classe com IC Wilson não ajustado sem 50%.

Os resultados de vitória são iguais aos da matriz anterior à economia de energia. Esse diagnóstico não prova equilíbrio: os agentes e a amostra são limitados, e o viés vermelho continua. Nenhum tuning foi aplicado para forçar paridade.

## Verificação e limites

Smoke de classe/energia, `make test`, validação de conteúdo e assets/proveniência passaram. Nenhum gate de balanceamento, capacidade completa, multiplayer ou distribuição foi aprovado. A matriz pré-energia está em `ai-style-matrix-v11.md/json`; v10 preserva a execução anterior com orçamento apenas de classe.
