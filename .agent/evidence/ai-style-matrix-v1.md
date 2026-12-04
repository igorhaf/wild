# Matriz AI-only: capacidade parcial de criatura v14

Data: 2026-12-04

Relatório: `ai-style-matrix-v1.json`

SHA-256: `1b83db4c868601083653c4858c5e562f71d663cca08748da2b469549e3597c97`

## Regras experimentais

Orçamentos ainda separados: 15 pontos em cinco ratings de classe e 21 pontos em sete atributos do perfil da criatura (`max_hp`, `base_damage`, `special_damage`, `speed`, `reach`, `recovery`, `combo_potential`). O perfil usa bounded water-filling, soma exata, ratings 1–5 e conversão para os campos de combate. Recuperação é a duração de attack menos startup/impact; valor mais baixo recebe rating maior e é aplicado à duração real. Potencial de combo deriva da soma das escalas de hits multiplicada pela janela de cadeia; a projeção reajusta os danos dos hits posteriores. Smoke e runner verificam projeção e efeito ativo.

A energia permanece runtime separado: máximo 100, regeneração 5/s, custo-base de Element Burst 30 com multiplicador de fusão. Ainda faltam orçamento unificado, força como dimensão explícita, DPS como capacidade, invulnerabilidade, cura como capacidade, sinergias, passivos e seus custos. O cliente não possui arena competitiva normalizada/loadouts emprestados; regras públicas não usam este modelo.

## Amostra e diagnóstico

432/432 partidas completas (288 duelos e 144 partidas 2v2), zero timeout; 66 fusões de classe e 66 elementais incluídas. Duas execuções de `make benchmark-styles` produziram JSON byte-idêntico com SHA-256 `1b83db4c868601083653c4858c5e562f71d663cca08748da2b469549e3597c97`.

- Duelos: 171 vitórias vermelhas e 117 azuis; 105/144 espelhos mantiveram o vencedor por criatura e 39 divergiram.
- Equipes: 90 vitórias vermelhas e 54 azuis; 167 ações de suporte, 1.951,442522 HP curados.
- Cobertura: 48 pares classe-elemento, todas as 66 fusões de classe e 66 elementais.
- 22 intervalos de classe com IC Wilson não ajustado sem 50%.

O viés continua; alterar recuperação/combo deslocou vitórias e espelhos, mas a amostra de agente automatizado não mede justiça entre humanos. Sem tuning posterior e sem gate competitivo aprovado.

## Verificação e limites

`make test` passou, incluindo smokes, assets/proveniência e conteúdo. Matrizes anteriores preservadas em `ai-style-matrix-v13.md/json` (vida, antes de recuperação/combo), v12 (energia), v11 (antes de energia). O projeto continua incompleto: dimensões não modeladas, modo competitivo, laboratório de 100.000 lutas e validação humana seguem pendentes.
