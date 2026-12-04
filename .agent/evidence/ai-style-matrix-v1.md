# Matriz AI-only: capacidade unificada por loadout v18

Data: 2026-12-04

Relatório: `ai-style-matrix-v1.json`
SHA-256: `5dd3fb1656968b124fe8f4733ae6636d1f2b2e2391ea1f1609b0a351bbb2af0e`

## Integração exercitada

A matriz AI-only agora projeta um vetor único de 15 dimensões e 45 pontos para cada lutador, com origem em espécie, classe, elemento e respectivas fusões. O vetor alimenta vida, energia e economia, força, velocidade, mobilidade, defesa, alcance, controle, recuperação, DPS, combo, invulnerabilidade, cura, sinergias e passivos. O orçamento legado de classe (15) e de criatura (30) fica desativado nesta matriz. O smoke focal testa os mapeamentos de runtime e ambos os lados. Equipamentos e progressão ainda não são fontes do vetor; o modo competitivo do cliente ainda não usa estes loadouts.

## Amostra e diagnóstico

- 432/432 partidas completas: 288 duelos e 144 lutas 2v2, sem timeout ou resultado pendente.
- Duelos: 168 vitórias vermelhas, 120 azuis.
- Equipes: 92 vitórias vermelhas, 52 azuis; 158 ações de suporte e 1825.656972 HP curados.
- Espelhos laterais: 112 invariantes e 32 divergentes em 144 pares.
- O placar e os espelhos são sinais diagnósticos; não aprovam equilíbrio nem gate competitivo.

Duas execuções completas produziram JSON byte a byte idêntico, SHA-256 `5dd3fb1656968b124fe8f4733ae6636d1f2b2e2391ea1f1609b0a351bbb2af0e`. A matriz de schema/projeção v17 foi preservada em `ai-style-matrix-v17.md/json` (JSON SHA-256 `e6ac3f28e9e5d25de4a4997fa203fd038cc4a6dbe9fd4649b484b44963bfede3`).

## Verificação e limites

`make test`, `competitive_capacity_smoke`, `unified_capacity_runtime_smoke`, `validate_assets.py`, `validate_content.py` e duas execuções de `make benchmark-styles` passaram. O smoke verifica ratings 1–5, soma exata de 45 por combatente, efeitos de fusões, combate, cura, energia e hash estável. A integração está limitada ao laboratório AI-only com o elenco atual. Ainda faltam sources de equipamento/progressão, loadouts emprestados nas modalidades competitivas do cliente, estratificação completa, 100.000 combates, aprovação de balanceamento e gates integrais da especificação.
