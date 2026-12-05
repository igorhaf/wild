# Checkpoint 0091 — Matriz de políticas táticas RPG

- Estado: unidade concluída; GATE-10 ainda parcial.
- Alterações: benchmark determinístico com `balanced_v1`, `burst_v1` e `guardian_v1`; self-play estratificado; partidas cruzadas espelhadas com seed pareada; agregados por política, confronto, espécie, tamanho e ambiente; política/versões fixadas no relatório; caminho rápido de benchmark preserva o estado terminal.
- Evidência: `.agent/evidence/rpg-ai-policy-balance-v1.md` e `.agent/evidence/rpg-battle-balance-v4.json`.
- Repetição integral: 792 partidas, 0 timeouts/empates, SHA-256 `85a33015a5a82dd759e59a1c03f1d8887b3954214b0227c2a2902d5c608d9b7a` em ambas as execuções.
- Testes: `rpg_battle_balance_smoke`, `rpg_battle_smoke` e `make test` passaram.
- Decisão: não calibrar atributos de espécie com esta amostra pequena e dependente de política. Espécies/outliers mudam conforme a heurística; a evidência não aprova equilíbrio global nem GATE-10.
- Preservar artefatos pré-existentes não relacionados e não publicar/distribuir.
